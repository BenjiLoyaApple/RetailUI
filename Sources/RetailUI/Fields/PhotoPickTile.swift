import SwiftUI

/// The label of a photo picker: an invitation, the current picture, or the one just chosen.
///
/// ```swift
/// PhotosPicker(selection: $item, matching: .images) {
///     PhotoPickTile(title: "Choose Image", photo: picked, artwork: category.artwork)
/// }
/// .buttonStyle(.plain)
/// ```
public struct PhotoPickTile: View {
    private let title: String
    private let systemName: String
    private let photo: Image?
    private let artwork: ProductArtwork?

    /// Creates a tile.
    ///
    /// - Parameters:
    ///   - title: The invitation, shown while there is no picture.
    ///   - systemName: The SF Symbol next to the invitation.
    ///   - photo: The picture just chosen. It wins over `artwork`.
    ///   - artwork: The saved picture.
    public init(title: String, systemName: String = "camera.fill", photo: Image? = nil, artwork: ProductArtwork? = nil) {
        self.title = title
        self.systemName = systemName
        self.photo = photo
        self.artwork = artwork
    }

    public var body: some View {
        ZStack {
            if let photo {
                photo
                    .resizable()
                    .scaledToFit()
                    .padding(16)
            } else if let artwork {
                CutoutImage(artwork: artwork)
                    .padding(16)
            } else {
                Label(title, systemImage: systemName)
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: 150)
        .photoTile(cornerRadius: 18)
    }
}

#Preview {
    VStack {
        PhotoPickTile(title: "Choose Image")
        PhotoPickTile(title: "Choose Image", artwork: .symbol("headphones"))
    }
    .padding()
}
