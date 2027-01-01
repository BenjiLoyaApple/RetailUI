import SwiftUI

/// The label of a small button inside a card, with a spinner while its action runs.
///
/// ```swift
/// Button { confirm(order) } label: {
///     ActionPill(title: "Confirm", isLoading: savingID == order.id)
/// }
/// .buttonStyle(.plain)
/// ```
public struct ActionPill: View {
    private let title: String
    private let isLoading: Bool

    /// Creates a label.
    ///
    /// - Parameters:
    ///   - title: The action's name.
    ///   - isLoading: Shows a spinner instead of the title. The width stays.
    public init(title: String, isLoading: Bool = false) {
        self.title = title
        self.isLoading = isLoading
    }

    public var body: some View {
        SymbolText(title)
            .font(.footnote.weight(.semibold))
            .foregroundStyle(Color.canvas)
            .lineLimit(1)
            .opacity(isLoading ? 0 : 1)
            .padding(.horizontal, 14)
            .frame(height: 32)
            .overlay {
                if isLoading {
                    ProgressView()
                        .controlSize(.small)
                        .tint(Color.canvas)
                }
            }
            .background(Color.primary, in: .capsule)
            .contentShape(.capsule)
    }
}

#Preview {
    HStack(spacing: 20) {
        ActionPill(title: "Confirm")
        ActionPill(title: "Confirm", isLoading: true)
    }
}
