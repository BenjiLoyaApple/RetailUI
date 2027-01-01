import SwiftUI

/// A row of a ranking: a name, a value and a bar with its share.
///
/// ```swift
/// ShareRow(title: "iPhone 18 Pro", detail: "12 pcs", value: "$13,188", share: 0.7)
/// ```
public struct ShareRow: View {
    private let title: String
    private let detail: String?
    private let value: String
    private let share: Double
    private let tint: Color

    /// Creates a row. Texts are shown as they are.
    ///
    /// - Parameters:
    ///   - title: The item's name.
    ///   - detail: A short note after the name.
    ///   - value: The formatted value at the trailing edge.
    ///   - share: The filled part of the bar, `0...1`.
    ///   - tint: The bar's color.
    public init(title: String, detail: String? = nil, value: String, share: Double, tint: Color = .orange) {
        self.title = title
        self.detail = detail
        self.value = value
        self.share = min(max(share, 0), 1)
        self.tint = tint
    }

    public var body: some View {
        VStack(spacing: 7) {
            HStack(spacing: 8) {
                Text(title)
                    .font(.subheadline.weight(.semibold))
                if let detail {
                    SymbolText(detail)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .layoutPriority(1)
                }
                Spacer(minLength: 8)
                SymbolText(value)
                    .font(.subheadline.weight(.semibold))
                    .monospacedDigit()
                    .layoutPriority(1)
            }
            .lineLimit(1)
            GeometryReader { geometry in
                Capsule()
                    .fill(Color.primary.opacity(0.08))
                    .overlay(alignment: .leading) {
                        Capsule()
                            .fill(tint)
                            .frame(width: max(geometry.size.width * share, 5))
                    }
            }
            .frame(height: 5)
        }
        .contentShape(.rect)
    }
}

#Preview {
    VStack(spacing: 16) {
        ShareRow(title: "iPhone 18 Pro", detail: "12 pcs", value: "$13,188", share: 1)
        ShareRow(title: "Classic Tee", detail: "3 pcs", value: "$87", share: 0.2)
    }
    .padding()
}
