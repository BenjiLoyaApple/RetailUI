import SwiftUI

/// A catalog category: a title and a cut out product photo, placed for the card's size.
///
/// The photo drifts a little while the page scrolls. Made for ``BentoGrid``.
///
/// ```swift
/// BentoGrid(items: categories) { category, size in
///     CategoryCard(title: category.title, artwork: .url(category.photoURL), size: size)
/// }
/// ```
public struct CategoryCard: View {
    private let title: String
    private let artwork: ProductArtwork?
    private let size: BentoCardSize

    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var photo: CGImage?

    private var shape: RoundedRectangle { RoundedRectangle(cornerRadius: 26) }

    /// Creates a card. It takes all the space it is given.
    ///
    /// - Parameters:
    ///   - title: The category's name.
    ///   - artwork: The picture.
    ///   - size: The card's proportions, which decide where the picture goes.
    public init(title: String, artwork: ProductArtwork?, size: BentoCardSize = .wide) {
        self.title = title
        self.artwork = artwork
        self.size = size
    }

    public var body: some View {
        picture
            .overlay(alignment: .topLeading) {
                Text(title)
                    .font(size == .compact ? .headline : .title2.bold())
                    .foregroundStyle(.primary)
                    .lineLimit(2)
                    .minimumScaleFactor(0.8)
                    .padding(16)
            }
            .clipShape(shape)
            .contentShape(shape)
    }

    private var picture: some View {
        Color.photoTile
            .overlay {
                GeometryReader { proxy in
                    if let photo {
                        let frame = photoFrame(aspect: CGFloat(photo.width) / CGFloat(photo.height), in: proxy.size)
                        Image(decorative: photo, scale: 1)
                            .resizable()
                            .frame(width: frame.width, height: frame.height)
                            .visualEffect { [reduceMotion] content, proxy in
                                content.offset(y: reduceMotion ? 0 : Self.parallax(proxy))
                            }
                            .position(x: frame.midX, y: frame.midY)
                            .transition(FogTransition(blendMode: request.blendMode, scales: !reduceMotion))
                    } else if let symbolName = ProductArtwork.symbolName(of: artwork) {
                        Image(systemName: symbolName)
                            .font(.system(size: 64, weight: .ultraLight))
                            .foregroundStyle(.gray)
                            .padding(20)
                            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomTrailing)
                    }
                }
            }
            .compositingGroup()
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

    private func photoFrame(aspect: CGFloat, in card: CGSize) -> CGRect {
        let area: CGRect = switch size {
        case .wide:
            CGRect(x: card.width * 0.44, y: card.height * 0.18, width: card.width * 0.5, height: card.height * 1.1)
        case .tall:
            CGRect(x: card.width * 0.06, y: card.height * 0.26, width: card.width * 0.88, height: card.height * 0.62)
        case .compact:
            CGRect(x: card.width * 0.14, y: card.height * 0.36, width: card.width * 0.8, height: card.height * 0.56)
        }
        let maxHeight = size == .wide && aspect > 0.95 ? card.height * 0.64 : area.height
        let width = min(area.width, maxHeight * aspect)
        let height = width / aspect

        switch size {
        case .wide:
            let bottom = card.height * 0.92
            let y = area.minY + height > bottom ? area.minY : max(area.minY, bottom - height)
            return CGRect(x: area.maxX - width, y: y, width: width, height: height)
        case .tall:
            return CGRect(x: area.midX - width / 2, y: area.midY - height / 2, width: width, height: height)
        case .compact:
            return CGRect(x: area.maxX - width, y: area.maxY - height, width: width, height: height)
        }
    }

    nonisolated private static func parallax(_ proxy: GeometryProxy) -> CGFloat {
        guard let height = proxy.bounds(of: .scrollView)?.height, height > 0 else { return 0 }
        let distance = proxy.frame(in: .scrollView).midY - height / 2
        return min(max(distance / height, -1), 1) * -18
    }
}

#Preview {
    VStack {
        CategoryCard(title: "iPhone", artwork: .symbol("iphone.gen3"))
            .frame(height: 220)

        CategoryCard(title: "Audio", artwork: .symbol("headphones"), size: .compact)
            .frame(width: 180, height: 150)
    }
    .padding()
}
