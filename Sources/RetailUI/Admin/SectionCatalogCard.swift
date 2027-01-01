import SwiftUI

/// A section of the catalog in a wide grid: a picture, the name, the number of products and its subsections as chips.
///
/// The picture and the name open the section, the chips under them have their own actions.
///
/// ```swift
/// SectionCatalogCard(title: "Phones", detail: "12 products", onOpen: open) {
///     SectionPhoto(section: section)
/// } chips: {
///     Button("Flagship") { }
///         .buttonStyle(.capsule)
///         .controlSize(.small)
/// }
/// ```
public struct SectionCatalogCard<Photo: View, Chips: View>: View {
    private let title: String
    private let detail: String
    private let badge: String?
    private let onOpen: () -> Void
    private let photo: Photo
    private let chips: Chips

    /// Creates a card. Texts are shown as they are.
    ///
    /// - Parameters:
    ///   - title: The section's name.
    ///   - detail: The number of products.
    ///   - badge: A gray mark after the name, such as "Hidden".
    ///   - onOpen: Runs on a tap on the picture or the name.
    ///   - photo: The picture. It is cut to a wide strip.
    ///   - chips: The chips in a scrolling line.
    public init(
        title: String,
        detail: String,
        badge: String? = nil,
        onOpen: @escaping () -> Void,
        @ViewBuilder photo: () -> Photo,
        @ViewBuilder chips: () -> Chips
    ) {
        self.title = title
        self.detail = detail
        self.badge = badge
        self.onOpen = onOpen
        self.photo = photo()
        self.chips = chips()
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Button(action: onOpen) {
                VStack(alignment: .leading, spacing: 0) {
                    Color.secondary
                        .opacity(0.06)
                        .aspectRatio(16 / 7, contentMode: .fit)
                        .overlay { photo }
                        .clipped()
                    summary
                        .padding(.horizontal, 12)
                        .padding(.top, 12)
                        .padding(.bottom, 8)
                }
                .contentShape(.rect)
            }
            .buttonStyle(.pressable)

            ScrollView(.horizontal) {
                HStack(spacing: 6) {
                    chips
                }
                .padding(.horizontal, 12)
                .padding(.bottom, 12)
            }
            .scrollIndicators(.hidden)
        }
        .card()
    }

    private var summary: some View {
        HStack(alignment: .firstTextBaseline) {
            Text(title)
                .font(.headline)
                .lineLimit(1)
            if let badge {
                Badge(badge)
                    .tint(.secondary)
                    .controlSize(.small)
            }
            Spacer(minLength: 4)
            SymbolText(detail)
                .font(.callout)
                .foregroundStyle(.secondary)
                .monospacedDigit()
        }
    }
}

#Preview {
    SectionCatalogCard(title: "Phones", detail: "12 products", badge: "Hidden", onOpen: {}) {
        Image(systemName: "iphone")
            .font(.system(size: 40))
    } chips: {
        ForEach(["Flagship", "Everyday"], id: \.self) { title in
            Button(title) {}
                .buttonStyle(.capsule)
                .controlSize(.small)
        }
    }
    .frame(width: 320)
    .padding()
}
