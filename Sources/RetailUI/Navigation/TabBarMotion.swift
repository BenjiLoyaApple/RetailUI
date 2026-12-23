import SwiftUI

/// Shrinks a ``FloatingTabBar`` while the user scrolls down and expands it on the way back.
///
/// Create one next to the bar and put it in the environment of the screens.
@MainActor
@Observable
public final class TabBarMotion {
    /// `0` is the full size, `1` the small one.
    public private(set) var progress: CGFloat = 0

    /// Creates the state at full size.
    public init() {}

    func scroll(from old: CGFloat, to new: CGFloat) {
        let next = new <= 0 ? 0 : min(1, max(0, progress + (new - old) / 100))
        if progress != next { progress = next }
    }

    func settle(velocity: CGFloat) {
        progress = progress + velocity / 500 > 0.5 ? 1 : 0
    }

    /// Brings the bar back to its full size, for example after a tab change.
    public func expand() {
        progress = 0
    }
}

extension View {
    /// Makes this scroll view shrink and expand the ``FloatingTabBar`` whose ``TabBarMotion`` is in the environment.
    public func tracksTabBarScroll() -> some View {
        modifier(TabBarScroll())
    }
}

private struct TabBarScroll: ViewModifier {
    @Environment(TabBarMotion.self) private var motion: TabBarMotion?
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var interacting = false

    func body(content: Content) -> some View {
        content
            .onScrollPhaseChange { old, phase, context in
                interacting = phase == .interacting
                guard old == .interacting, !reduceMotion else { return }
                let geometry = context.geometry
                let offset = geometry.contentOffset.y + geometry.contentInsets.top
                if offset <= 0 {
                    motion?.expand()
                } else {
                    motion?.settle(velocity: context.velocity?.dy ?? 0)
                }
            }
            .onScrollGeometryChange(for: CGFloat.self) { geometry in
                let insets = geometry.contentInsets
                let end = geometry.contentSize.height + insets.top + insets.bottom - geometry.containerSize.height
                return max(0, min(end, geometry.contentOffset.y + insets.top))
            } action: { old, new in
                guard !reduceMotion, interacting || new == 0 else { return }
                motion?.scroll(from: old, to: new)
            }
    }
}
