import SwiftUI
#if os(iOS)
import CoreMotion
#endif

/// Passes the device tilt to its content, for light and parallax effects such as ``SheenSurface``.
///
/// The tilt is `-1...1` on each axis, relative to how the device is usually held. It stays `.zero` on macOS,
/// in the simulator, while Reduce Motion is on, and while the view is scrolled off the screen.
public struct TiltReader<Content: View>: View {
    private let content: (CGSize) -> Content

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var tilt: CGSize = .zero
    @State private var isVisible = true

    /// Creates a reader.
    ///
    /// - Parameter content: Builds the content for the current tilt.
    public init(@ViewBuilder content: @escaping (CGSize) -> Content) {
        self.content = content
    }

    public var body: some View {
        content(tilt)
            .onScrollVisibilityChange(threshold: 0.05) { isVisible = $0 }
            #if os(iOS)
            .task(id: isVisible && !reduceMotion) {
                await follow()
            }
            #endif
    }

    #if os(iOS)
    private func follow() async {
        guard isVisible, !reduceMotion else { return }
        let manager = CMMotionManager()
        guard manager.isDeviceMotionAvailable else { return }
        manager.deviceMotionUpdateInterval = 1 / 30
        manager.startDeviceMotionUpdates()
        defer { manager.stopDeviceMotionUpdates() }

        var rest: (roll: Double, pitch: Double)?
        while !Task.isCancelled {
            if let gravity = manager.deviceMotion?.gravity {
                let base = rest ?? (gravity.x, gravity.y)
                rest = (base.roll + (gravity.x - base.roll) * 0.02, base.pitch + (gravity.y - base.pitch) * 0.02)
                let target = CGSize(
                    width: min(max((gravity.x - base.roll) * 3, -1), 1),
                    height: min(max((gravity.y - base.pitch) * 3, -1), 1)
                )
                if abs(target.width - tilt.width) + abs(target.height - tilt.height) > 0.01 {
                    withAnimation(.smooth(duration: 0.25)) { tilt = target }
                }
            }
            try? await Task.sleep(for: .milliseconds(33))
        }
    }
    #endif
}

#Preview {
    TiltReader { tilt in
        SheenSurface(tilt: tilt)
            .frame(width: 300, height: 190)
    }
    .padding()
}
