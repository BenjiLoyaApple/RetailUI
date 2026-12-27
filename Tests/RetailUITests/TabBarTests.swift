import SwiftUI
import Testing
@testable import RetailUI

@MainActor
struct TabBarTests {
    @Test(arguments: [288.0, 343.0, 380.0])
    func touchFindsTab(width: Double) {
        // Given
        let layout = TabBarLayout(length: width, count: 5, axis: .horizontal)

        // When
        let centers = (0..<5).map { CGPoint(x: (CGFloat($0) + 0.5) * layout.slot, y: 20) }
        let forward = centers.map { layout.index(at: $0, direction: .leftToRight) }
        let reverse = centers.map { layout.index(at: $0, direction: .rightToLeft) }

        // Then
        #expect(layout.slot >= 44)
        #expect(layout.thickness >= 44)
        #expect(forward == [0, 1, 2, 3, 4])
        #expect(reverse == [4, 3, 2, 1, 0])
        #expect(layout.index(at: CGPoint(x: -20, y: 20), direction: .leftToRight) == 0)
        #expect(layout.index(at: CGPoint(x: width + 20, y: 20), direction: .leftToRight) == 4)
    }

    @Test
    func touchFindsTabInVerticalBar() {
        // Given
        let layout = TabBarLayout(length: 260, count: 5, axis: .vertical)

        // When
        let centers = (0..<5).map { CGPoint(x: 25, y: (CGFloat($0) + 0.5) * layout.slot) }
        let forward = centers.map { layout.index(at: $0, direction: .leftToRight) }
        let reverse = centers.map { layout.index(at: $0, direction: .rightToLeft) }

        // Then
        #expect(layout.size == CGSize(width: 50, height: 260))
        #expect(layout.slotSize == CGSize(width: 50, height: 52))
        #expect(forward == [0, 1, 2, 3, 4])
        #expect(reverse == [0, 1, 2, 3, 4])
        #expect(layout.isAlongBar(CGSize(width: 4, height: 30)))
        #expect(!layout.isAlongBar(CGSize(width: 30, height: 4)))
        #expect(!layout.isNearBar(CGSize(width: 60, height: 90)))
    }

    @Test
    func scrollDirectionChanges() {
        // Given
        let motion = TabBarMotion()

        // When
        motion.scroll(from: 0, to: 24)
        let partial = motion.progress
        motion.scroll(from: 24, to: 160)
        let compact = motion.progress
        motion.scroll(from: 160, to: 156)
        motion.settle(velocity: 0)
        let settled = motion.progress
        motion.scroll(from: 156, to: 95)
        motion.settle(velocity: 0)

        // Then
        #expect(partial == 0.24)
        #expect(compact == 1)
        #expect(settled == 1)
        #expect(motion.progress == 0)
    }
}
