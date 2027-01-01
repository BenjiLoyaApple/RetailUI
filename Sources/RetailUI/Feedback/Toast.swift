import SwiftUI

/// Shows short messages at the top or bottom of the screen that hide by themselves.
///
/// Add ``SwiftUICore/View/toastHost()`` once to your root view, then present messages from anywhere:
///
/// ```swift
/// Toast.shared.present("Saved", systemImage: "checkmark.circle.fill", tint: .green)
/// ```
///
/// A message can carry an action: the whole toast becomes one button that runs it and hides the toast.
///
/// ```swift
/// Toast.shared.present("Added to cart", systemImage: "checkmark.circle.fill", tint: .green, edge: .top, action: ToastAction(title: "Go") {
///     openCart()
/// })
/// ```
///
/// On iOS the messages show in their own window, so they stay above sheets and full-screen covers.
@Observable
@MainActor
public final class Toast {
    /// The shared toast presenter.
    public static let shared = Toast()

    fileprivate var items: [ToastItem] = []

    private init() {}

    /// Shows a message. Messages shown together on the same edge stack, the newest in front.
    ///
    /// - Parameters:
    ///   - title: The message.
    ///   - systemImage: The name of an SF Symbol shown before the message.
    ///   - tint: The color of the symbol.
    ///   - isDismissible: Whether a swipe toward the edge hides the message early.
    ///   - duration: How long the message stays.
    ///   - edge: The edge of the screen the message shows at.
    ///   - action: An action the whole message runs when tapped; the message then hides.
    public func present(
        _ title: String,
        systemImage: String? = nil,
        tint: Color = .primary,
        isDismissible: Bool = false,
        duration: Duration = .seconds(1.5),
        edge: VerticalEdge = .bottom,
        action: ToastAction? = nil
    ) {
        let item = ToastItem(
            title: title,
            systemImage: systemImage,
            tint: tint,
            isDismissible: isDismissible,
            duration: duration,
            edge: edge,
            action: action
        )
        withAnimation(.snappy) {
            items.append(item)
        }
    }

    fileprivate func dismiss(_ item: ToastItem) {
        withAnimation(.snappy) {
            items.removeAll { $0.id == item.id }
        }
    }
}

/// An action a toast runs when people tap it.
public struct ToastAction {
    /// The label shown under the message.
    public let title: String
    /// The code that runs when people tap the toast.
    public let handler: @MainActor () -> Void

    /// Creates a toast action.
    ///
    /// - Parameters:
    ///   - title: The label shown under the message.
    ///   - handler: The code that runs when people tap the toast.
    public init(title: String, handler: @escaping @MainActor () -> Void) {
        self.title = title
        self.handler = handler
    }
}

extension View {
    /// Shows messages presented through ``Toast/shared``. Apply it once, to your root view.
    public func toastHost() -> some View {
        modifier(ToastHost())
    }
}

private struct ToastItem: Identifiable {
    let id = UUID()
    let title: String
    let systemImage: String?
    let tint: Color
    let isDismissible: Bool
    let duration: Duration
    let edge: VerticalEdge
    let action: ToastAction?
}

#if os(iOS)
private struct ToastHost: ViewModifier {
    @State private var overlayWindow: UIWindow?

    func body(content: Content) -> some View {
        content
            .onAppear {
                guard overlayWindow == nil, let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene else { return }
                let window = PassthroughWindow(windowScene: windowScene)
                window.backgroundColor = .clear
                let rootController = UIHostingController(rootView: ToastStack())
                rootController.view.frame = windowScene.keyWindow?.frame ?? .zero
                rootController.view.backgroundColor = .clear
                window.rootViewController = rootController
                window.isHidden = false
                overlayWindow = window
            }
    }
}

private final class PassthroughWindow: UIWindow {
    override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
        guard let rootLayer = rootViewController?.view.layer, let hitLayer = rootLayer.hitTest(point), hitLayer !== rootLayer else { return nil }
        return super.hitTest(point, with: event)
    }
}
#else
private struct ToastHost: ViewModifier {
    func body(content: Content) -> some View {
        content
            .overlay {
                ToastStack()
            }
    }
}
#endif

private struct ToastStack: View {
    private let model = Toast.shared

    var body: some View {
        ZStack {
            stack(at: .top)
            stack(at: .bottom)
        }
    }

    private func stack(at edge: VerticalEdge) -> some View {
        let items = model.items.filter { $0.edge == edge }
        let step: CGFloat = edge == .top ? 10 : -10
        return ZStack {
            ForEach(Array(items.enumerated()), id: \.element.id) { index, item in
                let depth = CGFloat(min(items.count - 1 - index, 2))
                ToastView(item: item)
                    .scaleEffect(1 - depth * 0.1)
                    .offset(y: depth * step)
                    .zIndex(Double(index))
            }
        }
        .padding(edge == .top ? .top : .bottom, edge == .top ? 57 : 24)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: edge == .top ? .top : .bottom)
    }
}

private struct ToastView: View {
    let item: ToastItem

    var body: some View {
        content
            .padding(.horizontal, item.action == nil ? 40 : 20)
            .transition(.offset(y: item.edge == .top ? -200 : 150))
    }

    @ViewBuilder
    private var content: some View {
        if let action = item.action {
            Button {
                action.handler()
                Toast.shared.dismiss(item)
            } label: {
                label(subtitle: action.title)
            }
            .buttonStyle(.pressable)
            .accessibilityLabel(Text(item.title))
            .accessibilityHint(Text(action.title))
        } else {
            label(subtitle: nil)
        }
    }

    private func label(subtitle: String?) -> some View {
        let shape = subtitle == nil ? AnyShape(Capsule()) : AnyShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
        return HStack(spacing: 12) {
            if let systemImage = item.systemImage {
                Image(systemName: systemImage)
                    .font(subtitle == nil ? .title3 : .title2)
                    .foregroundStyle(item.tint)
            }
            VStack(alignment: .leading, spacing: 2) {
                SymbolText(item.title)
                    .font(subtitle == nil ? .body : .subheadline.weight(.semibold))
                    .lineLimit(1)
                if let subtitle {
                    SymbolText(subtitle)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
            }
        }
        .frame(maxWidth: subtitle == nil ? nil : .infinity, alignment: .leading)
        .foregroundStyle(.primary)
        .padding(.horizontal, 16)
        .padding(.vertical, subtitle == nil ? 10 : 12)
        .contentShape(shape)
        .glassEffect(.regular, in: shape)
        .simultaneousGesture(
            DragGesture(minimumDistance: 10)
                .onEnded { value in
                    let distance = value.translation.height + value.velocity.height
                    let towardEdge = item.edge == .top ? -distance : distance
                    guard item.isDismissible, towardEdge > 100 else { return }
                    Toast.shared.dismiss(item)
                }
        )
        .task {
            guard (try? await Task.sleep(for: item.duration)) != nil else { return }
            Toast.shared.dismiss(item)
        }
    }
}

#Preview("Bottom") {
    Button("Show Toast") {
        Toast.shared.present("Saved", systemImage: "checkmark.circle.fill", tint: .green)
    }
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .toastHost()
}

#Preview("Top with action") {
    Button("Show Toast") {
        Toast.shared.present(
            "Added to cart",
            systemImage: "checkmark.circle.fill",
            tint: .green,
            isDismissible: true,
            duration: .seconds(3),
            edge: .top,
            action: ToastAction(title: "Go") {}
        )
    }
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .toastHost()
}
