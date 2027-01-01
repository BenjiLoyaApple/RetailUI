import SwiftUI

/// The label on a ``ProductCard``'s photo.
public enum ProductCardBadge: Sendable {
    /// White text on red, for a sale.
    case accent(String)
    /// Text on glass, for a product that is out of stock.
    case quiet(String)
}

/// A product in a grid or a row: a square photo with a heart and a label, the brand, the title and the price.
///
/// You provide the photo, so the card works with any image loader.
///
/// ```swift
/// ProductCard(title: "iPhone 18 Pro", brand: "Apple", price: "$999", oldPrice: "$1,099", badge: .accent("SALE"),
///             isFavorite: isFavorite, onToggleFavorite: toggleFavorite) {
///     AsyncImage(url: product.photoURL) { $0.resizable().scaledToFill() } placeholder: { Color.clear }
/// }
/// ```
public struct ProductCard<Photo: View>: View {
    private let title: String
    private let brand: String?
    private let price: String?
    private let oldPrice: String?
    private let badge: ProductCardBadge?
    private let isFavorite: Bool
    private let onToggleFavorite: () -> Void
    private let photo: Photo

    /// Creates a card.
    ///
    /// - Parameters:
    ///   - title: The product's name. It always takes two lines, so cards in a row line up.
    ///   - brand: The line above the title.
    ///   - price: The price.
    ///   - oldPrice: The price before the discount.
    ///   - badge: The label on the photo.
    ///   - isFavorite: Fills the heart.
    ///   - onToggleFavorite: Runs on a tap on the heart.
    ///   - photo: The product's photo. It is cropped to a square.
    public init(
        title: String,
        brand: String? = nil,
        price: String?,
        oldPrice: String? = nil,
        badge: ProductCardBadge? = nil,
        isFavorite: Bool,
        onToggleFavorite: @escaping () -> Void,
        @ViewBuilder photo: () -> Photo
    ) {
        self.title = title
        self.brand = brand
        self.price = price
        self.oldPrice = oldPrice
        self.badge = badge
        self.isFavorite = isFavorite
        self.onToggleFavorite = onToggleFavorite
        self.photo = photo()
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Color.clear
                .overlay { photo }
                .aspectRatio(1, contentMode: .fit)
                .clipShape(.rect(cornerRadius: 16))
                .overlay(alignment: .topTrailing) {
                    FavoriteButton(isFavorite: isFavorite, action: onToggleFavorite)
                        .padding(8)
                }
                .overlay(alignment: .bottomLeading) {
                    badgeLabel
                        .padding(8)
                }

            VStack(alignment: .leading, spacing: 2) {
                if let brand {
                    Text(brand)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }

                Text(title)
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundStyle(.primary)
                    .lineLimit(2, reservesSpace: true)
            }

            HStack(alignment: .firstTextBaseline) {
                if let price {
                    PriceLabel(price, oldPrice: oldPrice)
                }
            }
        }
        .multilineTextAlignment(.leading)
    }

    @ViewBuilder
    private var badgeLabel: some View {
        switch badge {
        case .quiet(let text):
            badgeText(text)
                .glassEffect(.regular, in: .capsule)
        case .accent(let text):
            badgeText(text)
                .foregroundStyle(.white)
                .background(.red, in: .capsule)
        case nil:
            EmptyView()
        }
    }

    private func badgeText(_ text: String) -> some View {
        SymbolText(text)
            .font(.caption2)
            .fontWeight(.semibold)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
    }
}

#Preview {
    HStack(alignment: .top) {
        ProductCard(title: "iPhone 18 Pro", brand: "Apple", price: "$999", oldPrice: "$1,099", badge: .accent("SALE"), isFavorite: true, onToggleFavorite: {}) {
            CutoutImage(artwork: .symbol("iphone.gen3"))
                .background(Color.photoTile)
        }
        ProductCard(title: "Classic Tee", price: "$25", badge: .quiet("Out of stock"), isFavorite: false, onToggleFavorite: {}) {
            CutoutImage(artwork: .symbol("tshirt"))
                .background(Color.photoTile)
        }
    }
    .padding()
}
