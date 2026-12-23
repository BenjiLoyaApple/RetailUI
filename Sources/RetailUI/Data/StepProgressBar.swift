import SwiftUI

/// A segmented bar for a process with a few steps, such as an order on its way.
///
/// Finished steps are filled, the current one is drawn in `tint`. Put ``StepLabels`` under it to name the steps.
public struct StepProgressBar: View {
    private let step: Int
    private let stepsCount: Int
    private let tint: Color
    private let isShown: Bool

    /// Creates a bar.
    ///
    /// - Parameters:
    ///   - step: The current step, from zero.
    ///   - stepsCount: The number of steps.
    ///   - tint: The current step's color.
    ///   - isShown: Change it from `false` to `true` to fill the steps one after another.
    public init(step: Int, stepsCount: Int = 4, tint: Color = .orange, isShown: Bool = true) {
        self.step = step
        self.stepsCount = stepsCount
        self.tint = tint
        self.isShown = isShown
    }

    public var body: some View {
        HStack(spacing: 4) {
            ForEach(0..<stepsCount, id: \.self) { index in
                Capsule()
                    .fill(Color.primary.opacity(0.12))
                    .overlay {
                        Capsule()
                            .fill(index == step ? tint : .primary)
                            .scaleEffect(x: isShown && index <= step ? 1 : 0, anchor: .leading)
                            .animation(.smooth(duration: 0.35).delay(0.3 + Double(index) * 0.18), value: isShown)
                    }
                    .clipShape(.capsule)
            }
        }
        .frame(height: 4)
    }
}

/// The names of the steps under a ``StepProgressBar``, with the current one in bold.
public struct StepLabels: View {
    private let titles: [String]
    private let current: Int

    /// Creates labels.
    ///
    /// - Parameters:
    ///   - titles: The steps' names in order, shown as they are.
    ///   - current: The current step, from zero.
    public init(titles: [String], current: Int) {
        self.titles = titles
        self.current = current
    }

    public var body: some View {
        HStack(alignment: .top, spacing: 4) {
            ForEach(Array(titles.enumerated()), id: \.offset) { index, title in
                Text(title)
                    .fontWeight(index == current ? .semibold : .regular)
                    .foregroundStyle(index == current ? .primary : .secondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .font(.caption2)
        .lineLimit(1)
        .minimumScaleFactor(0.75)
    }
}

#Preview {
    VStack(spacing: 20) {
        StepProgressBar(step: 0)
        VStack {
            StepProgressBar(step: 1)
            StepLabels(titles: ["Placed", "Confirmed", "In Delivery", "Completed"], current: 1)
        }
    }
    .padding()
}
