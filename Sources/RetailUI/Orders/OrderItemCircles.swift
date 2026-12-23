import SwiftUI

/// The rest of an order as overlapping round photos, with "+3" when there are more.
public struct OrderItemCircles: View {
    private let artworks: [ProductArtwork?]
    private let itemsCount: Int
    private let isShown: Bool

    private let side: CGFloat = 41

    /// Creates circles.
    ///
    /// - Parameters:
    ///   - artworks: The products' pictures.
    ///   - itemsCount: How many items there are. It can be larger than the number of pictures.
    ///   - isShown: Change it from `false` to `true` to pop the circles in one after another.
    public init(artworks: [ProductArtwork?], itemsCount: Int, isShown: Bool = true) {
        self.artworks = artworks
        self.itemsCount = itemsCount
        self.isShown = isShown
    }

    public var body: some View {
        let shown = Self.shown(artworks, itemsCount: itemsCount)
        let hiddenCount = itemsCount - shown.count

        HStack(spacing: -6) {
            ForEach(Array(shown.enumerated()), id: \.offset) { index, artwork in
                circle(index) {
                    CutoutImage(artwork: artwork, symbolSize: 17)
                        .padding(7)
                }
            }
            if hiddenCount > 0 {
                circle(shown.count) {
                    Text(verbatim: "+\(hiddenCount)")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(.primary)
                }
            }
        }
    }

    private func circle(_ index: Int, @ViewBuilder content: () -> some View) -> some View {
        content()
            .frame(width: side, height: side)
            .background(Color.raised, in: .circle)
            .clipShape(.circle)
            .shadow(color: .black.opacity(0.1), radius: 4, y: 1)
            .scaleEffect(isShown ? 1 : 0.3)
            .opacity(isShown ? 1 : 0)
            .animation(.bouncy(duration: 0.45, extraBounce: 0.1).delay(0.5 + Double(index) * 0.12), value: isShown)
    }

    nonisolated static func shown(_ artworks: [ProductArtwork?], itemsCount: Int) -> [ProductArtwork?] {
        artworks.count == itemsCount && artworks.count <= 3 ? artworks : Array(artworks.prefix(2))
    }
}

#Preview {
    VStack(alignment: .leading, spacing: 20) {
        OrderItemCircles(artworks: [.symbol("tshirt")], itemsCount: 1)
        OrderItemCircles(artworks: [.symbol("tshirt"), .symbol("bolt"), nil], itemsCount: 6)
    }
    .padding(40)
    .background(Color.photoTile)
}
