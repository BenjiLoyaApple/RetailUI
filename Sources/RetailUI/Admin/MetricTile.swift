import SwiftUI

/// A card with a named number that counts up when it appears.
///
/// ```swift
/// MetricTile(title: "Revenue", systemImage: "chart.line.uptrend.xyaxis", value: 112_400, format: { $0.money() }, tint: .green)
/// ```
public struct MetricTile: View {
    private let title: String
    private let systemImage: String
    private let value: Int?
    private let format: (Int) -> String
    private let detail: String?
    private let tint: Color
    private let appearanceOffset: Int
    private let cardStyle: CardStyle

    /// Creates a tile. Texts are shown as they are.
    ///
    /// - Parameters:
    ///   - title: What the number means.
    ///   - systemImage: The name of an SF Symbol before the title.
    ///   - value: The number, or `nil` for a dash while it is unknown.
    ///   - format: Turns the number into text.
    ///   - detail: A note under the number.
    ///   - tint: The symbol's color.
    ///   - appearanceOffset: How far below `value` the count starts when the tile appears.
    ///   - cardStyle: The tile's surface.
    public init(
        title: String,
        systemImage: String,
        value: Int?,
        format: @escaping (Int) -> String,
        detail: String? = nil,
        tint: Color = .secondary,
        appearanceOffset: Int = 6,
        cardStyle: CardStyle = .outlined
    ) {
        self.title = title
        self.systemImage = systemImage
        self.value = value
        self.format = format
        self.detail = detail
        self.tint = tint
        self.appearanceOffset = appearanceOffset
        self.cardStyle = cardStyle
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 7) {
            Label {
                Text(title)
            } icon: {
                Image(systemName: systemImage)
                    .foregroundStyle(tint)
            }
            .font(.subheadline)
            .foregroundStyle(.secondary)

            Group {
                if let value {
                    AnimatedNumberText(
                        value: value,
                        format: format,
                        appearanceOffset: appearanceOffset,
                        waitsForScrollVisibility: true
                    )
                } else {
                    Text(verbatim: "—")
                        .foregroundStyle(.secondary)
                }
            }
            .font(.system(size: 26, weight: .semibold))
            .lineLimit(1)
            .minimumScaleFactor(0.65)

            if let detail {
                SymbolText(detail)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .frame(minHeight: 74, alignment: .topLeading)
        .padding(14)
        .card(cardStyle)
    }
}

#Preview {
    HStack(spacing: 12) {
        MetricTile(
            title: "Revenue",
            systemImage: "chart.line.uptrend.xyaxis",
            value: 1_124,
            format: { "$\($0.formatted())" },
            detail: "From completed orders",
            tint: .green
        )
        MetricTile(title: "Active", systemImage: "person.2", value: nil, format: { $0.formatted() }, cardStyle: .glass)
    }
    .frame(width: 460)
    .padding()
}
