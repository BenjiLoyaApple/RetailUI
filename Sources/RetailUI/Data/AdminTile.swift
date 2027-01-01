import SwiftUI

/// A section of an admin panel: a title, a line about what is going on there, and a product in the corner.
///
/// ```swift
/// AdminTile(title: "Orders", detail: "3 new", isUrgent: true, artwork: .url(photoURL))
///     .frame(height: 116)
/// ```
public struct AdminTile: View {
    private let title: String
    private let detail: String
    private let isUrgent: Bool
    private let tint: Color
    private let artwork: ProductArtwork?

    /// Creates a tile. It takes all the space it is given.
    ///
    /// - Parameters:
    ///   - title: The section's name.
    ///   - detail: What is going on there.
    ///   - isUrgent: Highlights `detail` when someone has to act.
    ///   - tint: The highlight's color.
    ///   - artwork: The picture in the corner.
    public init(title: String, detail: String, isUrgent: Bool = false, tint: Color = .orange, artwork: ProductArtwork? = nil) {
        self.title = title
        self.detail = detail
        self.isUrgent = isUrgent
        self.tint = tint
        self.artwork = artwork
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 1) {
            Text(title)
                .font(.headline)
            SymbolText(detail)
                .font(.footnote.weight(isUrgent ? .semibold : .regular))
                .foregroundStyle(isUrgent ? tint : .secondary)
                .contentTransition(.numericText())
        }
        .lineLimit(1)
        .minimumScaleFactor(0.8)
        .padding(15)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .photoTile(alignment: .bottomTrailing, cornerRadius: 18) {
            if let artwork {
                CutoutImage(artwork: artwork, alignment: .bottomTrailing)
                    .frame(width: 72, height: 60)
                    .padding(12)
            }
        }
    }
}

/// A lower ``AdminTile`` without a picture, for the sections that are opened less often.
public struct AdminCompactTile: View {
    private let title: String
    private let detail: String

    /// Creates a tile.
    ///
    /// - Parameters:
    ///   - title: The section's name.
    ///   - detail: What is going on there.
    public init(title: String, detail: String) {
        self.title = title
        self.detail = detail
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(title)
                .font(.subheadline.weight(.semibold))
            SymbolText(detail)
                .font(.caption)
                .foregroundStyle(.secondary)
                .contentTransition(.numericText())
        }
        .lineLimit(1)
        .minimumScaleFactor(0.75)
        .padding(.horizontal, 12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .frame(height: 58)
        .photoTile(cornerRadius: 18)
    }
}

#Preview {
    VStack(spacing: 10) {
        HStack(spacing: 10) {
            AdminTile(title: "Orders", detail: "3 new", isUrgent: true, artwork: .symbol("headphones"))
            AdminTile(title: "Products", detail: "Catalog and prices", artwork: .symbol("laptopcomputer"))
        }
        .frame(height: 116)
        HStack(spacing: 10) {
            AdminCompactTile(title: "Customers", detail: "12 new")
            AdminCompactTile(title: "Reviews", detail: "4.8 · 120")
        }
    }
    .padding()
}
