import SwiftUI

extension View {
    /// Clips the view to a rounded rectangle and puts it on Liquid Glass.
    ///
    /// Looks best over color, such as ``GlowBackground``.
    ///
    /// - Parameters:
    ///   - cornerRadius: The corner radius.
    ///   - isInteractive: Lets the glass react to touches.
    public func glassTile(cornerRadius: CGFloat = 26, isInteractive: Bool = false) -> some View {
        clipShape(.rect(cornerRadius: cornerRadius))
            .contentShape(.rect(cornerRadius: cornerRadius))
            .glassEffect(.regular.interactive(isInteractive), in: .rect(cornerRadius: cornerRadius))
    }
}

#Preview {
    Text("Tile")
        .frame(maxWidth: .infinity)
        .frame(height: 160)
        .glassTile()
        .padding()
        .frame(maxHeight: .infinity)
        .background { GlowBackground() }
}
