enum BentoRow<Item: Identifiable>: Identifiable {
    case wide(Item)
    case trio(top: Item, tall: Item, bottom: Item)
    case duo(leading: Item, trailing: Item, isLeadingWide: Bool)

    var id: Item.ID {
        switch self {
        case .wide(let item): item.id
        case .trio(let top, _, _): top.id
        case .duo(let leading, _, _): leading.id
        }
    }

    static func rows(for items: [Item]) -> [BentoRow] {
        var rest = items[...]
        var rows: [BentoRow] = []
        var step = 0

        while let first = rest.popFirst() {
            switch (step % 4, rest.count) {
            case (0, _), (_, 0):
                rows.append(.wide(first))
            case (1, 2...):
                rows.append(.trio(top: first, tall: rest.removeFirst(), bottom: rest.removeFirst()))
            default:
                rows.append(.duo(leading: first, trailing: rest.removeFirst(), isLeadingWide: step % 4 != 3))
            }
            step += 1
        }
        return rows
    }
}

extension BentoRow: Equatable where Item: Equatable {}
