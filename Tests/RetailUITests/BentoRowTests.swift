import Testing
@testable import RetailUI

struct BentoRowTests {
    private struct Item: Identifiable, Equatable {
        let id: Int
    }

    private func items(_ count: Int) -> [Item] {
        (0..<count).map(Item.init)
    }

    private func ids(_ row: BentoRow<Item>) -> [Int] {
        switch row {
        case .wide(let item): [item.id]
        case .trio(let top, let tall, let bottom): [top.id, tall.id, bottom.id]
        case .duo(let leading, let trailing, _): [leading.id, trailing.id]
        }
    }

    @Test
    func eightItemsMixAllRowKinds() {
        // Given
        let items = items(8)

        // When
        let rows = BentoRow.rows(for: items)

        // Then
        #expect(rows == [
            .wide(items[0]),
            .trio(top: items[1], tall: items[2], bottom: items[3]),
            .duo(leading: items[4], trailing: items[5], isLeadingWide: true),
            .duo(leading: items[6], trailing: items[7], isLeadingWide: false)
        ])
    }

    @Test(arguments: 0...20)
    func everyItemAppearsOnceInOrder(count: Int) {
        // Given
        let items = items(count)

        // When
        let rows = BentoRow.rows(for: items)

        // Then
        #expect(rows.flatMap(ids) == items.map(\.id))
    }
}
