import SwiftUI

/// An order in a list: a phrase about it, the amount, its number, the steps and a cut out product photo.
///
/// The phrase appears letter by letter when the card scrolls into sight. Make its important words black
/// with ``SwiftUICore/Text/phraseAccent()``.
///
/// ```swift
/// OrderCard(
///     phrase: Text("Bringing you \(Text("iPhone 18 Pro").phraseAccent())"),
///     detail: "$1,099 · Dec 23, 2026",
///     number: "RA-7K2M9Q",
///     step: 2,
///     artwork: .url(photoURL)
/// )
/// ```
public struct OrderCard: View {
    private let phrase: Text
    private let detail: String
    private let number: String
    private let step: Int?
    private let artwork: ProductArtwork?
    private let isMuted: Bool

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var isRevealed = false

    /// Creates a card.
    ///
    /// - Parameters:
    ///   - phrase: What is happening with the order.
    ///   - detail: The line under the phrase, such as the amount and the date.
    ///   - number: The order's number.
    ///   - step: The current step of ``StepProgressBar``, or `nil` for a finished order, which makes the card lower.
    ///   - artwork: The first product's picture.
    ///   - isMuted: Takes the color out of the picture, for a canceled order.
    public init(phrase: Text, detail: String, number: String, step: Int?, artwork: ProductArtwork?, isMuted: Bool = false) {
        self.phrase = phrase
        self.detail = detail
        self.number = number
        self.step = step
        self.artwork = artwork
        self.isMuted = isMuted
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            phrase
                .font(.system(size: 20, weight: .bold))
                .tracking(-0.5)
                .foregroundStyle(Color(white: 0.58))
                .lineLimit(4)
                .minimumScaleFactor(0.7)
                .textRenderer(RevealTextRenderer(progress: isShown ? 1 : 0))
                .animation(.smooth(duration: 0.8), value: isRevealed)

            VStack(alignment: .leading, spacing: 2) {
                SymbolText(detail)
                    .font(.footnote.weight(.semibold))
                Text(number)
                    .font(.caption.weight(.medium))
                    .monospaced()
            }
            .foregroundStyle(.secondary)

            Spacer(minLength: 0)

            if let step {
                StepProgressBar(step: step, isShown: isShown)
                    .frame(width: 130)
            }
        }
        .frame(width: 218, alignment: .leading)
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .frame(height: step == nil ? 142 : 158)
        .photoTile(alignment: .trailing) {
            ZStack(alignment: .trailing) {
                CutoutImage(artwork: artwork, symbolSize: 70, glows: true)
                    .frame(width: photoSide, height: photoSide)
                    .padding(.trailing, 14)
                if isMuted {
                    Color.gray
                        .blendMode(.saturation)
                    Color.photoTile
                        .opacity(0.5)
                }
            }
        }
        .onScrollVisibilityChange(threshold: 0.2) { isVisible in
            if isVisible { isRevealed = true }
        }
    }

    private var isShown: Bool { isRevealed || reduceMotion }

    private var photoSide: CGFloat { step == nil ? 104 : 112 }
}

#Preview {
    ScrollView {
        OrderCard(
            phrase: Text("Bringing you \(Text(verbatim: "iPhone 18 Pro").phraseAccent()) and 2 more"),
            detail: "$1,124 · Dec 23, 2026",
            number: "RA-7K2M9Q",
            step: 2,
            artwork: .symbol("iphone.gen3")
        )
        OrderCard(
            phrase: Text("Canceled order for \(Text(verbatim: "Classic Tee").phraseAccent())"),
            detail: "$25 · Dec 20, 2026",
            number: "RA-3F8T1C",
            step: nil,
            artwork: .symbol("tshirt"),
            isMuted: true
        )
    }
    .padding(.horizontal, 15)
}
