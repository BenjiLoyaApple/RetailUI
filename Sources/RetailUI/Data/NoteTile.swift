import SwiftUI

/// A short quote on a small tile, such as a customer's comment to an order.
public struct NoteTile: View {
    private let title: String
    private let text: String
    private let systemName: String

    /// Creates a tile. It takes all the space it is given.
    ///
    /// - Parameters:
    ///   - title: What the text is, shown under it.
    ///   - text: The text. It shrinks a little to fit.
    ///   - systemName: The SF Symbol above the text.
    public init(title: String, text: String, systemName: String = "text.quote") {
        self.title = title
        self.text = text
        self.systemName = systemName
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Image(systemName: systemName)
                .foregroundStyle(.secondary)
            SymbolText(text)
                .font(.footnote.weight(.medium))
                .minimumScaleFactor(0.8)
            Spacer(minLength: 0)
            SymbolText(title)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding(14)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        .photoTile(cornerRadius: 18)
    }
}

#Preview {
    NoteTile(title: "Comment", text: "Call 10 minutes before")
        .frame(width: 140, height: 150)
}
