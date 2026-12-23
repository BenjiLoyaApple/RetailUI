import DesignKit
import SwiftUI

/// A price with the old one crossed out next to it. A discounted price is red.
///
/// ```swift
/// PriceLabel("$999", oldPrice: "$1,099")
///
/// PriceLabel(amount: variant.priceMinor, oldAmount: variant.oldPriceMinor) { $0.money() }  // the digits roll
/// ```
public struct PriceLabel: View {
    private enum Price: Equatable {
        case text(String)
        case amount(Int)
    }

    private let price: Price
    private let oldPrice: Price?
    private let font: Font
    private let format: (Int) -> String

    /// Creates a label for ready texts.
    ///
    /// - Parameters:
    ///   - price: The price.
    ///   - oldPrice: The price before the discount, or `nil`.
    ///   - font: The price's font.
    public init(_ price: String, oldPrice: String? = nil, font: Font = .subheadline) {
        self.price = .text(price)
        self.oldPrice = oldPrice.map(Price.text)
        self.font = font
        format = { _ in "" }
    }

    /// Creates a label whose digits roll when the amount changes, for example with the chosen size.
    ///
    /// - Parameters:
    ///   - amount: The price.
    ///   - oldAmount: The price before the discount, or `nil`.
    ///   - font: The price's font.
    ///   - format: Turns an amount into text.
    public init(amount: Int, oldAmount: Int? = nil, font: Font = .subheadline, format: @escaping (Int) -> String) {
        price = .amount(amount)
        oldPrice = oldAmount.map(Price.amount)
        self.font = font
        self.format = format
    }

    public var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 6) {
            label(price)
                .font(font)
                .fontWeight(.semibold)
                .foregroundStyle(oldPrice == nil ? Color.primary : Color.red)

            if let oldPrice {
                label(oldPrice, appearanceOffset: 0)
                    .font(.caption)
                    .strikethrough()
                    .foregroundStyle(.secondary)
            }
        }
        .lineLimit(1)
        .minimumScaleFactor(0.8)
        .animation(isRolling ? .smooth : nil, value: oldPrice)
    }

    private var isRolling: Bool {
        if case .amount = price { true } else { false }
    }

    @ViewBuilder
    private func label(_ price: Price, appearanceOffset: Int = 600) -> some View {
        switch price {
        case .text(let text): Text(text)
        case .amount(let amount): AnimatedNumberText(value: amount, format: format, appearanceOffset: appearanceOffset)
        }
    }
}

#Preview {
    @Previewable @State var amount = 999

    VStack(alignment: .leading, spacing: 12) {
        PriceLabel("$1,099")
        PriceLabel("$999", oldPrice: "$1,099")
        PriceLabel(amount: amount, oldAmount: 1_299, font: .title3) { "$\($0.formatted())" }
            .onTapGesture { amount += 200 }
    }
}
