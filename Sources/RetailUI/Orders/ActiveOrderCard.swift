import SwiftUI

/// The order on its way: a large phrase with a map inside the text, the product photo and ``OrderSteps`` on glass.
///
/// The phrase gets a small map picture of the destination to put between the words.
///
/// ```swift
/// ActiveOrderCard(
///     amount: "$1,099",
///     step: 2,
///     artwork: .url(photoURL),
///     latitude: 40.7484,
///     longitude: -73.9857
/// ) { map in
///     Text("\(Text("iPhone 18 Pro").phraseAccent()) is on its way to \(map) \(Text("5th Avenue").phraseAccent())")
/// }
/// ```
public struct ActiveOrderCard: View {
    /// The card's height, for the scroll view around several cards.
    public static let height: CGFloat = 340

    private let amount: String
    private let symbols: [String]
    private let step: Int
    private let artwork: ProductArtwork?
    private let otherArtworks: [ProductArtwork?]
    private let otherItemsCount: Int
    private let latitude: Double
    private let longitude: Double
    private let phrase: (Text) -> Text

    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.redactionReasons) private var redactionReasons
    @State private var isRevealed = false
    @State private var mapChip = MapSnapshot.chipPlaceholder

    /// Creates a card.
    ///
    /// - Parameters:
    ///   - amount: The order's total.
    ///   - symbols: The symbols of ``OrderSteps``.
    ///   - step: The current step, from zero.
    ///   - artwork: The first product's picture.
    ///   - otherArtworks: The other products' pictures, shown in small circles.
    ///   - otherItemsCount: How many items there are besides the first one.
    ///   - latitude: The destination's latitude.
    ///   - longitude: The destination's longitude.
    ///   - phrase: Builds the phrase. The argument is the map picture; leave it out while there is nowhere to go yet.
    public init(
        amount: String,
        symbols: [String] = OrderSteps.delivery,
        step: Int,
        artwork: ProductArtwork?,
        otherArtworks: [ProductArtwork?] = [],
        otherItemsCount: Int = 0,
        latitude: Double,
        longitude: Double,
        phrase: @escaping (_ map: Text) -> Text
    ) {
        self.amount = amount
        self.symbols = symbols
        self.step = step
        self.artwork = artwork
        self.otherArtworks = otherArtworks
        self.otherItemsCount = otherItemsCount
        self.latitude = latitude
        self.longitude = longitude
        self.phrase = phrase
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            if redactionReasons.contains(.placeholder) {
                phrasePlaceholder
            } else {
                ViewThatFits(in: .vertical) {
                    phraseText(size: 30)
                    phraseText(size: 24)
                        .lineLimit(4)
                        .minimumScaleFactor(0.7)
                }
            }

            SymbolText(amount)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.primary)

            if otherItemsCount > 0 {
                OrderItemCircles(artworks: otherArtworks, itemsCount: otherItemsCount, isShown: isShown)
                    .padding(.top, -4)
            }

            Spacer(minLength: 0)

            OrderSteps(symbols: symbols, step: step, isShown: isShown)
                .padding(.horizontal, 14)
                .frame(height: 62)
                .glassEffect(.regular, in: .capsule)
                .padding(.horizontal, -6)
        }
        .padding(20)
        .padding(.bottom, -6)
        .frame(maxWidth: .infinity, alignment: .leading)
        .frame(height: Self.height)
        .photoTile(alignment: .bottomTrailing) {
            CutoutImage(artwork: artwork, alignment: .top, symbolSize: 130, glows: true)
                .frame(width: 215, height: 215)
                .rotationEffect(.degrees(-8))
                .offset(x: 14, y: 4)
                .visualEffect { [reduceMotion] content, proxy in
                    content.offset(x: reduceMotion ? 0 : Self.parallax(proxy))
                }
        }
        .onScrollVisibilityChange(threshold: 0.5) { isVisible in
            if isVisible { isRevealed = true }
        }
        .task(id: [latitude, longitude, colorScheme == .dark ? 1 : 0]) {
            guard let chip = await MapSnapshot.chip(
                latitude: latitude,
                longitude: longitude,
                isDark: colorScheme == .dark
            ) else { return }
            mapChip = chip
        }
    }

    private var isShown: Bool { isRevealed || reduceMotion }

    private func phraseText(size: CGFloat) -> some View {
        phrase(Text(mapChip).baselineOffset(-5))
            .font(.system(size: size, weight: .bold))
            .tracking(-size * 0.03)
            .foregroundStyle(Color(white: 0.58))
            .textRenderer(RevealTextRenderer(progress: isShown ? 1 : 0))
            .animation(.smooth(duration: 1.1), value: isRevealed)
    }

    private var phrasePlaceholder: some View {
        VStack(alignment: .leading, spacing: 15) {
            placeholderBar
            placeholderBar
                .padding(.trailing, 120)
        }
        .padding(.vertical, 7)
    }

    private var placeholderBar: some View {
        RoundedRectangle(cornerRadius: 6)
            .fill(Color(white: 0.58).opacity(0.3))
            .frame(height: 21)
    }

    nonisolated private static func parallax(_ proxy: GeometryProxy) -> CGFloat {
        guard let width = proxy.bounds(of: .scrollView(axis: .horizontal))?.width, width > 0 else { return 0 }
        let distance = proxy.frame(in: .scrollView(axis: .horizontal)).maxX - width
        return min(max(distance * 0.14, -36), 56)
    }
}

#Preview {
    ScrollView {
        ActiveOrderCard(
            amount: "$1,099",
            step: 2,
            artwork: .symbol("iphone.gen3"),
            otherArtworks: [.symbol("tshirt")],
            otherItemsCount: 1,
            latitude: 40.7484,
            longitude: -73.9857
        ) { map in
            Text("\(Text(verbatim: "iPhone 18 Pro").phraseAccent()) is on its way to \(map) \(Text(verbatim: "5th Avenue").phraseAccent())")
        }
        .padding(.horizontal, 15)
    }
}
