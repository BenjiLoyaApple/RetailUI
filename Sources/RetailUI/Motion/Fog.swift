import SwiftUI

extension View {
    /// Blurs, fades and slightly shrinks the view, as if it were behind fog.
    ///
    /// - Parameters:
    ///   - amount: `0` shows the view as it is, `1` hides it.
    ///   - scales: Pass `false` to keep the size, for example while Reduce Motion is on.
    public func fog(_ amount: Double, scales: Bool = true) -> some View {
        scaleEffect(scales ? 1 - 0.14 * amount : 1)
            .blur(radius: 16 * amount)
            .opacity(1 - amount)
    }

    /// Brings the view out of fog, later for a higher `index`, so a list of views appears as a wave.
    ///
    /// ```swift
    /// ForEach(Array(tiles.enumerated()), id: \.element.id) { index, tile in
    ///     TileView(tile)
    ///         .fogEntrance(index: index, isShown: isShown)
    /// }
    /// .onAppear { isShown = true }
    /// ```
    ///
    /// - Parameters:
    ///   - index: The view's place in the wave.
    ///   - isShown: Starts the entrance when it becomes `true`.
    ///   - scales: Pass `false` to keep the size, for example while Reduce Motion is on.
    public func fogEntrance(index: Int, isShown: Bool, scales: Bool = true) -> some View {
        fog(isShown ? 0 : 1, scales: scales)
            .animation(.smooth(duration: 0.7).delay(Double(index) * 0.09), value: isShown)
    }
}

/// A transition that brings a view in and out of fog.
///
/// ```swift
/// if let photo {
///     photo.transition(FogTransition())
/// }
/// ```
public struct FogTransition: Transition {
    private let blendMode: BlendMode
    private let scales: Bool

    /// Creates a transition.
    ///
    /// - Parameters:
    ///   - blendMode: The view's blend mode, kept during the transition.
    ///   - scales: Pass `false` to keep the size, for example while Reduce Motion is on.
    public init(blendMode: BlendMode = .normal, scales: Bool = true) {
        self.blendMode = blendMode
        self.scales = scales
    }

    public func body(content: Content, phase: TransitionPhase) -> some View {
        content
            .fog(phase.isIdentity ? 0 : 1, scales: scales)
            .blendMode(blendMode)
    }
}

#Preview {
    @Previewable @State var isShown = true

    VStack {
        HStack {
            ForEach(0..<4, id: \.self) { index in
                Image(systemName: "bag.fill")
                    .font(.largeTitle)
                    .fogEntrance(index: index, isShown: isShown)
            }
        }
        .frame(height: 120)

        Button("Toggle") { isShown.toggle() }
    }
    .padding()
}
