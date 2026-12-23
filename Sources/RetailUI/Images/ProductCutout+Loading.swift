import CoreGraphics
import Foundation
import ImageIO
import SwiftUI

extension ProductCutout {
    /// How the background is found.
    public enum Method: Sendable {
        /// Removes the light color connected to the photo's edges. Fast and exact on studio photos.
        case color
        /// Asks the Vision framework for the subject. Works on more photos but is slower, and doesn't run in the Simulator.
        case vision
    }

    /// A picture to load and cut out.
    public struct Request: Hashable, Sendable {
        let artwork: ProductArtwork?
        let isTransparent: Bool

        /// Creates a request.
        ///
        /// - Parameters:
        ///   - artwork: The product's picture.
        ///   - isDark: Whether the cutout goes on a dark surface, where the background has to be transparent.
        @MainActor
        public init(artwork: ProductArtwork?, isDark: Bool) {
            self.artwork = artwork
            isTransparent = isDark || ProductCutout.method == .vision
        }

        /// The blend mode to draw the picture with.
        public var blendMode: BlendMode { isTransparent ? .normal : .multiply }
    }

    /// How the background is found. `.color` by default.
    @MainActor
    public static var method = Method.color

    /// Loads a photo by its URL. Replace it to use your own image cache; the default one downloads with `URLSession`.
    @MainActor
    public static var loader: @MainActor (URL) async -> CGImage? = { url in
        guard let (data, _) = try? await URLSession.shared.data(from: url) else { return nil }
        return decoded(data)
    }

    /// The blend mode for a cutout on a light or a dark surface.
    @MainActor
    public static func blendMode(isDark: Bool) -> BlendMode {
        Request(artwork: nil, isDark: isDark).blendMode
    }

    /// Loads and cuts out photos before they appear, so they show at once.
    @MainActor
    public static func prefetch(_ requests: [Request]) {
        for request in requests {
            Task(priority: .utility) { _ = await photo(for: request) }
        }
    }

    /// Returns a cut out photo from memory, or loads it. Equal requests share one download.
    ///
    /// - Returns: The picture, or `nil` for a symbol and for a photo that can't be loaded.
    @MainActor
    public static func photo(for request: Request) async -> CGImage? {
        guard case .url(let url) = request.artwork else { return nil }
        let key = "\(url.absoluteString)#\(request.isTransparent)" as NSString
        if let cached = cache.object(forKey: key) { return cached }
        if let running = inFlight[request] { return await running.value }

        let task = Task { await loadPhoto(from: url, isTransparent: request.isTransparent) }
        inFlight[request] = task
        let photo = await task.value
        inFlight[request] = nil
        if let photo {
            cache.setObject(photo, forKey: key, cost: photo.width * photo.height * 4)
        }
        return photo
    }

    @MainActor
    private static let cache: NSCache<NSString, CGImage> = {
        let cache = NSCache<NSString, CGImage>()
        cache.totalCostLimit = 96 * 1024 * 1024
        return cache
    }()

    @MainActor
    private static var inFlight: [Request: Task<CGImage?, Never>] = [:]

    @MainActor
    private static func loadPhoto(from url: URL, isTransparent: Bool) async -> CGImage? {
        guard let source = await loader(url) else { return nil }
        let cutout = isTransparent ? await transparentCutout(from: source) : await make(from: source)
        return cutout ?? source
    }

    @MainActor
    private static func transparentCutout(from source: CGImage) async -> CGImage? {
        if method == .vision, let subject = try? await subject(of: source) { return subject }
        return await makeTransparent(from: source)
    }

    private static func decoded(_ data: Data) -> CGImage? {
        let options: [CFString: Any] = [
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceCreateThumbnailWithTransform: true,
            kCGImageSourceThumbnailMaxPixelSize: 900
        ]
        guard let source = CGImageSourceCreateWithData(data as CFData, nil) else { return nil }
        return CGImageSourceCreateThumbnailAtIndex(source, 0, options as CFDictionary)
    }
}
