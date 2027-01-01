import SwiftUI

/// A gray tile with one number and its name.
///
/// ```swift
/// HStack(spacing: 10) {
///     StatTile(title: "Orders", value: "12")
///     StatTile(title: "Spent", value: "$14,280")
/// }
/// ```
public struct StatTile: View {
    private let title: String
    private let value: String
    private let cornerRadius: CGFloat

    /// Creates a tile. Texts are shown as they are.
    ///
    /// - Parameters:
    ///   - title: What the number means.
    ///   - value: The formatted number.
    ///   - cornerRadius: The corner radius.
    public init(title: String, value: String, cornerRadius: CGFloat = 18) {
        self.title = title
        self.value = value
        self.cornerRadius = cornerRadius
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            SymbolText(value)
                .font(.title3.bold())
                .monospacedDigit()
                .contentTransition(.numericText())
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .lineLimit(1)
        .minimumScaleFactor(0.7)
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .photoTile(cornerRadius: cornerRadius)
    }
}

#Preview {
    HStack(spacing: 10) {
        StatTile(title: "Orders", value: "12")
        StatTile(title: "Spent", value: "$14,280")
    }
    .padding()
}
