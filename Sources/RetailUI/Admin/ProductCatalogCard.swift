import SwiftUI

/// A product in a wide grid: a photo, the name, the price, the stock and the rating on a glass card.
///
/// ```swift
/// Button { open(product) } label: {
///     ProductCatalogCard(title: "Orbit X1 Pro", subtitle: "Orbit · Phones", price: "$1,099", status: "In stock: 12", statusTint: .green, rating: "4.8") {
///         ProductPhoto(product: product)
///             .aspectRatio(4 / 3, contentMode: .fit)
///     }
/// }
/// .buttonStyle(.pressable)
/// ```
public struct ProductCatalogCard<Photo: View>: View {
    private let title: String
    private let subtitle: String
    private let price: String
    private let status: String
    private let statusTint: Color
    private let rating: String?
    private let photo: Photo

    /// Creates a card. Texts are shown as they are.
    ///
    /// - Parameters:
    ///   - title: The product's name.
    ///   - subtitle: The brand and the categories.
    ///   - price: The formatted price.
    ///   - status: The stock or why the product isn't sold.
    ///   - statusTint: The status's color.
    ///   - rating: The formatted rating. There is no star when it is `nil`.
    ///   - photo: The picture at the top, as wide as the card.
    public init(
        title: String,
        subtitle: String,
        price: String,
        status: String,
        statusTint: Color,
        rating: String? = nil,
        @ViewBuilder photo: () -> Photo
    ) {
        self.title = title
        self.subtitle = subtitle
        self.price = price
        self.status = status
        self.statusTint = statusTint
        self.rating = rating
        self.photo = photo()
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            photo

            VStack(alignment: .leading, spacing: 6) {
                Text(title)
                    .font(.headline)
                    .lineLimit(1)

                HStack {
                    Text(subtitle)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                    Spacer(minLength: 4)
                    SymbolText(price)
                        .fontWeight(.semibold)
                        .monospacedDigit()
                }
                .font(.callout)

                HStack {
                    Text(status)
                        .foregroundStyle(statusTint)
                        .lineLimit(1)
                    Spacer(minLength: 4)
                    if let rating {
                        Label(rating, systemImage: "star.fill")
                            .foregroundStyle(.secondary)
                    }
                }
                .font(.caption)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(12)
        }
        .card()
    }
}

#Preview {
    ProductCatalogCard(
        title: "Orbit X1 Pro",
        subtitle: "Orbit · Phones",
        price: "$1,099",
        status: "In stock: 12",
        statusTint: .green,
        rating: "4.8"
    ) {
        Color.white
            .aspectRatio(4 / 3, contentMode: .fit)
            .overlay { Image(systemName: "iphone").font(.system(size: 60)) }
    }
    .frame(width: 290)
    .padding()
}
