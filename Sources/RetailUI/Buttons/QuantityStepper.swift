import SwiftUI

/// A compact minus–number–plus capsule for a quantity.
///
/// Holding a button repeats the step, and the number can open an exact input.
///
/// ```swift
/// QuantityStepper(value: stock, isChanged: stock != savedStock) { stock = $0 }
/// ```
public struct QuantityStepper: View {
    private let value: Int
    private let isChanged: Bool
    private let tint: Color
    private let onEnter: () -> Void
    private let onChange: (Int) -> Void

    /// Creates a stepper. It never goes below zero.
    ///
    /// - Parameters:
    ///   - value: The current quantity.
    ///   - isChanged: Draws the number in `tint`, for example while a change is not saved.
    ///   - tint: The color of a changed number.
    ///   - onEnter: Runs on a tap on the number, to type an exact value.
    ///   - onChange: Receives the new quantity.
    public init(
        value: Int,
        isChanged: Bool = false,
        tint: Color = .orange,
        onEnter: @escaping () -> Void = {},
        onChange: @escaping (Int) -> Void
    ) {
        self.value = value
        self.isChanged = isChanged
        self.tint = tint
        self.onEnter = onEnter
        self.onChange = onChange
    }

    public var body: some View {
        HStack(spacing: 0) {
            step("minus", to: value - 1)
                .disabled(value <= 0)
            Button(action: onEnter) {
                Text(value, format: .number)
                    .font(.subheadline.weight(.bold))
                    .monospacedDigit()
                    .foregroundStyle(isChanged ? tint : .primary)
                    .contentTransition(.numericText(value: Double(value)))
                    .frame(minWidth: 30, minHeight: 38)
                    .contentShape(.rect)
            }
            .buttonStyle(.plain)
            step("plus", to: value + 1)
        }
        .background(Color.primary.opacity(0.07), in: .capsule)
        .animation(.snappy(duration: 0.2), value: value)
        .sensoryFeedback(.selection, trigger: value)
    }

    private func step(_ symbol: String, to newValue: Int) -> some View {
        Button {
            onChange(newValue)
        } label: {
            Image(systemName: symbol)
                .font(.system(size: 13, weight: .semibold))
                .frame(width: 40, height: 38)
                .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .buttonRepeatBehavior(.enabled)
    }
}

#Preview {
    @Previewable @State var value = 3

    QuantityStepper(value: value, isChanged: value != 3) { value = $0 }
        .padding()
}
