import SwiftUI
import Testing
@testable import RetailUI

@MainActor
struct FlowLayoutTests {
    private func height(boxes: Int, width: CGFloat) -> CGFloat? {
        let renderer = ImageRenderer(content: FlowLayout(spacing: 10) {
            ForEach(0..<boxes, id: \.self) { _ in
                Color.black
                    .frame(width: 40, height: 20)
            }
        }
        .frame(width: width))
        renderer.scale = 1
        return renderer.cgImage.map { CGFloat($0.height) }
    }

    @Test(arguments: [(1, 20), (2, 20), (3, 50), (5, 80)])
    func wrapsToTheNextLine(boxes: Int, expected: CGFloat) {
        // Given
        let width: CGFloat = 100

        // When
        let height = height(boxes: boxes, width: width)

        // Then
        #expect(height == expected)
    }
}
