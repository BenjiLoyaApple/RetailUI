import SwiftUI

extension View {
    /// Styles a text as a large gray phrase. Mark its important words with ``SwiftUICore/Text/phraseAccent()``.
    ///
    /// ```swift
    /// Text("\(Text("Alex Morgan").phraseAccent()) is waiting for you to confirm the order.")
    ///     .phraseStyle()
    /// ```
    ///
    /// - Parameter size: The font size.
    public func phraseStyle(size: CGFloat = 26) -> some View {
        font(.system(size: size, weight: .bold))
            .tracking(-0.8)
            .foregroundStyle(Color(white: 0.58))
            .fixedSize(horizontal: false, vertical: true)
            .contentTransition(.numericText())
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}

extension Text {
    /// Draws the words in the primary color inside a ``SwiftUICore/View/phraseStyle(size:)`` text.
    public func phraseAccent() -> Text {
        foregroundStyle(Color.primary)
    }
}

#Preview {
    Text("\(Text(verbatim: "Alex Morgan").phraseAccent()) is waiting for you to confirm the order.")
        .phraseStyle()
        .padding()
}
