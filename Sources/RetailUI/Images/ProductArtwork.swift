import Foundation

/// A product's picture: a photo from the web or an SF Symbol while there is no photo.
public enum ProductArtwork: Hashable, Sendable {
    /// A photo at a file or web URL.
    case url(URL)
    /// The name of an SF Symbol.
    case symbol(String)

    static func symbolName(of artwork: ProductArtwork?) -> String? {
        switch artwork {
        case .url: nil
        case .symbol(let name): name
        case nil: "photo"
        }
    }
}
