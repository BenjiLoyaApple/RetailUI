import MapKit
import SwiftUI

struct MapPicture {
    let image: CGImage
    let scale: CGFloat
}

@MainActor
enum MapSnapshot {
    static let chipSize = CGSize(width: 52, height: 32)
    static let chipPlaceholder = chip(from: nil)

    static func picture(
        latitude: Double,
        longitude: Double,
        size: CGSize,
        meters: Double,
        isDark: Bool
    ) async -> MapPicture? {
        let configuration = MKStandardMapConfiguration(emphasisStyle: .muted)
        configuration.pointOfInterestFilter = .excludingAll

        let options = MKMapSnapshotter.Options()
        options.region = MKCoordinateRegion(
            center: CLLocationCoordinate2D(latitude: latitude, longitude: longitude),
            latitudinalMeters: meters,
            longitudinalMeters: meters
        )
        options.size = size
        options.preferredConfiguration = configuration

        #if canImport(UIKit)
        options.traitCollection = UITraitCollection(userInterfaceStyle: isDark ? .dark : .light)
        guard let image = try? await MKMapSnapshotter(options: options).start().image, let picture = image.cgImage else { return nil }
        return MapPicture(image: picture, scale: image.scale)
        #else
        options.appearance = NSAppearance(named: isDark ? .darkAqua : .aqua)
        guard let image = try? await MKMapSnapshotter(options: options).start().image,
              let picture = image.cgImage(forProposedRect: nil, context: nil, hints: nil) else { return nil }
        return MapPicture(image: picture, scale: CGFloat(picture.width) / max(image.size.width, 1))
        #endif
    }

    static func chip(latitude: Double, longitude: Double, isDark: Bool) async -> Image? {
        await picture(latitude: latitude, longitude: longitude, size: chipSize, meters: 260, isDark: isDark).map(chip)
    }

    private static func chip(from map: MapPicture?) -> Image {
        let renderer = ImageRenderer(content: MapChip(map: map))
        renderer.scale = 3
        return renderer.cgImage.map { Image(decorative: $0, scale: 3) } ?? Image(systemName: "mappin")
    }
}

private struct MapChip: View {
    let map: MapPicture?

    var body: some View {
        ZStack {
            Color.gray.opacity(0.3)
            if let map {
                Image(decorative: map.image, scale: map.scale)
                Circle()
                    .fill(.orange)
                    .frame(width: 9, height: 9)
                    .padding(2.5)
                    .background(.white, in: .circle)
            }
        }
        .frame(width: MapSnapshot.chipSize.width, height: MapSnapshot.chipSize.height)
        .clipShape(.capsule)
    }
}
