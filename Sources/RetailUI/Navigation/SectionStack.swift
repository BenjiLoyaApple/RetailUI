import DesignKit
import SwiftUI

/// A titled section of a feed. With an action the title gets a chevron and opens the full list.
///
/// ```swift
/// SectionStack(title: "New Arrivals", action: { openNewArrivals() }) {
///     ScrollView(.horizontal) { ... }
/// }
/// ```
public struct SectionStack<Content: View>: View {
    private let title: LocalizedStringResource
    private let isActionEnabled: Bool
    private let spacing: CGFloat
    private let margin: CGFloat
    private let action: (() -> Void)?
    private let content: Content

    /// Creates a section.
    ///
    /// - Parameters:
    ///   - title: The section's title, localized in your app.
    ///   - isActionEnabled: Pass `false` to keep the chevron and ignore taps, for example while data loads.
    ///   - spacing: The space between the title and the content.
    ///   - margin: The space around the title at the leading and trailing edges. The content gets none.
    ///   - action: Runs on a tap on the title.
    ///   - content: The section's content.
    public init(
        title: LocalizedStringResource,
        isActionEnabled: Bool = true,
        spacing: CGFloat = 12,
        margin: CGFloat = 15,
        action: (() -> Void)? = nil,
        @ViewBuilder content: () -> Content
    ) {
        self.title = title
        self.isActionEnabled = isActionEnabled
        self.spacing = spacing
        self.margin = margin
        self.action = action
        self.content = content()
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: spacing) {
            header
                .padding(.horizontal, margin)

            content
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    @ViewBuilder
    private var header: some View {
        if let action {
            Button(action: action) {
                HStack(spacing: 4) {
                    titleText

                    Image(systemName: "chevron.right")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(.secondary)
                }
            }
            .buttonStyle(.pressable)
            .disabled(!isActionEnabled)
        } else {
            titleText
        }
    }

    private var titleText: some View {
        Text(title)
            .font(.system(size: 17, weight: .semibold))
            .foregroundStyle(.primary.opacity(0.95))
            .lineLimit(1)
            .minimumScaleFactor(0.8)
            .allowsTightening(true)
    }
}

#Preview {
    VStack(spacing: 34) {
        SectionStack(title: "New Arrivals", action: { }) {
            Color.photoTile
                .frame(height: 120)
        }
        SectionStack(title: "Categories") {
            Color.photoTile
                .frame(height: 90)
        }
    }
    .padding(.vertical)
}
