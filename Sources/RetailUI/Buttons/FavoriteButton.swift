import DesignKit
import SwiftUI

/// A round heart on material, for the corner of a product photo. The heart bounces when it changes.
public struct FavoriteButton: View {
    private let isFavorite: Bool
    private let action: () -> Void

    /// Creates a button.
    ///
    /// - Parameters:
    ///   - isFavorite: Fills the heart.
    ///   - action: Runs on a tap.
    public init(isFavorite: Bool, action: @escaping () -> Void) {
        self.isFavorite = isFavorite
        self.action = action
    }

    public var body: some View {
        Button(action: action) {
            Image(systemName: isFavorite ? "heart.fill" : "heart")
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(isFavorite ? Color.red : Color.primary)
                .contentTransition(.symbolEffect(.replace))
                .symbolEffect(.bounce, value: isFavorite)
                .frame(width: 34, height: 34)
                .background(.ultraThinMaterial, in: .circle)
                .overlay {
                    Circle()
                        .strokeBorder(.white.opacity(0.3), lineWidth: 0.3)
                }
                .contentShape(.circle)
        }
        .buttonStyle(.pressable)
    }
}

#Preview {
    @Previewable @State var isFavorite = true

    FavoriteButton(isFavorite: isFavorite) { isFavorite.toggle() }
        .padding()
}
