import SwiftUI

/// Columns of cards that can load the next page when the last card appears.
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
    private let columns: [GridItem]
    private let margin: CGFloat
    private let onLastAppear: (() async -> Void)?
    private let card: (Item) -> Card

    /// Creates a grid.
    ///
    /// - Parameters:
    ///   - items: The cards' data.
    ///   - columns: The number of cards in a row. Two fit an iPhone, three an open iPhone Duo in portrait.
    ///   - margin: The space at the leading and trailing edges.
    ///   - onLastAppear: Runs when the last card appears. Pass `nil` when there are no more pages.
    ///   - card: Builds a card for an item.
    public init(
        items: [Item],
        columns: Int = 2,
        margin: CGFloat = 15,
        onLastAppear: (() async -> Void)? = nil,
        @ViewBuilder card: @escaping (Item) -> Card
    ) {
        self.items = items
        self.columns = Array(repeating: GridItem(.flexible(), spacing: 12), count: columns)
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
