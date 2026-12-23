import Charts
import SwiftUI

/// A part of a ``ShareDonutCard``.
public struct DonutShare: Identifiable, Hashable, Sendable {
    /// The part's name.
    public let title: String
    /// The part's size.
    public let count: Int
    /// The part's color.
    public let tint: Color

    /// The part's name.
    public var id: String { title }

    /// Creates a part.
    ///
    /// - Parameters:
    ///   - title: The part's name, unique in the chart.
    ///   - count: The part's size.
    ///   - tint: The part's color.
    public init(title: String, count: Int, tint: Color) {
        self.title = title
        self.count = count
        self.tint = tint
    }
}

/// A ring with the parts of a whole and a legend under it. Point at a part to see its count in the middle.
///
/// ```swift
/// ShareDonutCard(title: "Orders by status", totalTitle: "Total", items: [
///     DonutShare(title: "New", count: 2, tint: .purple),
///     DonutShare(title: "Completed", count: 5, tint: .green)
/// ])
/// ```
public struct ShareDonutCard: View {
    private let title: String
    private let totalTitle: String
    private let items: [DonutShare]

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var selectedValue: Int?

    /// Creates a card. Texts are shown as they are.
    ///
    /// - Parameters:
    ///   - title: The card's title.
    ///   - totalTitle: The name of the sum in the middle of the ring.
    ///   - items: The parts in order.
    public init(title: String, totalTitle: String, items: [DonutShare]) {
        self.title = title
        self.totalTitle = totalTitle
        self.items = items
    }

    private var selected: DonutShare? {
        guard let selectedValue else { return nil }
        var cumulative = 0
        return items.first { item in
            cumulative += item.count
            return selectedValue <= cumulative
        }
    }

    private var total: Int {
        items.reduce(0) { $0 + $1.count }
    }

    public var body: some View {
        Card(.outlined) {
            VStack(spacing: 14) {
                Chart(items) { item in
                    SectorMark(
                        angle: .value("Count", item.count),
                        innerRadius: .ratio(0.7),
                        angularInset: 1.5
                    )
                    .cornerRadius(3)
                    .foregroundStyle(item.tint)
                    .opacity(selected == nil || selected?.id == item.id ? 1 : 0.35)
                }
                .chartAngleSelection(value: $selectedValue)
                .chartOverlay { proxy in
                    GeometryReader { geometry in
                        Rectangle()
                            .fill(.clear)
                            .contentShape(Rectangle())
                            .onContinuousHover { phase in
                                select(phase, proxy: proxy, geometry: geometry)
                            }
                    }
                }
                .chartBackground { _ in
                    middle
                }
                .animation(reduceMotion ? nil : .snappy(duration: 0.2), value: selected?.id)
                .animation(reduceMotion ? nil : .smooth(duration: 0.5), value: items)
                .onChange(of: items) {
                    selectedValue = nil
                }
                .frame(height: 150)

                VStack(spacing: 6) {
                    ForEach(items) { item in
                        legendRow(item)
                    }
                }
            }
            .frame(minHeight: 282, alignment: .top)
        } header: {
            Text(title)
                .font(.title3.weight(.semibold))
        }
    }

    private var middle: some View {
        ZStack {
            if total == 0 {
                Circle()
                    .strokeBorder(.secondary.opacity(0.14), lineWidth: 16)
                    .frame(width: 130, height: 130)
            }

            VStack(spacing: 0) {
                AnimatedNumberText(
                    value: selected?.count ?? total,
                    format: { $0.formatted() },
                    appearanceOffset: 6,
                    waitsForScrollVisibility: true
                )
                .font(.title2.weight(.semibold))
                Text(selected?.title ?? totalTitle)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
    }

    private func select(_ phase: HoverPhase, proxy: ChartProxy, geometry: GeometryProxy) {
        guard case .active(let location) = phase, let plotFrame = proxy.plotFrame else {
            selectedValue = nil
            return
        }
        let frame = geometry[plotFrame]
        let radius = min(frame.width, frame.height) / 2
        let distance = hypot(location.x - frame.midX, location.y - frame.midY)
        if distance >= radius * 0.7, distance <= radius {
            proxy.selectAngleValue(at: proxy.angle(at: location))
        } else {
            selectedValue = nil
        }
    }

    private func legendRow(_ item: DonutShare) -> some View {
        HStack(spacing: 8) {
            Circle()
                .fill(item.tint)
                .frame(width: 8, height: 8)

            Text(item.title)

            Spacer()

            Text(item.count, format: .number)
                .monospacedDigit()

            Text(share(of: item), format: .percent.precision(.fractionLength(0)))
                .monospacedDigit()
                .foregroundStyle(.secondary)
                .frame(width: 40, alignment: .trailing)
        }
        .font(.callout)
        .opacity(selected == nil || selected?.id == item.id ? 1 : 0.5)
    }

    private func share(of item: DonutShare) -> Double {
        total > 0 ? Double(item.count) / Double(total) : 0
    }
}

#Preview {
    ShareDonutCard(
        title: "Orders by status",
        totalTitle: "Total",
        items: [
            DonutShare(title: "New", count: 2, tint: .purple),
            DonutShare(title: "In delivery", count: 1, tint: .blue),
            DonutShare(title: "Completed", count: 4, tint: .green)
        ]
    )
    .frame(width: 280)
    .padding()
}
