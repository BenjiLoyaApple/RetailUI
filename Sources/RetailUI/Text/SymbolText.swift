import SwiftUI

extension EnvironmentValues {
    /// Images that the components draw in place of characters the system font doesn't have, such as a new currency sign.
    ///
    /// Use custom symbols, so the sign follows the text's size, weight and color. VoiceOver reads the image's label.
    ///
    /// ```swift
    /// ContentView()
    ///     .environment(\.textSymbols, ["\u{20C3}": Image("dirham", label: Text("AED"))])
    /// ```
    @Entry public var textSymbols: [Character: Image] = [:]
}

extension Text {
    /// Creates a text shown as it is, with images in place of some characters.
    ///
    /// - Parameters:
    ///   - string: The text.
    ///   - symbols: The image for each character to replace.
    public init(_ string: String, symbols: [Character: Image]) {
        guard !symbols.isEmpty, string.contains(where: { symbols[$0] != nil }) else {
            self.init(verbatim: string)
            return
        }
        var text = Text(verbatim: "")
        var plain = ""
        for character in string {
            if let image = symbols[character] {
                text = Text("\(text)\(Text(verbatim: plain))\(Text(image))")
                plain = ""
            } else {
                plain.append(character)
            }
        }
        self = Text("\(text)\(Text(verbatim: plain))")
    }
}

/// A text that draws the images of ``SwiftUICore/EnvironmentValues/textSymbols`` in place of their characters.
///
/// ```swift
/// SymbolText("\u{20C3} 1,099")
///     .font(.headline)
/// ```
public struct SymbolText: View {
    private let string: String

    @Environment(\.textSymbols) private var symbols
    @Environment(\.font) private var font
    @Environment(\.lineLimit) private var lineLimit
    @Environment(\.minimumScaleFactor) private var minimumScaleFactor

    /// Creates a text shown as it is, without localization.
    public init(_ string: String) {
        self.string = string
    }

    public var body: some View {
        content
            .imageScale(.medium)
    }

    @ViewBuilder
    private var content: some View {
        if scales.count > 1 {
            ViewThatFits(in: .horizontal) {
                ForEach(scales, id: \.self) { scale in
                    Text(string, symbols: symbols)
                        .font((font ?? .body).scaled(by: scale))
                }
            }
            .minimumScaleFactor(1)
        } else {
            Text(string, symbols: symbols)
        }
    }

    // `minimumScaleFactor` shrinks the letters but not the images between them.
    private var scales: [CGFloat] {
        guard lineLimit == 1, minimumScaleFactor < 1, string.contains(where: { symbols[$0] != nil }) else { return [1] }
        return Self.scales(downTo: minimumScaleFactor)
    }

    static func scales(downTo minimum: CGFloat) -> [CGFloat] {
        Array(stride(from: 1, to: minimum, by: -0.05)) + [minimum]
    }
}

#Preview {
    VStack(alignment: .leading) {
        SymbolText("★ 1,099")
            .font(.largeTitle.bold())
        SymbolText("$1,099")
            .font(.largeTitle.bold())
        SymbolText("★ 1,099,000")
            .font(.largeTitle.bold())
            .lineLimit(1)
            .minimumScaleFactor(0.4)
            .frame(width: 120)
    }
    .environment(\.textSymbols, ["★": Image(systemName: "star.fill")])
    .padding()
}
