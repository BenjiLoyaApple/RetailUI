import SwiftUI

/// An order for the people who pack it: who ordered, what, how much, and how far it is.
///
/// The bottom trailing corner is free for a button, such as ``ActionPill``.
///
/// ```swift
/// AdminOrderCard(customer: "Alex Morgan", product: "iPhone 18 Pro", detail: "Dec 23, 10:49 AM · Delivery",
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
    public static let height: CGFloat = 122

    private let customer: String
    private let product: String
    private let number: String?
    private let detail: String
    private let amount: String
    private let progress: Progress
    private let artwork: ProductArtwork?

    /// Creates a card.
    ///
    /// - Parameters:
    ///   - customer: The customer's name.
    ///   - product: What is in the order.
    ///   - number: The order's number, or `nil` to leave it out.
    ///   - detail: The third line, such as the date and the way of delivery.
    ///   - amount: The order's total.
    ///   - progress: The current step or the result.
    ///   - artwork: The first product's picture.
    public init(
        customer: String,
        product: String,
        number: String? = nil,
        detail: String,
        amount: String,
        progress: Progress,
        artwork: ProductArtwork?
    ) {
        self.customer = customer
        self.product = product
        self.number = number
        self.detail = detail
        self.amount = amount
        self.progress = progress
        self.artwork = artwork
    }

    public var body: some View {
        HStack(spacing: 14) {
            CutoutImage(artwork: artwork)
                .frame(width: 66, height: 78)

            VStack(alignment: .leading, spacing: 2) {
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    Text(customer)
                        .font(.headline)
                    Spacer(minLength: 0)
                    Text(amount)
                        .font(.subheadline.weight(.semibold))
                        .monospacedDigit()
                        .layoutPriority(1)
                }
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    Text(product)
                        .font(.subheadline)
                    Spacer(minLength: 0)
                    if let number {
                        Text(number)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .layoutPriority(1)
                    }
                }
                Text(detail)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .minimumScaleFactor(0.85)

                Spacer(minLength: 0)

                Group {
                    switch progress {
                    case .step(let step):
                        StepProgressBar(step: step)
                            .frame(width: 88)
                    case .finished(let title, let tint):
                        Text(title)
                            .font(.footnote.weight(.semibold))
                            .foregroundStyle(tint)
                    }
                }
                .frame(height: 32)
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
            detail: "Dec 23, 10:49 AM · Delivery",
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
            product: "Classic Tee and 2 more",
            number: "RA-3F8T1C",
            detail: "Dec 20, 6:12 PM · Pickup",
            amount: "$75",
            progress: .finished("Canceled", tint: .red),
            artwork: .symbol("tshirt")
        )
    }
    .padding()
}
