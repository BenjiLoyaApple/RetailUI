import SwiftUI

/// A toolbar button that turns its arrow until the action ends. Works with Command-R.
///
/// ```swift
/// ToolbarItem {
///     RefreshButton(title: "Refresh") { await model.reload() }
/// }
/// ```
public struct RefreshButton: View {
    private let title: String
    private let isLoading: Bool
    private let action: () async -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var isRefreshing = false
    @State private var refreshCount = 0

    /// Creates a button.
    ///
    /// - Parameters:
    ///   - title: The button's name and tooltip.
    ///   - isLoading: Turns the button off while something else loads the same data.
    ///   - action: Runs on a tap. The arrow turns until it returns.
    public init(title: String, isLoading: Bool = false, action: @escaping () async -> Void) {
        self.title = title
        self.isLoading = isLoading
        self.action = action
    }

    public var body: some View {
        Button {
            guard !isLoading, !isRefreshing else { return }
            isRefreshing = true
            if !reduceMotion { refreshCount += 1 }
            Task {
                await action()
                isRefreshing = false
            }
        } label: {
            Label {
                Text(title)
            } icon: {
                Image(systemName: "arrow.clockwise")
                    .symbolEffect(.rotate.clockwise, options: .repeat(.continuous), isActive: isRefreshing && !reduceMotion)
                    .phaseAnimator([1.0, 0.82, 1.1, 1.0], trigger: refreshCount) { icon, scale in
                        icon.scaleEffect(scale)
                    } animation: { scale in
                        scale < 1 ? .easeOut(duration: 0.09) : .smooth(duration: 0.17)
                    }
            }
        }
        .keyboardShortcut("r")
        .disabled(isLoading || isRefreshing)
        .help(title)
    }
}

/// A toolbar button that shows and hides the inspector.
public struct InspectorToggleButton: View {
    private let title: String
    private let help: String
    @Binding private var isPresented: Bool

    /// Creates a button.
    ///
    /// - Parameters:
    ///   - title: The button's name.
    ///   - help: The button's tooltip.
    ///   - isPresented: Whether the inspector is shown.
    public init(title: String, help: String, isPresented: Binding<Bool>) {
        self.title = title
        self.help = help
        self._isPresented = isPresented
    }

    public var body: some View {
        Button {
            isPresented.toggle()
        } label: {
            Label(title, systemImage: "sidebar.trailing")
        }
        .help(help)
    }
}

#Preview {
    HStack {
        RefreshButton(title: "Refresh") { try? await Task.sleep(for: .seconds(1)) }
        InspectorToggleButton(title: "Inspector", help: "Show or hide the inspector", isPresented: .constant(true))
    }
    .padding()
}
