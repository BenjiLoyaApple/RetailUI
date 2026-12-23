import SwiftUI

/// A round symbol for contact actions such as call, message and email.
///
/// The icon only draws itself; put it inside a `Button` or a `Link`.
public struct ContactIcon: View {
    private let systemName: String
    private let isProminent: Bool
    private let tint: Color
    private let side: CGFloat

    /// Creates an icon.
    ///
    /// - Parameters:
    ///   - systemName: The name of an SF Symbol.
    ///   - isProminent: Draws a white symbol on `tint` instead of a quiet gray circle.
    ///   - tint: The fill of a prominent icon.
    ///   - side: The circle's diameter. The symbol scales with it.
    public init(systemName: String, isProminent: Bool = false, tint: Color = .green, side: CGFloat = 42) {
        self.systemName = systemName
        self.isProminent = isProminent
        self.tint = tint
        self.side = side
    }

    public var body: some View {
        Image(systemName: systemName)
            .font(.system(size: side * 0.4, weight: .semibold))
            .foregroundStyle(isProminent ? .white : .primary)
            .frame(width: side, height: side)
            .background(isProminent ? tint : .primary.opacity(0.08), in: .circle)
            .contentShape(.circle)
    }
}

#Preview {
    HStack {
        ContactIcon(systemName: "envelope.fill")
        ContactIcon(systemName: "message.fill")
        ContactIcon(systemName: "phone.fill", isProminent: true)
    }
    .padding()
}
