import SwiftUI

/// The state of a screen that failed to load, with an optional button to try again.
///
/// ```swift
/// RetryView(title: "Failed to load orders", message: error, actionTitle: "Try Again") {
///     Task { await reload() }
/// }
/// ```
public struct RetryView: View {
    private let title: String
    private let message: String
    private let actionTitle: String?
    private let action: () -> Void

    /// Creates a view.
    ///
    /// - Parameters:
    ///   - title: What failed.
    ///   - message: Why it failed.
    ///   - actionTitle: The button's title. There is no button when it is `nil`.
    ///   - action: Runs on a tap on the button.
    public init(title: String, message: String, actionTitle: String? = nil, action: @escaping () -> Void = {}) {
        self.title = title
        self.message = message
        self.actionTitle = actionTitle
        self.action = action
    }

    public var body: some View {
        ContentUnavailableView {
            Label(title, systemImage: "exclamationmark.triangle")
        } description: {
            SymbolText(message)
        } actions: {
            if let actionTitle {
                Button(actionTitle, action: action)
            }
        }
    }
}

#Preview {
    RetryView(title: "Failed to load orders", message: "The network connection was lost.", actionTitle: "Try Again") { }
}
