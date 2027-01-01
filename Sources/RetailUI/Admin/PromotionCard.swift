import SwiftUI

/// A campaign: a dark cover with the title, then its state, dates, code and discount on a glass card.
///
/// ```swift
/// Button { edit(promotion) } label: {
///     PromotionCard(title: "Short Escape", subtitle: "10% off", kind: "Promo code", status: "Live", period: "Always", code: "SHORT10", discount: "10%") {
///         AsyncImage(url: promotion.photoURL) { $0.resizable().scaledToFill() } placeholder: { Color.purple }
///     }
/// }
/// .buttonStyle(.pressable)
/// ```
public struct PromotionCard<Cover: View>: View {
    private let title: String
    private let subtitle: String?
    private let kind: String
    private let status: String
    private let period: String
    private let code: String?
    private let discount: String?
    private let cover: Cover

    /// Creates a card. Texts are shown as they are.
    ///
    /// - Parameters:
    ///   - title: The campaign's title.
    ///   - subtitle: The line under the title.
    ///   - kind: The campaign's type, above the title.
    ///   - status: The campaign's state.
    ///   - period: The campaign's dates.
    ///   - code: The promo code.
    ///   - discount: The formatted discount.
    ///   - cover: The photo behind the title.
    public init(
        title: String,
        subtitle: String? = nil,
        kind: String,
        status: String,
        period: String,
        code: String? = nil,
        discount: String? = nil,
        @ViewBuilder cover: () -> Cover
    ) {
        self.title = title
        self.subtitle = subtitle
        self.kind = kind
        self.status = status
        self.period = period
        self.code = code
        self.discount = discount
        self.cover = cover()
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Color.black
                .frame(height: 122)
                .overlay {
                    cover
                }
                .overlay {
                    LinearGradient(
                        colors: [.black.opacity(0.38), .black.opacity(0.15), .black.opacity(0.83)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                }
                .overlay {
                    coverText
                }
                .clipped()
                .allowsHitTesting(false)

            summary
                .padding(.horizontal, 10)
                .padding(.bottom, 9)
        }
        .card()
    }

    private var coverText: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(kind)
                .font(.caption2.weight(.semibold))
                .textCase(.uppercase)
                .foregroundStyle(.white.opacity(0.85))
                .lineLimit(1)

            Spacer(minLength: 4)

            SymbolText(title)
                .font(.system(size: 20, weight: .semibold))
                .foregroundStyle(.white)
                .lineLimit(2)
                .help(title)

            if let subtitle, !subtitle.isEmpty {
                SymbolText(subtitle)
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.9))
                    .lineLimit(1)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(10)
    }

    private var summary: some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(status)
                .font(.caption.weight(.medium))
                .lineLimit(1)

            Text(period)
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineLimit(1)
                .help(period)

            HStack(spacing: 6) {
                if let code {
                    Text(code)
                        .monospaced()
                }
                if let discount {
                    SymbolText(discount)
                }
                Spacer(minLength: 0)

                Image(systemName: "chevron.right")
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(.secondary)
            }
            .font(.callout.weight(.medium))
            .lineLimit(1)
            .frame(height: 16)
        }
    }
}

/// Cards in a line that snaps to a card. Three fit the width of a wide window.
public struct CardCarousel<Item: Identifiable, Card: View>: View {
    private let items: [Item]
    private let card: (Item) -> Card

    /// Creates a carousel.
    ///
    /// - Parameters:
    ///   - items: The cards' data.
    ///   - card: The card of an item.
    public init(items: [Item], @ViewBuilder card: @escaping (Item) -> Card) {
        self.items = items
        self.card = card
    }

    public var body: some View {
        ScrollView(.horizontal) {
            LazyHStack(spacing: 14) {
                ForEach(items) { item in
                    card(item)
                        .containerRelativeFrame(.horizontal) { width, _ in
                            min(340, max(238, (width - 28) / 3))
                        }
                }
            }
            .scrollTargetLayout()
        }
        .contentMargins(6, for: .scrollContent)
        .scrollTargetBehavior(.viewAligned)
        .scrollIndicators(.hidden)
    }
}

#Preview {
    PromotionCard(
        title: "Short Escape",
        subtitle: "10% off accessories",
        kind: "Promo code",
        status: "Live",
        period: "Always",
        code: "SHORT10",
        discount: "10%"
    ) {
        LinearGradient(colors: [.purple, .pink], startPoint: .topLeading, endPoint: .bottomTrailing)
    }
    .frame(width: 300)
    .padding()
}
