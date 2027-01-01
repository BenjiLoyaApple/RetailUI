import SwiftUI

/// A line of a ``ReceiptCard`` with a product: a small photo, the title, a detail and the amount.
public struct ReceiptItemRow: View {
    private let title: String
    private let detail: String
    private let amount: String
    private let artwork: ProductArtwork?

    /// Creates a row.
    ///
    /// - Parameters:
    ///   - title: The product's name.
    ///   - detail: The variant and the quantity. An empty text takes no space.
    ///   - amount: The line's total.
    ///   - artwork: The product's picture.
    public init(title: String, detail: String = "", amount: String, artwork: ProductArtwork?) {
        self.title = title
        self.detail = detail
        self.amount = amount
        self.artwork = artwork
    }

    public var body: some View {
        HStack(spacing: 12) {
            CutoutImage(artwork: artwork, symbolSize: 26)
                .frame(width: 42, height: 42)

            VStack(alignment: .leading, spacing: 1) {
                Text(title)
                    .font(.subheadline.weight(.semibold))
                    .lineLimit(2)
                if !detail.isEmpty {
                    SymbolText(detail)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }

            Spacer(minLength: 8)

            SymbolText(amount)
                .font(.subheadline.weight(.semibold))
        }
    }
}

#Preview {
    VStack {
        ReceiptItemRow(title: "iPhone 18 Pro", detail: "256 GB · Black", amount: "$1,099", artwork: .symbol("iphone.gen3"))
        ReceiptItemRow(title: "Classic Tee", detail: "M · White · × 2", amount: "$50", artwork: .symbol("tshirt"))
    }
    .padding()
}
