import SwiftUI

/// An ``InputTile`` for an amount of money kept in minor units, such as cents.
///
/// You decide how the amount is written and read, so the tile works with any currency and number format.
///
/// ```swift
/// MoneyTile(
///     title: "Price",
///     amount: $priceMinor,
///     invalidMessage: "Enter a valid price.",
///     format: { Money.editableText($0) },
///     parse: { Money.minor(from: $0) }
/// )
/// ```
public struct MoneyTile: View {
    private let title: String
    @Binding private var amount: Int?
    private let prompt: String
    private let invalidMessage: String
    private let isLarge: Bool
    private let format: (Int) -> String
    private let parse: (String) -> Int?

    @State private var text = ""

    /// Creates a tile.
    ///
    /// - Parameters:
    ///   - title: The field's name.
    ///   - amount: The amount in minor units, or `nil` while the text isn't an amount.
    ///   - prompt: The text of an empty field.
    ///   - invalidMessage: The error for a text that isn't an amount.
    ///   - isLarge: Uses a larger bold font.
    ///   - format: Turns an amount into the text to edit.
    ///   - parse: Reads an amount from the text.
    public init(
        title: String,
        amount: Binding<Int?>,
        prompt: String = "0",
        invalidMessage: String,
        isLarge: Bool = false,
        format: @escaping (Int) -> String,
        parse: @escaping (String) -> Int?
    ) {
        self.title = title
        _amount = amount
        self.prompt = prompt
        self.invalidMessage = invalidMessage
        self.isLarge = isLarge
        self.format = format
        self.parse = parse
    }

    public var body: some View {
        InputTile(
            title: title,
            text: $text,
            prompt: prompt,
            error: text.isEmpty || amount != nil ? nil : invalidMessage,
            isLarge: isLarge
        )
        #if os(iOS)
        .keyboardType(.decimalPad)
        #endif
        .onChange(of: text) { _, text in
            amount = parse(text)
        }
        .onChange(of: amount, initial: true) { _, amount in
            guard amount != parse(text) else { return }
            text = amount.map(format) ?? ""
        }
    }
}

#Preview {
    @Previewable @State var price: Int? = 109_900

    MoneyTile(
        title: "Price",
        amount: $price,
        invalidMessage: "Enter a valid price.",
        format: { String($0 / 100) },
        parse: { Int($0).map { $0 * 100 } }
    )
    .padding()
}
