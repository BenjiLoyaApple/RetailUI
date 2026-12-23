import SwiftUI

/// A dark card surface with a band of light that moves with scrolling and tilt.
///
/// Read the tilt with ``TiltReader`` and put your content over the surface:
///
/// ```swift
/// TiltReader { tilt in
///     Text("Gold Member")
///         .frame(maxWidth: .infinity, minHeight: 180)
///         .background { SheenSurface(tilt: tilt) }
/// }
/// ```
public struct SheenSurface: View {
    private struct Ring {
        let diameter: CGFloat
        let shift: CGFloat
    }

    private static let rings = [Ring(diameter: 260, shift: 16), Ring(diameter: 360, shift: 30), Ring(diameter: 470, shift: 46)]

    private let cornerRadius: CGFloat
    private let tilt: CGSize

    /// Creates a surface.
    ///
    /// - Parameters:
    ///   - cornerRadius: The corner radius.
    ///   - tilt: The device tilt, `-1...1` on each axis.
    public init(cornerRadius: CGFloat = 26, tilt: CGSize = .zero) {
        self.cornerRadius = cornerRadius
        self.tilt = tilt
    }

    public var body: some View {
        LinearGradient(
            colors: [Color(white: 0.2), Color(white: 0.1), Color(white: 0.04)],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        .overlay { rings }
        .overlay { sheen }
        .overlay {
            RoundedRectangle(cornerRadius: cornerRadius)
                .strokeBorder(.white.opacity(0.12), lineWidth: 0.5)
        }
        .clipShape(.rect(cornerRadius: cornerRadius))
        .allowsHitTesting(false)
    }

    private var rings: some View {
        ZStack {
            ForEach(Self.rings, id: \.diameter) { ring in
                Circle()
                    .stroke(.white.opacity(0.07))
                    .frame(width: ring.diameter, height: ring.diameter)
                    .frame(width: 0, height: 0)
                    .offset(x: -tilt.width * ring.shift, y: -tilt.height * ring.shift)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)
                    .visualEffect { [shift = ring.shift] content, proxy in
                        content.offset(x: -Self.scrollOffset(proxy) * shift / 200)
                    }
            }
        }
    }

    private var sheen: some View {
        LinearGradient(
            stops: [
                .init(color: .clear, location: 0.42),
                .init(color: .white.opacity(0.16), location: 0.5),
                .init(color: .clear, location: 0.58)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        .scaleEffect(2)
        .offset(x: tilt.width * 110)
        .visualEffect { content, proxy in
            content.offset(x: Self.scrollOffset(proxy))
        }
    }

    nonisolated private static func scrollOffset(_ proxy: GeometryProxy) -> CGFloat {
        var offset: CGFloat = 0
        if let height = proxy.bounds(of: .scrollView(axis: .vertical))?.height, height > 0 {
            offset += (proxy.frame(in: .scrollView(axis: .vertical)).midY / height - 0.5) * 320
        }
        if let width = proxy.bounds(of: .scrollView(axis: .horizontal))?.width, width > 0 {
            offset -= (proxy.frame(in: .scrollView(axis: .horizontal)).midX / width - 0.5) * 260
        }
        return offset
    }
}

#Preview {
    ScrollView {
        VStack(spacing: 16) {
            ForEach(0..<8, id: \.self) { _ in
                SheenSurface()
                    .frame(height: 160)
            }
        }
        .padding()
    }
}
