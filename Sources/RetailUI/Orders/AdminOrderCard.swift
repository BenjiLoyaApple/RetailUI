import SwiftUI

/// An order for the people who pack it: who ordered, what, how much, and how far it is.
///
/// The bottom trailing corner is free for a button, such as ``ActionPill``.
///
/// ```swift
/// AdminOrderCard(customer: "Alex Morgan", product: "iPhone 18 Pro", detail: "Delivery",
///                amount: "$1,099", progress: .step(0), artwork: .url(photoURL))
///     .overlay(alignment: .bottomTrailing) { confirmButton.padding(14) }
/// ```
public struct AdminOrderCard: View {
    /// What is shown at the bottom of the card.
    public enum Progress: Sendable {
        /// The current step of ``StepProgressBar``, from zero.
        case step(Int)
        /// The result of a finished order.
        case finished(String, tint: Color = .secondary)
    }

    /// The card's height.
    public static let height: CGFloat = 138

    private static let actionWidth: CGFloat = 120

    private let customer: String
    private let product: String
    private let number: String?
    private let detail: String
    private let amount: String
    private let progress: Progress
    private let artwork: ProductArtwork?
    private let otherArtworks: [ProductArtwork?]
    private let otherItemsCount: Int

    /// Creates a card.
    ///
    /// - Parameters:
    ///   - customer: The customer's name.
    ///   - product: The first product's name. A long one takes two smaller lines.
    ///   - number: The order's number next to the progress, or `nil` to leave it out.
    ///   - detail: The third line, such as the way of delivery.
    ///   - amount: The order's total.
    ///   - progress: The current step or the result.
    ///   - artwork: The first product's picture.
    ///   - otherArtworks: The other products' pictures, shown in ``OrderItemCircles`` after the name.
    ///   - otherItemsCount: How many items there are besides the first one.
    public init(
        customer: String,
        product: String,
        number: String? = nil,
        detail: String,
        amount: String,
        progress: Progress,
        artwork: ProductArtwork?,
        otherArtworks: [ProductArtwork?] = [],
        otherItemsCount: Int = 0
    ) {
        self.customer = customer
        self.product = product
        self.number = number
        self.detail = detail
        self.amount = amount
        self.progress = progress
        self.artwork = artwork
        self.otherArtworks = otherArtworks
        self.otherItemsCount = otherItemsCount
    }

    public var body: some View {
        HStack(spacing: 14) {
            CutoutImage(artwork: artwork)
                .frame(width: 68, height: 88)

            VStack(alignment: .leading, spacing: 4) {
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    Text(customer)
                        .font(.headline)
                    Spacer(minLength: 0)
                    SymbolText(amount)
                        .font(.subheadline.weight(.semibold))
                        .monospacedDigit()
                        .layoutPriority(1)
                }
                HStack(spacing: 8) {
                    ViewThatFits(in: .horizontal) {
                        Text(product)
                            .font(.subheadline)
                        Text(product)
                            .font(.footnote)
                            .lineLimit(2)
                            .minimumScaleFactor(0.8)
                    }
                    if otherItemsCount > 0 {
                        OrderItemCircles(artworks: otherArtworks, itemsCount: otherItemsCount, side: 26)
                            .fixedSize()
                    }
                }
                .frame(minHeight: 24)
                SymbolText(detail)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .minimumScaleFactor(0.85)

                Spacer(minLength: 0)

                HStack(spacing: 8) {
                    switch progress {
                    case .step(let step):
                        StepProgressBar(step: step)
                            .frame(maxWidth: 60)
                    case .finished(let title, let tint):
                        Text(title)
                            .font(.footnote.weight(.semibold))
                            .foregroundStyle(tint)
                    }
                    if let number {
                        Text(number)
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                            .layoutPriority(1)
                    }
                }
                .padding(.trailing, Self.actionWidth)
                .frame(height: 32)
                .padding(.top, -10)
            }
            .lineLimit(1)
        }
        .padding(14)
        .frame(height: Self.height)
        .photoTile(cornerRadius: 18)
    }
}

#Preview {
    VStack(spacing: 10) {
        AdminOrderCard(
            customer: "Alex Morgan",
            product: "iPhone 18 Pro",
            detail: "Delivery",
            amount: "$1,099",
            progress: .step(0),
            artwork: .symbol("iphone.gen3")
        )
        .overlay(alignment: .bottomTrailing) {
            ActionPill(title: "Confirm")
                .padding(14)
        }
        AdminOrderCard(
            customer: "Mia Chen",
            product: "Classic Tee",
            number: "RA-3F8T1C",
            detail: "Pickup",
            amount: "$75",
            progress: .finished("Canceled", tint: .red),
            artwork: .symbol("tshirt"),
            otherArtworks: [.symbol("bolt")],
            otherItemsCount: 2
        )
    }
    .padding()
}
