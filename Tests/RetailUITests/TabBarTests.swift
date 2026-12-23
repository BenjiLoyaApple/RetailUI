import SwiftUI
import Testing
@testable import RetailUI

@MainActor
struct TabBarTests {
    @Test(arguments: [288.0, 343.0, 380.0])
    func touchFindsTab(width: Double) {
        // Given
        let layout = TabBarLayout(width: width, count: 5)

        // When
        let centers = (0..<5).map { (CGFloat($0) + 0.5) * layout.slot }
        let forward = centers.map { layout.index(at: $0, direction: .leftToRight) }
        let reverse = centers.map { layout.index(at: $0, direction: .rightToLeft) }

        // Then
        #expect(layout.slot >= 44)
        #expect(layout.height >= 44)
        #expect(forward == [0, 1, 2, 3, 4])
        #expect(reverse == [4, 3, 2, 1, 0])
        #expect(layout.index(at: -20, direction: .leftToRight) == 0)
        #expect(layout.index(at: width + 20, direction: .leftToRight) == 4)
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
