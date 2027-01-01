import SwiftUI

/// The surface of a ``FieldTile``.
public enum FieldTileStyle: Sendable {
    /// Liquid Glass.
    case glass
    /// A quiet gray fill.
    case plain
}

/// A form field drawn as a tile: a title, your input, a clear button and an error.
///
/// The tile gets an outline while it is focused and shakes when a failed attempt leaves an error in it.
///
/// ```swift
/// FieldTile(title: "Full name", error: nameError, isFocused: focus == .name, onClear: { name = "" }) {
///     TextField("John Doe", text: $name)
///         .focused($focus, equals: .name)
/// }
/// ```
public struct FieldTile<Content: View>: View {
    private let title: String
    private let error: String?
    private let isFocused: Bool
    private let failedAttempts: Int
    private let style: FieldTileStyle
    private let cornerRadius: CGFloat
    private let onClear: (() -> Void)?
    private let content: Content

    /// Creates a field tile.
    ///
    /// - Parameters:
    ///   - title: The field's name, shown as it is.
    ///   - error: The error under the input, or `nil`.
    ///   - isFocused: Shows the outline and the clear button.
    ///   - failedAttempts: Increase it on every failed save to shake the tile while it has an error.
    ///   - style: The tile's surface.
    ///   - cornerRadius: The corner radius.
    ///   - onClear: Runs on a tap on the clear button. The button is hidden when `nil`.
    ///   - content: The input, such as a `TextField`.
    public init(
        title: String,
        error: String? = nil,
        isFocused: Bool = false,
        failedAttempts: Int = 0,
        style: FieldTileStyle = .glass,
        cornerRadius: CGFloat = 26,
        onClear: (() -> Void)? = nil,
        @ViewBuilder content: () -> Content
    ) {
        self.title = title
        self.error = error
        self.isFocused = isFocused
        self.failedAttempts = failedAttempts
        self.style = style
        self.cornerRadius = cornerRadius
        self.onClear = onClear
        self.content = content()
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(title)
                .font(.subheadline)
                .foregroundStyle(.secondary)

            HStack(spacing: 10) {
                content
                    .foregroundStyle(.primary)

                if isFocused, let onClear {
                    Button(action: onClear) {
                        TileIcon(systemName: "xmark", side: 30)
                    }
                    .buttonStyle(.plain)
                    .padding(.vertical, -4)
                    .transition(AnyTransition(.blurReplace).combined(with: .scale(scale: 0.4)))
                }
            }

            if let error {
                SymbolText(error)
                    .font(.footnote)
                    .foregroundStyle(.red)
                    .transition(.blurReplace)
            }
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 15)
        .frame(maxWidth: .infinity, alignment: .leading)
        .modifier(FieldTileSurface(style: style, cornerRadius: cornerRadius))
        .overlay {
            RoundedRectangle(cornerRadius: cornerRadius)
                .strokeBorder(Color.ink, lineWidth: 1.5)
                .opacity(isFocused ? 1 : 0)
        }
        .modifier(ShakeEffect(trigger: failedAttempts, isEnabled: error != nil))
        .animation(.bouncy(duration: 0.35), value: isFocused)
        .animation(.smooth(duration: 0.25), value: error)
    }
}

private struct FieldTileSurface: ViewModifier {
    let style: FieldTileStyle
    let cornerRadius: CGFloat

    func body(content: Content) -> some View {
        switch style {
        case .glass: content.glassTile(cornerRadius: cornerRadius)
        case .plain: content.photoTile(cornerRadius: cornerRadius)
        }
    }
}

private struct ShakeEffect: ViewModifier {
    let trigger: Int
    let isEnabled: Bool

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        content
            .keyframeAnimator(initialValue: CGFloat.zero, trigger: trigger) { [isShaking = isEnabled && !reduceMotion] view, offset in
                view.offset(x: isShaking ? offset : 0)
            } keyframes: { @Sendable _ in
                KeyframeTrack {
                    CubicKeyframe(-9, duration: 0.07)
                    CubicKeyframe(8, duration: 0.09)
                    CubicKeyframe(-5, duration: 0.09)
                    CubicKeyframe(3, duration: 0.09)
                    CubicKeyframe(0, duration: 0.12)
                }
            }
    }
}

#Preview {
    @Previewable @State var name = "Alex Morgan"
    @Previewable @State var phone = ""

    VStack(spacing: 10) {
        FieldTile(title: "Full name", isFocused: true, onClear: { name = "" }) {
            TextField("John Doe", text: $name)
                .font(.system(size: 28, weight: .bold))
        }
        FieldTile(title: "Phone", error: "Enter your phone number", style: .plain) {
            TextField("+1 212 555 0123", text: $phone)
                .font(.title3.weight(.semibold))
        }
    }
    .textFieldStyle(.plain)
    .padding()
}
