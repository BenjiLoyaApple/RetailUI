import SwiftUI

/// A bold title for a group of tiles, with room for a small view at the trailing edge.
///
/// ```swift
/// SectionHeader(title: "Variants") {
///     Button("Edit all") { editVariants() }
/// }
/// ```
public struct SectionHeader<Trailing: View>: View {
    private let title: String
    private let trailing: Trailing

    /// Creates a header.
    ///
    /// - Parameters:
    ///   - title: The group's name, shown as it is.
    ///   - trailing: A count, a button or a menu at the trailing edge.
    public init(title: String, @ViewBuilder trailing: () -> Trailing = { EmptyView() }) {
        self.title = title
        self.trailing = trailing()
    }

    public var body: some View {
        HStack(alignment: .firstTextBaseline) {
            Text(title)
                .font(.title3.bold())
            Spacer()
            trailing
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .padding(.horizontal, 5)
        .padding(.top, 10)
    }
}

#Preview {
    VStack {
        SectionHeader(title: "Variants") { Text("Edit all") }
        SectionHeader(title: "Photos")
    }
    .padding()
}
