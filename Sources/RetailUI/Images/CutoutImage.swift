import SwiftUI

/// A product photo without its background, so it lies on the tile instead of in a white box.
///
/// It takes all the space it is given and fits the product inside. The photo comes out of a blur when it is ready.
/// See ``ProductCutout`` for the setup.
///
/// ```swift
/// CutoutImage(artwork: .url(product.photoURL), alignment: .bottom)
///     .frame(width: 120, height: 120)
/// ```
public struct CutoutImage: View {
    private let artwork: ProductArtwork?
    private let alignment: Alignment
    private let symbolSize: CGFloat
    private let glows: Bool

    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var photo: CGImage?

    /// Creates an image.
    ///
    /// - Parameters:
    ///   - artwork: The product's picture. `nil` shows a photo symbol.
    ///   - alignment: Where the product sits in the frame.
    ///   - symbolSize: The size of a symbol.
    ///   - glows: Puts a soft light in the product's own colors behind it.
    public init(artwork: ProductArtwork?, alignment: Alignment = .center, symbolSize: CGFloat = 44, glows: Bool = false) {
        self.artwork = artwork
        self.alignment = alignment
        self.symbolSize = symbolSize
        self.glows = glows
    }

    public var body: some View {
        Color.clear
            .overlay(alignment: alignment) {
                if let photo {
                    Image(decorative: photo, scale: 1)
                        .resizable()
                        .scaledToFit()
                        .background {
                            if glows {
                                Image(decorative: photo, scale: 1)
                                    .resizable()
                                    .scaledToFit()
                                    .scaleEffect(1.35)
                                    .blur(radius: 44)
                                    .opacity(0.45)
                            }
                        }
                        .transition(FogTransition(blendMode: request.blendMode, scales: !reduceMotion))
                } else if let symbolName = ProductArtwork.symbolName(of: artwork) {
                    Image(systemName: symbolName)
                        .font(.system(size: symbolSize, weight: .ultraLight))
                        .foregroundStyle(.gray)
                }
            }
            .task(id: request) {
                let loaded = await ProductCutout.photo(for: request)
                guard !Task.isCancelled else { return }
                withAnimation(.smooth(duration: 0.6)) {
                    photo = loaded
                }
            }
    }

    private var request: ProductCutout.Request {
        .init(artwork: artwork, isDark: colorScheme == .dark)
    }
}

#Preview {
    HStack {
        CutoutImage(artwork: .symbol("iphone.gen3"))
        CutoutImage(artwork: .symbol("tshirt"), alignment: .bottom)
        CutoutImage(artwork: nil)
    }
    .frame(height: 120)
    .padding()
}
