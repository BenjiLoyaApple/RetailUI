import Charts
import SwiftUI

/// Sales by day as a line on a glass card. Point at a day to see its date and amount.
///
/// ```swift
/// SalesLineCard(
///     title: "Daily revenue",
///     days: days,
///     calendar: storeCalendar,
///     axisValue: { Double($0) / 100 },
///     formatDay: { $0.formatted(date: .abbreviated, time: .omitted) }
/// ) { $0.money() }
/// ```
public struct SalesLineCard: View {
    private let title: String
    private let days: [SalesDay]
    private let calendar: Calendar
    private let axisValue: (Int) -> Double
    private let formatDay: (Date) -> String
    private let format: (Int) -> String

    @Environment(\.redactionReasons) private var redactionReasons
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var hoveredDate: Date?
    @State private var revealProgress = 0.0

    /// Creates a card.
    ///
    /// - Parameters:
    ///   - title: The chart's name. The sum of all days is shown under it.
    ///   - days: The days in order.
    ///   - calendar: The calendar whose time zone the days start in.
    ///   - axisValue: Turns an amount into the number on the vertical axis, such as cents into dollars.
    ///   - formatDay: Turns the pointed day into text.
    ///   - format: Turns an amount into text.
    public init(
        title: String,
        days: [SalesDay],
        calendar: Calendar = .current,
        axisValue: @escaping (Int) -> Double = { Double($0) },
        formatDay: @escaping (Date) -> String,
        format: @escaping (Int) -> String
    ) {
        self.title = title
        self.days = days
        self.calendar = calendar
        self.axisValue = axisValue
        self.formatDay = formatDay
        self.format = format
    }

    private var hoveredDay: SalesDay? {
        guard let hoveredDate else { return nil }
        return days.first { calendar.isDate($0.date, inSameDayAs: hoveredDate) }
    }

    private var total: Int {
        days.reduce(0) { $0 + $1.amount }
    }

    private var domain: ClosedRange<Double> {
        let amounts = days.map { axisValue($0.amount) }
        return min(amounts.min() ?? 0, 0)...max(amounts.max() ?? 0, 1)
    }

    private var isRevealing: Bool {
        redactionReasons.isEmpty && !reduceMotion
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.title3.weight(.semibold))

            AnimatedNumberText(value: total, format: format, waitsForScrollVisibility: true)
                .font(.system(size: 32, weight: .semibold))
                .lineLimit(1)
                .minimumScaleFactor(0.7)

            chart
        }
        .frame(maxWidth: .infinity, minHeight: 220, alignment: .topLeading)
        .padding(16)
        .card()
    }

    private var chart: some View {
        Chart {
            ForEach(days) { day in
                AreaMark(
                    x: .value("Day", day.date),
                    yStart: .value("Baseline", 0.0),
                    yEnd: .value("Sales", displayedValue(for: day))
                )
                .foregroundStyle(
                    LinearGradient(colors: [Color.accentColor.opacity(0.25), .clear], startPoint: .top, endPoint: .bottom)
                )
            }

            ForEach(days) { day in
                LineMark(
                    x: .value("Day", day.date),
                    y: .value("Sales", displayedValue(for: day))
                )
                .lineStyle(StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round))
                .foregroundStyle(Color.accentColor)
            }

            if let hoveredDay {
                RuleMark(x: .value("Day", hoveredDay.date))
                    .foregroundStyle(.secondary.opacity(0.28))
                    .annotation(
                        position: .top,
                        spacing: 4,
                        overflowResolution: .init(x: .fit(to: .chart), y: .fit(to: .chart))
                    ) {
                        tooltip(for: hoveredDay)
                    }

                PointMark(
                    x: .value("Day", hoveredDay.date),
                    y: .value("Sales", displayedValue(for: hoveredDay))
                )
                .foregroundStyle(Color.accentColor)
                .symbolSize(35)
            }
        }
        .chartYScale(domain: domain)
        .environment(\.calendar, calendar)
        .environment(\.timeZone, calendar.timeZone)
        .chartXAxis {
            AxisMarks(values: .stride(by: .day, count: 7)) {
                AxisValueLabel(format: .dateTime.day())
            }
        }
        .chartYAxis {
            AxisMarks(position: .leading, values: .automatic(desiredCount: 4)) { value in
                AxisGridLine().foregroundStyle(.secondary.opacity(0.16))
                AxisValueLabel {
                    if let amount = value.as(Double.self) {
                        Text(amount, format: .number.notation(.compactName))
                    }
                }
            }
        }
        .chartOverlay { proxy in
            GeometryReader { geometry in
                Rectangle()
                    .fill(.clear)
                    .contentShape(Rectangle())
                    .onContinuousHover { phase in
                        guard case .active(let location) = phase,
                              let plotFrame = proxy.plotFrame,
                              geometry[plotFrame].contains(location) else {
                            hoveredDate = nil
                            return
                        }
                        hoveredDate = proxy.value(atX: location.x - geometry[plotFrame].minX, as: Date.self)
                    }
            }
        }
        .frame(height: 151)
        .animation(reduceMotion ? nil : .smooth(duration: 0.5), value: days)
        .onChange(of: days) {
            hoveredDate = nil
        }
        .task(id: isRevealing) {
            guard isRevealing else {
                revealProgress = 0
                return
            }
            guard revealProgress == 0 else { return }
            try? await Task.sleep(for: .milliseconds(30))
            guard !Task.isCancelled else { return }
            withAnimation(.smooth(duration: 0.55)) {
                revealProgress = 1
            }
        }
    }

    private func displayedValue(for day: SalesDay) -> Double {
        axisValue(day.amount) * (isRevealing ? revealProgress : 1)
    }

    private func tooltip(for day: SalesDay) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(formatDay(day.date))
                .font(.caption)
                .foregroundStyle(.secondary)
            SymbolText(format(day.amount))
                .font(.callout.weight(.semibold))
                .monospacedDigit()
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 6)
        .background(.regularMaterial, in: .rect(cornerRadius: 6))
    }
}

#Preview {
    let today = Calendar.current.startOfDay(for: .now)
    SalesLineCard(
        title: "Daily revenue",
        days: [420, 550, 350, 700, 620, 1_000, 640].enumerated().compactMap { index, amount in
            Calendar.current.date(byAdding: .day, value: index - 6, to: today).map { SalesDay(date: $0, amount: amount) }
        },
        formatDay: { $0.formatted(date: .abbreviated, time: .omitted) }
    ) { "$\($0.formatted())" }
    .frame(width: 420)
    .padding()
}
