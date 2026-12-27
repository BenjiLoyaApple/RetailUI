import SwiftUI

/// A quiet map picture for the background of a tile, faded at the bottom under the text.
///
/// It is a snapshot, not a live map, so it is cheap in a list and doesn't take scroll gestures.
///
/// ```swift
/// Text("New York")
///     .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomLeading)
///     .background { MapTileBackground(latitude: 40.758, longitude: -73.985, meters: 9_000) }
///     .photoTile()
/// ```
public struct MapTileBackground<Marker: View>: View {
    private let latitude: Double
    private let longitude: Double
    private let meters: Double
    private let width: CGFloat
    private let fade: Color
    private let marker: Marker

    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var map: MapPicture?
    @State private var loads = 0
    @State private var tileWidth: CGFloat = 0

    private let height: CGFloat = 280
    private var isDark: Bool { colorScheme == .dark }
    private var pictureWidth: CGFloat { max(width, tileWidth.rounded(.up)) }

    /// Creates a background.
    ///
    /// - Parameters:
    ///   - latitude: The latitude of the point in the middle.
    ///   - longitude: The longitude of the point in the middle.
    ///   - meters: How much of the ground is shown.
    ///   - width: The picture's smallest width. A wider tile gets a picture of its own width.
    ///   - fade: The color at the bottom, normally the tile's own. `.clear` turns the fade off.
    ///   - marker: A pin over the point.
    public init(
        latitude: Double,
        longitude: Double,
        meters: Double = 420,
        width: CGFloat = 280,
        fade: Color = .photoTile,
        @ViewBuilder marker: () -> Marker = { EmptyView() }
    ) {
        self.latitude = latitude
        self.longitude = longitude
        self.meters = meters
        self.width = width
        self.fade = fade
        self.marker = marker()
    }

    public var body: some View {
        GeometryReader { proxy in
            ZStack {
                if let map {
                    Image(decorative: map.image, scale: map.scale)
                        .saturation(0.4)
                        .id(loads)
                        .transition(.asymmetric(
                            insertion: .opacity.combined(with: .scale(scale: reduceMotion ? 1 : 1.5)),
                            removal: .opacity
                        ))
                }
                marker
            }
            .frame(width: pictureWidth, height: height)
            .position(x: proxy.size.width / 2, y: proxy.size.height * 0.36)

            LinearGradient(
                stops: [
                    .init(color: fade.opacity(0), location: 0.38),
                    .init(color: fade.opacity(0.92), location: 0.76)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
        }
        .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { tileWidth = $0 }
        .task(id: [latitude, longitude, pictureWidth, isDark ? 1 : 0]) {
            let picture = await MapSnapshot.picture(
                latitude: latitude,
                longitude: longitude,
                size: CGSize(width: pictureWidth, height: height),
                meters: meters,
                isDark: isDark
            )
            guard !Task.isCancelled else { return }
            withAnimation(.smooth(duration: 0.8)) {
                map = picture
                loads += 1
            }
        }
    }
}

#Preview {
    MapTileBackground(latitude: 40.7484, longitude: -73.9857)
        .frame(width: 180, height: 160)
        .clipShape(.rect(cornerRadius: 26))
}
