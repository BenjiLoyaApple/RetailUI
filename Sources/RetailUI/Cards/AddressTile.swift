import SwiftUI

/// An address on a map tile with a pin over the exact point.
///
/// ```swift
/// AddressTile(title: "Home", detail: "5th Avenue, 350", latitude: 40.7484, longitude: -73.9857)
///     .frame(height: 150)
/// ```
public struct AddressTile: View {
    private let title: String
    private let detail: String
    private let latitude: Double
    private let longitude: Double
    private let pinSymbol: String?
    private let mapWidth: CGFloat
    private let cornerRadius: CGFloat

    /// Creates a tile. It takes all the space it is given.
    ///
    /// - Parameters:
    ///   - title: The address's name.
    ///   - detail: The street line.
    ///   - latitude: The point's latitude.
    ///   - longitude: The point's longitude.
    ///   - pinSymbol: The SF Symbol in the pin. `nil` draws a house.
    ///   - mapWidth: The map's width. A wider tile gets a picture of its own width.
    ///   - cornerRadius: The corner radius.
    public init(
        title: String,
        detail: String,
        latitude: Double,
        longitude: Double,
        pinSymbol: String? = nil,
        mapWidth: CGFloat = 280,
        cornerRadius: CGFloat = 26
    ) {
        self.title = title
        self.detail = detail
        self.latitude = latitude
        self.longitude = longitude
        self.pinSymbol = pinSymbol
        self.mapWidth = mapWidth
        self.cornerRadius = cornerRadius
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 1) {
            Text(title)
                .font(.headline)
                .foregroundStyle(.primary)
            Text(detail)
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
        .lineLimit(1)
        .padding(15)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomLeading)
        .background {
            MapTileBackground(latitude: latitude, longitude: longitude, width: mapWidth) { pin }
        }
        .photoTile(cornerRadius: cornerRadius)
    }

    private var pin: some View {
        pinGlyph
            .frame(width: 34, height: 34)
            .background(.black, in: .circle)
            .padding(3)
            .background(.white, in: .circle)
            .shadow(color: .black.opacity(0.2), radius: 6, y: 4)
    }

    @ViewBuilder
    private var pinGlyph: some View {
        if let pinSymbol {
            Image(systemName: pinSymbol)
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(.white)
        } else {
            HomeGlyph(isFilled: true, size: 14, color: .white)
        }
    }
}

/// An empty tile with a plus, the last one in a row of tiles.
public struct AddTile: View {
    private let title: String

    /// Creates a tile. It takes all the space it is given.
    ///
    /// - Parameter title: What a tap adds.
    public init(title: String) {
        self.title = title
    }

    public var body: some View {
        VStack(alignment: .leading) {
            Image(systemName: "plus")
                .font(.system(size: 17, weight: .semibold))
                .frame(width: 40, height: 40)
                .background(Color.raised, in: .circle)
            Spacer(minLength: 0)
            Text(title)
                .font(.headline)
                .multilineTextAlignment(.leading)
        }
        .foregroundStyle(.primary)
        .padding(15)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        .photoTile()
    }
}

#Preview {
    HStack {
        AddressTile(title: "Home", detail: "5th Avenue, 350", latitude: 40.7484, longitude: -73.9857)
        AddTile(title: "Add Address")
    }
    .frame(height: 190)
    .padding()
}
