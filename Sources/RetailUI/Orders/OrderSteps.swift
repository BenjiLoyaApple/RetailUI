import SwiftUI

/// An order's way as a row of icons joined by lines. Finished steps are filled, the current one is larger and moves now and then.
///
/// ```swift
/// OrderSteps(step: 2)                                                     // placed, packed, on the way, home
/// OrderSteps(symbols: ["checkmark", "shippingbox.fill", "bag.fill"], step: 1)
/// ```
public struct OrderSteps: View {
    /// The symbols of a delivery. `house` is drawn as ``HomeGlyph``.
    public static let delivery = ["checkmark", "shippingbox.fill", "box.truck.fill", "house"]

    private let symbols: [String]
    private let step: Int
    private let tint: Color
    private let isShown: Bool

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// Creates a row.
    ///
    /// - Parameters:
    ///   - symbols: The names of SF Symbols, one for a step.
    ///   - step: The current step, from zero.
    ///   - tint: The current step's color.
    ///   - isShown: Change it from `false` to `true` to go through the steps one after another.
    public init(symbols: [String] = OrderSteps.delivery, step: Int, tint: Color = .orange, isShown: Bool = true) {
        self.symbols = symbols
        self.step = step
        self.tint = tint
        self.isShown = isShown
    }

    public var body: some View {
        HStack(spacing: 6) {
            ForEach(Array(symbols.enumerated()), id: \.offset) { index, symbol in
                if index > 0 {
                    Capsule()
                        .fill(Color.primary.opacity(0.14))
                        .overlay {
                            Capsule()
                                .fill(Color.primary)
                                .scaleEffect(x: isShown && index <= step ? 1 : 0, anchor: .leading)
                                .animation(.smooth(duration: 0.35).delay(delay(index) - 0.2), value: isShown)
                        }
                        .frame(height: 2)
                }
                circle(symbol, isDone: isShown && index < step, isCurrent: isShown && index == step)
                    .animation(.bouncy(duration: 0.45, extraBounce: 0.15).delay(delay(index)), value: isShown)
            }
        }
    }

    private func circle(_ symbol: String, isDone: Bool, isCurrent: Bool) -> some View {
        icon(symbol, color: isCurrent ? .white : isDone ? .inverse : Color(white: 0.65), isCurrent: isCurrent)
            .frame(width: isCurrent ? 38 : 30, height: isCurrent ? 38 : 30)
            .background(isCurrent ? tint : isDone ? Color.primary : Color.raised, in: .circle)
            .background {
                if isCurrent {
                    Circle()
                        .fill(tint.opacity(0.18))
                        .padding(-6)
                }
            }
    }

    @ViewBuilder
    private func icon(_ symbol: String, color: Color, isCurrent: Bool) -> some View {
        if symbol == "house" {
            HomeGlyph(isFilled: true, size: isCurrent ? 15 : 12, color: color)
                .keyframeAnimator(initialValue: 0.0, repeating: isCurrent && !reduceMotion) { glyph, angle in
                    glyph.rotationEffect(.degrees(angle))
                } keyframes: { @Sendable _ in
                    LinearKeyframe(0, duration: 3)
                    CubicKeyframe(-10, duration: 0.14)
                    CubicKeyframe(10, duration: 0.18)
                    CubicKeyframe(-6, duration: 0.16)
                    CubicKeyframe(0, duration: 0.16)
                }
        } else {
            Image(systemName: symbol)
                .font(.system(size: isCurrent ? 15 : 12, weight: .semibold))
                .foregroundStyle(color)
                .symbolEffect(.wiggle, options: .repeat(.periodic(delay: 3)), isActive: isCurrent)
        }
    }

    private func delay(_ index: Int) -> Double {
        0.45 + Double(index) * 0.32
    }
}

#Preview {
    VStack(spacing: 30) {
        OrderSteps(step: 0)
        OrderSteps(step: 1)
        OrderSteps(step: 2)
        OrderSteps(symbols: ["checkmark", "shippingbox.fill", "house", "bag.fill"], step: 2)
    }
    .padding()
}
