import DesignKit
import SwiftUI

/// A bar of a ``RevenueTile``.
public struct RevenueBar: Identifiable, Hashable, Sendable {
    /// The bar's place, from leading to trailing.
    public let id: Int
    /// The text under the bar.
    public let label: String
    /// The bar's height, from 0 to 1.
    public let share: Double

    /// Creates a bar.
    ///
    /// - Parameters:
    ///   - id: The bar's place, from leading to trailing.
    ///   - label: One or two letters under the bar.
    ///   - share: The height compared to the highest bar, from `0` to `1`.
    public init(id: Int, label: String, share: Double) {
        self.id = id
        self.label = label
        self.share = share
    }
}

/// An amount with a small bar chart next to it, such as the sales of a week. The last bar is highlighted.
///
/// ```swift
/// RevenueTile(title: "7 days", detail: "8 orders", amount: 428_000, bars: bars) { $0.money() }
/// ```
public struct RevenueTile: View {
    private let title: String
    private let detail: String
    private let amount: Int
    private let bars: [RevenueBar]
    private let tint: Color
    private let format: (Int) -> String

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var isGrown = false

    private let barsHeight: CGFloat = 54

    /// Creates a tile.
    ///
    /// - Parameters:
    ///   - title: The period.
    ///   - detail: The line under the title.
    ///   - amount: The amount. The digits roll when it changes.
    ///   - bars: The bars. Up to seven fit.
    ///   - tint: The last bar's color.
    ///   - format: Turns the amount into text.
    public init(
        title: String,
        detail: String,
        amount: Int,
        bars: [RevenueBar],
        tint: Color = .orange,
        format: @escaping (Int) -> String
    ) {
        self.title = title
        self.detail = detail
        self.amount = amount
        self.bars = bars
        self.tint = tint
        self.format = format
    }

    public var body: some View {
        HStack(alignment: .bottom, spacing: 16) {
            VStack(alignment: .leading, spacing: 0) {
                Text(title)
                    .font(.headline)
                Text(detail)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                Spacer(minLength: 0)
                AnimatedNumberText(value: amount, format: format)
                    .font(.system(size: 28, weight: .bold))
                    .tracking(-1)
                    .minimumScaleFactor(0.6)
            }
            .lineLimit(1)
            .frame(maxWidth: .infinity, alignment: .leading)

            HStack(alignment: .bottom, spacing: 6) {
                ForEach(bars) { bar in
                    VStack(spacing: 5) {
                        UnevenRoundedRectangle(topLeadingRadius: 4, topTrailingRadius: 4)
                            .fill(bar.id == bars.last?.id ? tint : Color.primary.opacity(0.18))
                            .frame(width: 17, height: height(of: bar))
                        Text(bar.label)
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                            .fixedSize()
                    }
                    .frame(width: 17)
                }
            }
        }
        .padding(15)
        .frame(height: 106)
        .photoTile(cornerRadius: 18)
        .onAppear {
            withAnimation(.smooth(duration: 0.8).delay(0.25)) { isGrown = true }
        }
    }

    private func height(of bar: RevenueBar) -> CGFloat {
        isGrown || reduceMotion ? max(barsHeight * bar.share, 3) : 3
    }
}

#Preview {
    RevenueTile(
        title: "7 days",
        detail: "8 orders",
        amount: 4_280,
        bars: zip(["Mo", "Tu", "We", "Th", "Fr", "Sa", "Su"], [0.42, 0.55, 0.35, 0.7, 0.62, 1, 0.66]).enumerated().map {
            RevenueBar(id: $0.offset, label: $0.element.0, share: $0.element.1)
        }
    ) { "$\($0.formatted())" }
    .padding()
}
