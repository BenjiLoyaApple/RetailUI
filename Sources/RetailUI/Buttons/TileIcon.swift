import SwiftUI

/// A small round symbol on material, for the corner of a tile or a photo.
public struct TileIcon: View {
    private let systemName: String
    private let side: CGFloat

    /// Creates an icon.
    ///
    /// - Parameters:
    ///   - systemName: The name of an SF Symbol.
    ///   - side: The circle's diameter. The symbol scales with it.
    public init(systemName: String, side: CGFloat = 38) {
        self.systemName = systemName
        self.side = side
    }

    public var body: some View {
        Image(systemName: systemName)
            .font(.system(size: side * 0.38, weight: .semibold))
            .foregroundStyle(.primary)
            .frame(width: side, height: side)
            .background(.thinMaterial, in: .circle)
    }
}

#Preview {
    HStack {
        TileIcon(systemName: "calendar")
        TileIcon(systemName: "xmark", side: 30)
    }
    .padding(40)
    .background(.orange.gradient)
}
