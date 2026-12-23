import SwiftUI

/// A text field on a gray tile with a title, a clear button and an error. A tap anywhere on the tile starts typing.
///
/// Set the keyboard with the usual modifiers.
///
/// ```swift
/// InputTile(title: "SKU", text: $sku, prompt: "Optional", error: skuError)
///     .textInputAutocapitalization(.characters)
/// ```
public struct InputTile: View {
    private let title: String
    @Binding private var text: String
    private let prompt: String
    private let error: String?
    private let isLarge: Bool
    private let lineLimit: ClosedRange<Int>?

    @FocusState private var isFocused: Bool

    /// Creates a tile.
    ///
    /// - Parameters:
    ///   - title: The field's name.
    ///   - text: The text.
    ///   - prompt: The text of an empty field.
    ///   - error: The error under the field, or `nil`.
    ///   - isLarge: Uses a larger bold font, for the main field of a form.
    ///   - lineLimit: Lets the field grow in height within this number of lines.
    public init(
        title: String,
        text: Binding<String>,
        prompt: String = "",
        error: String? = nil,
        isLarge: Bool = false,
        lineLimit: ClosedRange<Int>? = nil
    ) {
        self.title = title
        _text = text
        self.prompt = prompt
        self.error = error
        self.isLarge = isLarge
        self.lineLimit = lineLimit
    }

    public var body: some View {
        FieldTile(
            title: title,
            error: error,
            isFocused: isFocused,
            style: .plain,
            cornerRadius: 18,
            onClear: text.isEmpty ? nil : { text = "" }
        ) {
            field
                .textFieldStyle(.plain)
                .font(isLarge ? .system(size: 24, weight: .bold) : .body.weight(.semibold))
                .focused($isFocused)
        }
        .onTapGesture { isFocused = true }
    }

    @ViewBuilder
    private var field: some View {
        if let lineLimit {
            TextField(prompt, text: $text, axis: .vertical)
                .lineLimit(lineLimit)
        } else {
            TextField(prompt, text: $text)
        }
    }
}

#Preview {
    @Previewable @State var name = "iPhone 18 Pro"
    @Previewable @State var sku = ""

    VStack(spacing: 10) {
        InputTile(title: "Name", text: $name, isLarge: true)
        InputTile(title: "SKU", text: $sku, prompt: "Optional", error: "Enter SKU")
    }
    .padding()
}
