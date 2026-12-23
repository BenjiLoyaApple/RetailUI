import SwiftUI

/// A screen background with two soft lights that drift as `progress` grows.
///
/// ```swift
/// ScrollView { ... }
///     .background { GlowBackground(progress: filledFields / allFields) }
/// ```
public struct GlowBackground: View {
    private let progress: CGFloat
    private let trailing: Color
    private let leading: Color
    private let base: Color

    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// Creates a background that fills the whole screen.
    ///
    /// - Parameters:
    ///   - progress: Moves the lights from their first position at `0` to the last one at `1`.
    ///   - trailing: The light that starts at the trailing edge.
    ///   - leading: The light that starts at the leading edge.
    ///   - base: The color under the lights; white in light mode and near black in dark mode when `nil`.
    public init(progress: CGFloat = 0, trailing: Color = .orange, leading: Color = .indigo, base: Color? = nil) {
        self.progress = progress
        self.trailing = trailing
        self.leading = leading
        self.base = base ?? .canvas
    }

    public var body: some View {
        GeometryReader { proxy in
            let size = proxy.size
            let shift = reduceMotion ? 0 : progress

            ZStack {
                glow(trailing, opacity: 0.3, side: size.width * 0.9)
                    .position(x: size.width * (0.95 - 0.5 * shift), y: size.height * (0.3 + 0.2 * shift))
                glow(leading, opacity: 0.24, side: size.width)
                    .position(x: size.width * (0.05 + 0.4 * shift), y: size.height * (0.62 - 0.15 * shift))
            }
        }
        .background(base)
        .ignoresSafeArea()
        .animation(.smooth(duration: 0.9), value: progress)
    }

    private func glow(_ color: Color, opacity: Double, side: CGFloat) -> some View {
        Circle()
            .fill(RadialGradient(
                colors: [color.opacity(colorScheme == .dark ? opacity * 1.3 : opacity), color.opacity(0)],
                center: .center,
                startRadius: 0,
                endRadius: side / 2
            ))
            .frame(width: side, height: side)
    }
}

#Preview {
    @Previewable @State var progress: CGFloat = 0

    GlowBackground(progress: progress)
        .overlay {
            Button("Move") { progress = progress == 0 ? 1 : 0 }
        }
}
