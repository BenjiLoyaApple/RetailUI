import SwiftUI

/// A tab of a ``TitleTabStrip``.
public struct TitleTab<ID: Hashable>: Identifiable, Hashable {
    /// The value that selects the tab.
    public let id: ID
    /// The tab's title, shown as it is.
    public let title: String

    /// Creates a tab.
    public init(id: ID, title: String) {
        self.id = id
        self.title = title
    }
}

extension TitleTab: Sendable where ID: Sendable { }

/// A row of large titles that works as tabs: the selected title grows and a thin line slides under it.
///
/// ```swift
/// TitleTabStrip(
///     tabs: [TitleTab(id: nil, title: "All")] + categories.map { TitleTab(id: $0.id, title: $0.title) },
///     selectedID: categoryID
/// ) { categoryID = $0 }
/// ```
public struct TitleTabStrip<ID: Hashable>: View {
    private let tabs: [TitleTab<ID>]
    private let selectedID: ID
    private let margin: CGFloat
    private let onSelect: (ID) -> Void

    @Namespace private var namespace

    /// Creates a strip that scrolls horizontally and keeps the selected tab visible.
    ///
    /// - Parameters:
    ///   - tabs: The tabs in order.
    ///   - selectedID: The selected tab's `id`.
    ///   - margin: The space before the first and after the last tab.
    ///   - onSelect: Receives the tapped tab's `id`.
    public init(tabs: [TitleTab<ID>], selectedID: ID, margin: CGFloat = 15, onSelect: @escaping (ID) -> Void) {
        self.tabs = tabs
        self.selectedID = selectedID
        self.margin = margin
        self.onSelect = onSelect
    }

    public var body: some View {
        ScrollViewReader { proxy in
            ScrollView(.horizontal) {
                HStack(alignment: .firstTextBaseline, spacing: 18) {
                    ForEach(tabs) { tab in
                        Button {
                            onSelect(tab.id)
                        } label: {
                            TitleTabLabel(title: tab.title, isSelected: tab.id == selectedID)
                                .overlay(alignment: .bottom) {
                                    Color.clear
                                        .frame(height: 1.2)
                                        .matchedGeometryEffect(id: tab.id, in: namespace)
                                }
                        }
                        .buttonStyle(.plain)
                        .id(tab.id)
                    }
                }
                .overlay {
                    Capsule()
                        .matchedGeometryEffect(id: selectedID, in: namespace, isSource: false)
                        .allowsHitTesting(false)
                }
            }
            .contentMargins(.horizontal, margin, for: .scrollContent)
            .scrollIndicators(.hidden)
            .scrollBounceBehavior(.basedOnSize, axes: .horizontal)
            .animation(.smooth(duration: 0.35), value: selectedID)
            .onAppear {
                proxy.scrollTo(selectedID, anchor: .center)
            }
            .onChange(of: selectedID) { _, id in
                withAnimation(.smooth(duration: 0.35)) {
                    proxy.scrollTo(id, anchor: .center)
                }
            }
        }
        .sensoryFeedback(.selection, trigger: selectedID)
    }
}

private struct TitleTabLabel: View {
    let title: String
    let isSelected: Bool

    @ScaledMetric(relativeTo: .title) private var selectedSize: CGFloat = 26
    @ScaledMetric(relativeTo: .title) private var regularSize: CGFloat = 19

    var body: some View {
        ZStack(alignment: .leadingFirstTextBaseline) {
            Text(verbatim: " ")
                .font(.system(size: selectedSize, weight: .bold))
                .hidden()

            Text(title)
                .modifier(AnimatableFontSize(size: isSelected ? selectedSize : regularSize))
                .lineLimit(1)
                .foregroundStyle(isSelected ? AnyShapeStyle(.primary) : AnyShapeStyle(.tertiary))
        }
        .padding(.top, 6)
        .padding(.bottom, 8)
        .contentShape(.rect)
    }
}

private struct AnimatableFontSize: ViewModifier, @MainActor Animatable {
    var size: CGFloat

    var animatableData: CGFloat {
        get { size }
        set { size = newValue }
    }

    func body(content: Content) -> some View {
        content.font(.system(size: size, weight: .bold))
    }
}

#Preview {
    @Previewable @State var id = "all"

    TitleTabStrip(
        tabs: [
            TitleTab(id: "all", title: "All"),
            TitleTab(id: "flagship", title: "Flagship"),
            TitleTab(id: "everyday", title: "Everyday"),
            TitleTab(id: "refurbished", title: "Refurbished")
        ],
        selectedID: id
    ) { id = $0 }
}
