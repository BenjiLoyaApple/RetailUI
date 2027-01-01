import SwiftUI

/// A switch on a gray tile, with an optional explanation under its title.
///
/// ```swift
/// SwitchTile(title: "Visible in Catalog", detail: "Customers can see and buy it", isOn: $isVisible)
/// ```
public struct SwitchTile: View {
    private let title: String
    private let detail: String?
    private let tint: Color
    private let cornerRadius: CGFloat
    @Binding private var isOn: Bool

    /// Creates a switch tile.
    ///
    /// - Parameters:
    ///   - title: The setting's name, shown as it is.
    ///   - detail: A short explanation under the title.
    ///   - tint: The color of the switch while it is on.
    ///   - cornerRadius: The corner radius.
    ///   - isOn: The switch's state.
    public init(title: String, detail: String? = nil, tint: Color = .orange, cornerRadius: CGFloat = 18, isOn: Binding<Bool>) {
        self.title = title
        self.detail = detail
        self.tint = tint
        self.cornerRadius = cornerRadius
        self._isOn = isOn
    }

    public var body: some View {
        Toggle(isOn: $isOn) {
            VStack(alignment: .leading, spacing: 1) {
                Text(title)
                    .font(.headline)
                if let detail {
                    SymbolText(detail)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .toggleStyle(.switch)
        .tint(tint)
        .padding(.horizontal, 18)
        .padding(.vertical, 14)
        .photoTile(cornerRadius: cornerRadius)
        .sensoryFeedback(.selection, trigger: isOn)
    }
}

#Preview {
    @Previewable @State var isOn = true

    SwitchTile(title: "Visible in Catalog", detail: "Customers can see and buy it", isOn: $isOn)
        .padding()
}
