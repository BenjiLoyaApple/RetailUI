import SwiftUI

extension View {
    /// Puts the view on a quiet gray tile with optional artwork behind it, such as a product photo.
    ///
    /// ```swift
    /// Text("Headphones")
    ///     .frame(maxWidth: .infinity, minHeight: 160)
    ///     .photoTile(alignment: .trailing) {
    ///         Image(.headphones)
    ///             .resizable()
    ///             .scaledToFit()
    ///     }
    /// ```
    ///
    /// - Parameters:
    ///   - alignment: Where the artwork sits.
    ///   - cornerRadius: The corner radius.
    ///   - artwork: The view between the tile and the content.
    public func photoTile<Artwork: View>(
        alignment: Alignment = .center,
        cornerRadius: CGFloat = 26,
        @ViewBuilder artwork: () -> Artwork = { EmptyView() }
    ) -> some View {
        background {
            Color.photoTile
                .overlay(alignment: alignment, content: artwork)
                .compositingGroup()
        }
        .clipShape(.rect(cornerRadius: cornerRadius))
        .contentShape(.rect(cornerRadius: cornerRadius))
    }
}

#Preview {
    Text("Tile")
        .frame(maxWidth: .infinity)
        .frame(height: 160)
        .photoTile(alignment: .trailing) {
            Image(systemName: "headphones")
                .font(.system(size: 70, weight: .ultraLight))
                .padding(20)
        }
        .padding()
}
