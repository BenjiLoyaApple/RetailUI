import SwiftUI

/// A text renderer that reveals text letter by letter out of a blur.
///
/// ```swift
/// Text("Your order is on its way")
///     .textRenderer(RevealTextRenderer(progress: isShown ? 1 : 0))
///
/// withAnimation(.smooth(duration: 1.1)) { isShown = true }
/// ```
public struct RevealTextRenderer: TextRenderer, Animatable {
    private var progress: Double

    /// Creates a renderer.
    ///
    /// - Parameter progress: `0` hides the text, `1` shows all of it.
    public init(progress: Double) {
        self.progress = progress
    }

    public var animatableData: Double {
        get { progress }
        set { progress = newValue }
    }

    public func draw(layout: Text.Layout, in context: inout GraphicsContext) {
        let slices = layout.flatMap(\.self).flatMap(\.self)
        let window = 0.35

        for (index, slice) in slices.enumerated() {
            let start = Double(index) / Double(slices.count) * (1 - window)
            let amount = min(max((progress - start) / window, 0), 1)
            guard amount < 1 else {
                context.draw(slice)
                continue
            }
            var copy = context
            copy.opacity = amount
            copy.addFilter(.blur(radius: 8 * (1 - amount)))
            copy.translateBy(x: 0, y: 10 * (1 - amount))
            copy.draw(slice)
        }
    }
}

#Preview {
    @Previewable @State var isShown = false

    VStack(spacing: 30) {
        Text("Your order is on its way to 5th Avenue")
            .font(.title.bold())
            .textRenderer(RevealTextRenderer(progress: isShown ? 1 : 0))

        Button("Toggle") {
            withAnimation(.smooth(duration: 1.1)) { isShown.toggle() }
        }
    }
    .padding()
}
