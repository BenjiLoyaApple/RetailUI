import Charts
import DesignKit
import SwiftUI

/// A day of a ``SalesChartTile``.
public struct SalesDay: Identifiable, Hashable, Sendable {
    /// The start of the day.
    public let date: Date
    /// The day's sales, in the units your `format` closure takes.
    public let amount: Int

    /// The day's date.
    public var id: Date { date }

    /// Creates a day.
    ///
    /// - Parameters:
    ///   - date: The start of the day in the chart's calendar.
    ///   - amount: The day's sales.
    public init(date: Date, amount: Int) {
        self.date = date
        self.amount = amount
    }
}

/// Sales by day as bars under a large total. Touch a bar to see that day's date and amount.
///
/// ```swift
/// SalesChartTile(title: "Sales", total: 428_000, days: days, calendar: storeCalendar) { $0.money() }
/// ```
public struct SalesChartTile: View {
    private let title: String
    private let total: Int
    private let days: [SalesDay]
    private let tint: Color
    private let calendar: Calendar
    private let format: (Int) -> String

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var selectedDate: Date?
    @State private var isGrown = false

    /// Creates a tile.
    ///
    /// - Parameters:
    ///   - title: The name of the total.
    ///   - total: The amount for all days.
    ///   - days: The days in order.
    ///   - tint: The selected bar's color.
    ///   - calendar: The calendar whose time zone the days start in.
    ///   - format: Turns an amount into text.
    public init(
        title: String,
        total: Int,
        days: [SalesDay],
        tint: Color = .orange,
        calendar: Calendar = .current,
        format: @escaping (Int) -> String
    ) {
        self.title = title
        self.total = total
        self.days = days
        self.tint = tint
        self.calendar = calendar
        self.format = format
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(selectedDay.map { $0.date.formatted(dayFormat) } ?? title)
                .font(.subheadline)
                .foregroundStyle(.secondary)
            AnimatedNumberText(value: selectedDay?.amount ?? total, format: format)
                .font(.system(size: 40, weight: .bold))
                .tracking(-1.5)
                .minimumScaleFactor(0.6)
            chart
                .padding(.top, 14)
        }
        .lineLimit(1)
        .padding(16)
        .photoTile(cornerRadius: 18)
        .sensoryFeedback(.selection, trigger: selectedDay)
        .onAppear {
            withAnimation(reduceMotion ? nil : .smooth(duration: 0.7).delay(0.2)) { isGrown = true }
        }
    }

    private var chart: some View {
        Chart(days) { day in
            BarMark(
                x: .value("Day", day.date, unit: .day, calendar: calendar),
                y: .value("Sales", isGrown ? max(Double(day.amount), highest * 0.02) : 0),
                width: .ratio(0.7)
            )
            .cornerRadius(days.count > 40 ? 1 : 4)
            .foregroundStyle(selectedDay?.id == day.id ? tint : Color.primary.opacity(selectedDay == nil ? 0.75 : 0.2))
        }
        .chartYScale(domain: 0...highest)
        .chartYAxis(.hidden)
        .chartXAxis {
            AxisMarks(values: labeledDates) {
                AxisValueLabel(format: labelFormat, anchor: .top)
            }
        }
        .chartXSelection(value: $selectedDate)
        .environment(\.calendar, calendar)
        .environment(\.timeZone, calendar.timeZone)
        .frame(height: 130)
        .animation(reduceMotion ? nil : .smooth(duration: 0.4), value: days)
    }

    private var selectedDay: SalesDay? {
        selectedDate.flatMap { date in days.first { calendar.isDate($0.date, inSameDayAs: date) } }
    }

    private var highest: Double { Double(max(days.map(\.amount).max() ?? 0, 1)) }

    private var labeledDates: [Date] {
        let step = max(days.count / 5, 1)
        return stride(from: step / 2, to: days.count, by: step).compactMap {
            calendar.date(byAdding: .hour, value: 12, to: days[$0].date)
        }
    }

    private var dayFormat: Date.FormatStyle {
        Date.FormatStyle(date: .abbreviated, time: .omitted, timeZone: calendar.timeZone)
    }

    private var labelFormat: Date.FormatStyle {
        let format = Date.FormatStyle(timeZone: calendar.timeZone)
        return days.count <= 7 ? format.weekday(.abbreviated) : format.day().month(.abbreviated)
    }
}

#Preview {
    let today = Calendar.current.startOfDay(for: .now)
    SalesChartTile(
        title: "Sales",
        total: 4_280,
        days: [420, 550, 350, 700, 620, 1_000, 640].enumerated().compactMap { index, amount in
            Calendar.current.date(byAdding: .day, value: index - 6, to: today).map { SalesDay(date: $0, amount: amount) }
        }
    ) { "$\($0.formatted())" }
    .padding()
}
