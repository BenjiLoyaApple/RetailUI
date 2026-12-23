import SwiftUI

/// Two columns of cards that can load the next page when the last card appears.
///
/// ```swift
/// ScrollView {
///     ProductGrid(items: products, onLastAppear: { await loadNextPage() }) { product in
///         ProductCard(…)
///     }
/// }
/// ```
public struct ProductGrid<Item: Identifiable, Card: View>: View {
    private let items: [Item]
    private let margin: CGFloat
    private let onLastAppear: (() async -> Void)?
    private let card: (Item) -> Card

    private let columns = [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)]

    /// Creates a grid.
    ///
    /// - Parameters:
    ///   - items: The cards' data.
    ///   - margin: The space at the leading and trailing edges.
    ///   - onLastAppear: Runs when the last card appears. Pass `nil` when there are no more pages.
    ///   - card: Builds a card for an item.
    public init(
        items: [Item],
        margin: CGFloat = 15,
        onLastAppear: (() async -> Void)? = nil,
        @ViewBuilder card: @escaping (Item) -> Card
    ) {
        self.items = items
        self.margin = margin
        self.onLastAppear = onLastAppear
        self.card = card
    }

    public var body: some View {
        LazyVGrid(columns: columns, alignment: .leading, spacing: 20) {
            ForEach(items) { item in
                card(item)
                    .task {
                        guard item.id == items.last?.id else { return }
                        await onLastAppear?()
                    }
            }
        }
        .padding(.horizontal, margin)
    }
}

#Preview {
    struct Product: Identifiable {
        let id: String
    }

    return ScrollView {
        ProductGrid(items: ["headphones", "iphone", "laptopcomputer", "applewatch"].map(Product.init)) { product in
            CutoutImage(artwork: .symbol(product.id))
                .frame(height: 160)
                .photoTile()
        }
    }
}
