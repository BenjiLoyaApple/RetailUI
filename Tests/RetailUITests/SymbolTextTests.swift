import SwiftUI
import Testing
@testable import RetailUI

@MainActor
struct SymbolTextTests {
    private nonisolated static let symbols: [Character: Image] = ["\u{20C3}": Image(systemName: "star.fill")]

    private func size(_ text: some View) -> CGSize? {
        let renderer = ImageRenderer(content: text)
        renderer.scale = 1
        return renderer.cgImage.map { CGSize(width: $0.width, height: $0.height) }
    }

    @Test(arguments: [[:], symbols])
    func leavesOtherTextAlone(symbols: [Character: Image]) {
        // Given
        let price = "$1,099"

        // When
        let text = Text(price, symbols: symbols)

        // Then
        #expect(text == Text(verbatim: price))
    }

    @Test
    func drawsTheImageInPlaceOfItsCharacter() {
        // Given
        let price = "\u{20C3} 1,099"

        // When
        let text = Text(price, symbols: Self.symbols)

        // Then
        #expect(text != Text(verbatim: price))
    }

    @Test
    func keepsTheSizeOfTextWithoutSymbols() {
        // Given
        let plain = size(Text(verbatim: "$1,099"))

        // When
        let symbolText = size(SymbolText("$1,099").environment(\.textSymbols, Self.symbols))

        // Then
        #expect(symbolText == plain)
    }

    @Test(arguments: [0.4, 0.5, 0.82])
    func shrinksDownToTheSmallestScale(minimum: CGFloat) {
        // Given
        // When
        let scales = SymbolText.scales(downTo: minimum)

        // Then
        #expect(scales.first == 1)
        #expect(scales.last == minimum)
        #expect(scales == scales.sorted(by: >))
    }
}
