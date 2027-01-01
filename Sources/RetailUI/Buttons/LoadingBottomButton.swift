import SwiftUI

/// A glass button that shrinks into a circle with a spinner while work runs, then shows a check mark.
///
/// ```swift
/// LoadingBottomButton(title: "Place Order", phase: phase) {
///     Task {
///         phase = .loading
///         await placeOrder()
///         phase = .success
///     }
/// }
/// ```
public struct LoadingBottomButton: View {
    /// What the button shows.
    public enum Phase: Sendable {
        /// The title, ready for a tap.
        case idle
        /// A circle with a spinner; taps are ignored.
        case loading
        /// A circle with a check mark; taps are ignored.
        case success
    }

    private let title: String
    private let isDisabled: Bool
    private let phase: Phase
    private let tint: Color
    private let foreground: Color?
    private let action: () -> Void

    /// Creates a loading button.
    ///
    /// - Parameters:
    ///   - title: The text on the button, shown as it is.
    ///   - isDisabled: Turns the idle button gray and ignores taps.
    ///   - phase: What the button shows. Changes animate on their own.
    ///   - tint: The glass tint; black in light mode and white in dark mode by default.
    ///   - foreground: The color of the title, spinner and check mark; the opposite of the default tint when `nil`.
    ///   - action: Runs on tap.
    public init(
        title: String,
        isDisabled: Bool = false,
        phase: Phase = .idle,
        tint: Color = .primary,
        foreground: Color? = nil,
        action: @escaping () -> Void
    ) {
        self.title = title
        self.isDisabled = isDisabled
        self.phase = phase
        self.tint = tint
        self.foreground = foreground
        self.action = action
    }

    private var isIdle: Bool { phase == .idle }
    private var isInactive: Bool { isDisabled && isIdle }
    private var shape: ShrinkingCapsule { ShrinkingCapsule(progress: isIdle ? 0 : 1) }
    private var contentColor: Color { foreground ?? .canvas }

    public var body: some View {
        Button(action: action) {
            SymbolText(title)
                .fontWeight(.medium)
                .contentTransition(.numericText())
                .fixedSize()
                .foregroundStyle(isInactive ? .secondary : contentColor)
                .opacity(isIdle ? 1 : 0)
                .blur(radius: isIdle ? 0 : 6)
                .animation(.easeOut(duration: 0.15), value: phase)
                .padding(.horizontal, 44)
                .frame(height: 48)
                .overlay { indicator }
                .contentShape(.capsule)
                .glassEffect(.regular.tint(isInactive ? .inactiveFill : tint).interactive(isIdle), in: shape)
        }
        .buttonStyle(.plain)
        .allowsHitTesting(!isDisabled && isIdle)
        .animation(.smooth(duration: 0.25), value: isInactive)
        .animation(.smooth(duration: 0.25), value: title)
        .animation(.spring(duration: 0.5, bounce: 0.2), value: phase)
    }

    @ViewBuilder
    private var indicator: some View {
        switch phase {
        case .idle:
            EmptyView()
        case .loading:
            ProgressView()
                .tint(contentColor)
                .transition(.blurReplace)
        case .success:
            Image(systemName: "checkmark")
                .fontWeight(.bold)
                .foregroundStyle(contentColor)
                .transition(.blurReplace)
        }
    }
}

private struct ShrinkingCapsule: Shape {
    var progress: CGFloat

    var animatableData: CGFloat {
        get { progress }
        set { progress = newValue }
    }

    func path(in rect: CGRect) -> Path {
        let inset = (rect.width - rect.height) / 2 * progress
        return Capsule().path(in: rect.insetBy(dx: inset, dy: 0))
    }
}

#Preview {
    @Previewable @State var phase = LoadingBottomButton.Phase.idle

    VStack(spacing: 40) {
        LoadingBottomButton(title: "Save Changes", phase: phase) {
            Task {
                phase = .loading
                try? await Task.sleep(for: .seconds(2))
                phase = .success
                try? await Task.sleep(for: .seconds(1))
                phase = .idle
            }
        }
        LoadingBottomButton(title: "Save Changes", isDisabled: true) { }
        LoadingBottomButton(title: "Place Order · $120", tint: .orange, foreground: .white) { }
        LoadingBottomButton(title: "Place Order · $120", phase: .loading, tint: .orange, foreground: .white) { }
    }
    .padding()
}
