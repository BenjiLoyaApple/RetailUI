import SwiftUI

/// A wide glass button for the bottom of a screen.
///
/// The title animates when it changes, so a price inside it rolls to the new value.
///
/// ```swift
/// .safeAreaInset(edge: .bottom) {
///     BottomButton(title: "Checkout · $120", tint: .orange, foreground: .white) {
///         openCheckout()
///     }
/// }
/// ```
public struct BottomButton: View {
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass

    private let title: String
    private let isDisabled: Bool
    private let tint: Color
    private let foreground: Color?
    private let action: () -> Void

    /// Creates a bottom button.
    ///
    /// - Parameters:
    ///   - title: The text on the button, shown as it is.
    ///   - isDisabled: Turns the button gray and ignores taps.
    ///   - tint: The fill; black in light mode and white in dark mode by default.
    ///   - foreground: The title's color; the opposite of the default fill when `nil`.
    ///   - action: Runs on tap.
    public init(
        title: String,
        isDisabled: Bool = false,
        tint: Color = .primary,
        foreground: Color? = nil,
        action: @escaping () -> Void
    ) {
        self.title = title
        self.isDisabled = isDisabled
        self.tint = tint
        self.foreground = foreground
        self.action = action
    }

    public var body: some View {
        Button(action: action) {
            SymbolText(title)
                .fontWeight(.medium)
                .foregroundStyle(isDisabled ? .secondary : foreground ?? .canvas)
                .contentTransition(.numericText())
                .padding(.vertical, 6)
        }
        .tint(isDisabled ? Color.inactiveFill.gradient : tint.gradient)
        .buttonStyle(.glassProminent)
        .buttonSizing(.flexible)
        .id(isDisabled)
        .transition(.opacity)
        .allowsHitTesting(!isDisabled)
        .animation(.smooth(duration: 0.25), value: isDisabled)
        .animation(.smooth(duration: 0.25), value: title)
        .padding(.horizontal, 40)
        .id(horizontalSizeClass)
    }
}

#Preview {
    VStack(spacing: 30) {
        BottomButton(title: "Continue") { }
        BottomButton(title: "Continue", isDisabled: true) { }
        BottomButton(title: "Checkout · $120", tint: .orange, foreground: .white) { }
    }
}
