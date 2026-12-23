import DesignKit
import SwiftUI

/// A tile for a person in a list: avatar, name, badge, details and a value.
///
/// ```swift
/// PersonCard(name: "Alex Morgan", detail: "New York · 5 orders", value: "$1,240", badge: "VIP") {
///     AsyncImage(url: user.photoURL)
///         .frame(width: 46, height: 46)
///         .clipShape(.circle)
/// }
/// ```
public struct PersonCard<Avatar: View>: View {
    private let name: String
    private let detail: String
    private let value: String?
    private let badge: String?
    private let badgeTint: Color
    private let cornerRadius: CGFloat
    private let avatar: Avatar

    /// Creates a card. Texts are shown as they are.
    ///
    /// - Parameters:
    ///   - name: The person's name.
    ///   - detail: The line under the name.
    ///   - value: The formatted value at the trailing edge, such as the money spent.
    ///   - badge: A small capsule after the name.
    ///   - badgeTint: The badge's color.
    ///   - cornerRadius: The corner radius.
    ///   - avatar: The person's picture.
    public init(
        name: String,
        detail: String,
        value: String? = nil,
        badge: String? = nil,
        badgeTint: Color = .orange,
        cornerRadius: CGFloat = 18,
        @ViewBuilder avatar: () -> Avatar
    ) {
        self.name = name
        self.detail = detail
        self.value = value
        self.badge = badge
        self.badgeTint = badgeTint
        self.cornerRadius = cornerRadius
        self.avatar = avatar()
    }

    public var body: some View {
        HStack(spacing: 12) {
            avatar
            VStack(alignment: .leading, spacing: 1) {
                HStack(spacing: 6) {
                    Text(name)
                        .font(.headline)
                    if let badge {
                        Badge(badge)
                            .controlSize(.small)
                            .font(.caption2.bold())
                            .tint(badgeTint)
                            .layoutPriority(1)
                    }
                }
                Text(detail)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
            Spacer(minLength: 4)
            if let value {
                Text(value)
                    .font(.subheadline.weight(.semibold))
                    .monospacedDigit()
                    .layoutPriority(1)
            }
        }
        .lineLimit(1)
        .padding(12)
        .photoTile(cornerRadius: cornerRadius)
    }
}

#Preview {
    VStack(spacing: 10) {
        PersonCard(name: "Alex Morgan", detail: "New York · 5 orders", value: "$1,240", badge: "VIP") {
            Circle()
                .fill(.orange.gradient)
                .frame(width: 46, height: 46)
        }
        PersonCard(name: "Mia Chen", detail: "Miami · 1 order", value: "$0", badge: "Blocked", badgeTint: .red) {
            Circle()
                .fill(.indigo.gradient)
                .frame(width: 46, height: 46)
        }
    }
    .padding()
}
