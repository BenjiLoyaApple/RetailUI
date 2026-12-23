import SwiftUI

/// The moments of a ``PackingBag`` animation, to play a sound or a haptic with them.
public enum PackingMoment: Equatable, Sendable {
    /// The bag jumps in.
    case appeared
    /// An item falls into the bag. `itemsLeft` is `0` for the last one.
    case landed(itemsLeft: Int)
    /// Everything is in the bag and the check mark appears.
    case packed
    /// The confetti has settled.
    case finished
}

/// The purchase falling into a ``PaperBag``, with confetti at the end. For the screen after checkout.
///
/// It plays once when it appears. While Reduce Motion is on, the bag is packed at once.
///
/// ```swift
/// PackingBag(artworks: order.items.map(\.artwork), logo: Image(.logo)) { moment in
///     if moment == .packed { isPacked = true }
/// }
/// ```
public struct PackingBag: View {
    private let artworks: [ProductArtwork?]
    private let logo: Image?
    private let onMoment: (PackingMoment) -> Void

    private static let itemSide: CGFloat = 104

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var isShown = false
    @State private var droppedCount = 0
    @State private var bumps = 0
    @State private var isPacked = false
    @State private var burst = 0

    /// Creates a bag.
    ///
    /// - Parameters:
    ///   - artworks: The products' pictures. The first three are shown.
    ///   - logo: A picture or a symbol printed on the bag.
    ///   - onMoment: Runs at every moment of the animation.
    public init(artworks: [ProductArtwork?], logo: Image? = nil, onMoment: @escaping (PackingMoment) -> Void = { _ in }) {
        self.artworks = Array(artworks.prefix(3))
        self.logo = logo
        self.onMoment = onMoment
    }

    public var body: some View {
        PaperBag(logo: logo) {
            ForEach(Array(artworks.enumerated()), id: \.offset) { index, artwork in
                item(artwork, index: index)
            }
        }
        .overlay(alignment: .bottomTrailing) { badge }
        .keyframeAnimator(initialValue: Squash(), trigger: bumps) { content, squash in
            content
                .scaleEffect(x: squash.x, y: squash.y, anchor: .bottom)
        } keyframes: { @Sendable _ in
            KeyframeTrack(\.x) {
                CubicKeyframe(1.04, duration: 0.09)
                SpringKeyframe(1, duration: 0.5, spring: .bouncy(duration: 0.35, extraBounce: 0.2))
            }
            KeyframeTrack(\.y) {
                CubicKeyframe(0.94, duration: 0.09)
                SpringKeyframe(1, duration: 0.5, spring: .bouncy(duration: 0.35, extraBounce: 0.2))
            }
        }
        .compositingGroup()
        .scaleEffect(isShown ? 1 : 0.4, anchor: .bottom)
        .opacity(isShown ? 1 : 0)
        .overlay {
            ParticleBurst(trigger: burst)
                .frame(width: 440, height: 1000)
                .offset(y: -60)
        }
        .task { await pack() }
    }

    // MARK: - Layers
    private func item(_ artwork: ProductArtwork?, index: Int) -> some View {
        let isDropped = droppedCount > index
        let lane = CGFloat(index) - CGFloat(artworks.count - 1) / 2

        return CutoutImage(artwork: artwork, symbolSize: 62)
            .environment(\.colorScheme, .dark)
            .frame(width: Self.itemSide, height: Self.itemSide)
            .rotationEffect(.degrees(Double(lane) * (isDropped ? 13 : 60)))
            .position(PaperBag<EmptyView>.rimCenter)
            .offset(x: lane * (isDropped ? 38 : 110), y: isDropped ? 0 : -440)
            .opacity(isDropped ? 1 : 0)
    }

    private var badge: some View {
        Image(systemName: "checkmark")
            .font(.system(size: 22, weight: .bold))
            .foregroundStyle(Color.canvas)
            .frame(width: 52, height: 52)
            .background(Color.primary, in: .circle)
            .overlay {
                Circle()
                    .stroke(Color.canvas, lineWidth: 4)
            }
            .scaleEffect(isPacked ? 1 : 0.01)
            .rotationEffect(.degrees(isPacked ? 0 : -60))
            .opacity(isPacked ? 1 : 0)
            .offset(x: -8, y: 14)
            .animation(.bouncy(duration: 0.5, extraBounce: 0.2), value: isPacked)
    }

    // MARK: - Motion
    private func pack() async {
        guard !isShown else { return }
        guard !reduceMotion else {
            isShown = true
            droppedCount = artworks.count
            isPacked = true
            onMoment(.packed)
            onMoment(.finished)
            return
        }

        withAnimation(.bouncy(duration: 0.5, extraBounce: 0.1)) { isShown = true }
        onMoment(.appeared)
        try? await Task.sleep(for: .seconds(0.45))
        await waitForPhotos()

        for index in artworks.indices {
            withAnimation(.timingCurve(0.45, 0, 0.85, 0.75, duration: 0.5)) {
                droppedCount = index + 1
            } completion: {
                bumps += 1
                onMoment(.landed(itemsLeft: artworks.count - 1 - index))
            }
            try? await Task.sleep(for: .seconds(0.32))
        }

        try? await Task.sleep(for: .seconds(0.3))
        bumps += 1
        burst += 1
        isPacked = true
        onMoment(.packed)

        try? await Task.sleep(for: .seconds(0.8))
        guard !Task.isCancelled else { return }
        onMoment(.finished)
    }

    private func waitForPhotos() async {
        var isReady = false
        Task {
            for artwork in artworks {
                _ = await ProductCutout.photo(for: .init(artwork: artwork, isDark: true))
            }
            isReady = true
        }
        let deadline = ContinuousClock.now + .seconds(1.5)
        while !isReady, ContinuousClock.now < deadline, !Task.isCancelled {
            try? await Task.sleep(for: .milliseconds(50))
        }
    }
}

private struct Squash {
    var x: CGFloat = 1
    var y: CGFloat = 1
}

#Preview {
    PackingBag(artworks: [.symbol("iphone.gen3"), .symbol("tshirt"), .symbol("bolt.circle")])
        .frame(maxWidth: .infinity, maxHeight: .infinity)
}
