import Testing
@testable import RetailUI

struct OrderItemCirclesTests {
    private let artworks: [ProductArtwork?] = [.symbol("tshirt"), .symbol("bolt"), nil, .symbol("bag")]

    @Test(arguments: [(1, 1, 1), (3, 3, 3), (3, 6, 2), (4, 4, 2), (0, 2, 0)])
    func leavesRoomForCounter(pictures: Int, itemsCount: Int, expected: Int) {
        // Given
        let artworks = Array(artworks.prefix(pictures))

        // When
        let shown = OrderItemCircles.shown(artworks, itemsCount: itemsCount)

        // Then
        #expect(shown.count == expected)
    }
}
