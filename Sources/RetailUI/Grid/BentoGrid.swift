import SwiftUI

/// The space a card gets in a ``BentoGrid``.
public enum BentoCardSize: Sendable {
    /// Wider than tall.
    case wide
    /// Taller than wide.
    case tall
    /// Small.
    case compact
}

/// A grid of cards in mixed sizes: wide, tall and compact ones alternate down the page.
///
/// Any number of items fills the grid without gaps, and the cards come out of a blur one after another.
///
/// ```swift
/// ScrollView {
///     BentoGrid(items: categories) { category, size in
///         CategoryCard(category, size: size)
///     }
/// }
/// ```
public struct BentoGrid<Item: Identifiable, Card: View>: View {
    private let items: [Item]
    private let spacing: CGFloat
    private let margin: CGFloat
    private let card: (Item, BentoCardSize) -> Card

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var isShown = false

    /// Creates a grid.
    ///
    /// - Parameters:
    ///   - items: The cards' data, in reading order.
    ///   - spacing: The space between cards.
    ///   - margin: The space at the leading and trailing edges.
    ///   - card: Builds a card for an item and the size it gets. The card should fill its frame.
    public init(
        items: [Item],
        spacing: CGFloat = 10,
        margin: CGFloat = 15,
        @ViewBuilder card: @escaping (Item, BentoCardSize) -> Card
    ) {
        self.items = items
        self.spacing = spacing
        self.margin = margin
        self.card = card
    }

    public var body: some View {
        VStack(spacing: spacing) {
            ForEach(BentoRow.rows(for: items)) { row in
                switch row {
                case .wide(let item):
                    cell(item, .wide)
                        .frame(height: 220)
                case .trio(let top, let tall, let bottom):
                    HStack(spacing: spacing) {
                        VStack(spacing: spacing) {
                            cell(top, .compact)
                            cell(bottom, .compact)
                        }
                        cell(tall, .tall)
                    }
                    .frame(height: 310)
                case .duo(let leading, let trailing, let isLeadingWide):
                    HStack(spacing: spacing) {
                        cell(leading, isLeadingWide ? .wide : .compact)
                            .containerRelativeFrame(.horizontal) { [spacing, margin] width, _ in
                                max(width - margin * 2 - spacing, 0) * (isLeadingWide ? 0.6 : 0.4)
                            }
                        cell(trailing, isLeadingWide ? .compact : .wide)
                    }
                    .frame(height: 170)
                }
            }
        }
        .padding(.horizontal, margin)
        .onAppear { isShown = true }
    }

    private func cell(_ item: Item, _ size: BentoCardSize) -> some View {
        card(item, size)
            .fogEntrance(index: items.firstIndex { $0.id == item.id } ?? 0, isShown: isShown, scales: !reduceMotion)
    }
}

#Preview {
    struct Category: Identifiable {
        let id: String
    }

    return ScrollView {
        BentoGrid(items: ["headphones", "iphone", "laptopcomputer", "applewatch", "tv", "camera"].map(Category.init)) { category, _ in
            Image(systemName: category.id)
                .font(.system(size: 44, weight: .light))
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .photoTile()
        }
    }
}
