import SwiftUI

/// A tab of a ``FloatingTabBar``.
public struct TabBarItem<ID: Hashable>: Identifiable {
    /// The icon of a tab.
    public enum Icon {
        /// An SF Symbol. The bar shows its filled variant for the selected tab.
        case symbol(String)
        /// The house of ``HomeGlyph``.
        case home
    }

    /// The tab's identifier.
    public let id: ID
    let title: String
    let icon: Icon
    let badge: Int

    /// Creates a tab.
    ///
    /// - Parameters:
    ///   - id: The tab's identifier.
    ///   - title: The tab's name. The bar shows icons only; VoiceOver reads the name.
    ///   - icon: The icon.
    ///   - badge: A number in the icon's corner. `0` hides it, more than 99 shows "99+".
    public init(id: ID, title: String, icon: Icon, badge: Int = 0) {
        self.id = id
        self.title = title
        self.icon = icon
        self.badge = badge
    }
}

/// A capsule of Liquid Glass with tab icons that floats over the content.
///
/// The user taps a tab or slides a finger along the bar. With a ``TabBarMotion`` the bar gets smaller while
/// a screen marked with ``SwiftUICore/View/tracksTabBarScroll()`` scrolls down.
///
/// ```swift
/// ZStack(alignment: .bottom) {
///     TabView(selection: $tab) { … }        // hide the system bar with .toolbarVisibility(.hidden, for: .tabBar)
///         .environment(motion)
///     FloatingTabBar(items: tabs, selection: $tab, motion: motion)
/// }
/// ```
public struct FloatingTabBar<ID: Hashable>: View {
    private let items: [TabBarItem<ID>]
    @Binding private var selection: ID
    private let motion: TabBarMotion

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.layoutDirection) private var direction
    @Namespace private var highlight
    @GestureState private var previewID: ID?

    /// Creates a bar. It is at most 380 points wide.
    ///
    /// - Parameters:
    ///   - items: The tabs, from leading to trailing.
    ///   - selection: The selected tab.
    ///   - motion: Shrinks the bar while scrolling.
    public init(items: [TabBarItem<ID>], selection: Binding<ID>, motion: TabBarMotion) {
        self.items = items
        _selection = selection
        self.motion = motion
    }

    public var body: some View {
        GeometryReader { proxy in
            let layout = TabBarLayout(width: proxy.size.width, count: items.count)
            let progress = reduceMotion ? 0 : motion.progress

            HStack(spacing: 0) {
                ForEach(items) { item in
                    button(item, layout: layout)
                }
            }
            .highPriorityGesture(scrub(layout))
            .animation(reduceMotion ? nil : .snappy(duration: 0.26), value: previewID ?? selection)
            .frame(width: layout.width, height: layout.height)
            .clipShape(.capsule)
            .glassEffect(.regular.interactive(), in: .capsule)
            .scaleEffect(1 - 0.15 * progress, anchor: .bottom)
            .animation(reduceMotion ? nil : .smooth(duration: 0.25), value: progress)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
        }
        .frame(maxWidth: 380)
        .frame(height: 54)
        .padding(.horizontal, 16)
    }

    private func button(_ item: TabBarItem<ID>, layout: TabBarLayout) -> some View {
        let isSelected = (previewID ?? selection) == item.id
        return Button {
            select(item.id)
        } label: {
            Label {
                Text(item.title)
            } icon: {
                icon(item.icon, isSelected: isSelected)
                    .frame(width: 28, height: 28)
                    .overlay(alignment: .topTrailing) {
                        if item.badge > 0 {
                            badge(item.badge)
                        }
                    }
            }
            .labelStyle(.iconOnly)
            .foregroundStyle(.primary)
            .frame(width: layout.slot, height: layout.height)
            .background {
                if isSelected {
                    Capsule()
                        .fill(Color.primary.opacity(0.11))
                        .padding(4)
                        .matchedGeometryEffect(id: "selection", in: highlight)
                }
            }
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
    }

    @ViewBuilder
    private func icon(_ icon: TabBarItem<ID>.Icon, isSelected: Bool) -> some View {
        switch icon {
        case .home:
            HomeGlyph(isFilled: isSelected)
        case .symbol(let name):
            Image(systemName: name)
                .symbolVariant(isSelected ? .fill : .none)
                .font(.system(size: 21, weight: .medium))
                .contentTransition(reduceMotion ? .identity : .symbolEffect(.replace.downUp))
        }
    }

    private func badge(_ count: Int) -> some View {
        Text(count > 99 ? "99+" : count.formatted())
            .font(.system(size: 11, weight: .bold, design: .rounded))
            .foregroundStyle(.white)
            .padding(.horizontal, 4)
            .frame(minWidth: 18, minHeight: 18)
            .background(.red, in: .capsule)
            .offset(x: 7, y: -5)
            .contentTransition(.numericText())
            .allowsHitTesting(false)
    }

    private func scrub(_ layout: TabBarLayout) -> some Gesture {
        DragGesture(minimumDistance: 8)
            .updating($previewID) { value, preview, _ in
                guard abs(value.translation.width) > abs(value.translation.height) else { return }
                preview = items[layout.index(at: value.location.x, direction: direction)].id
            }
            .onEnded { value in
                guard abs(value.translation.width) > abs(value.translation.height),
                      abs(value.translation.height) < layout.height else { return }
                select(items[layout.index(at: value.location.x, direction: direction)].id)
            }
    }

    private func select(_ id: ID) {
        motion.expand()
        selection = id
    }
}

struct TabBarLayout {
    let width: CGFloat
    let count: Int
    let height: CGFloat = 54
    var slot: CGFloat { width / CGFloat(max(count, 1)) }

    func index(at x: CGFloat, direction: LayoutDirection) -> Int {
        let position = direction == .rightToLeft ? width - x : x
        let index = Int(max(0, min(width, position)) / max(slot, 1))
        return max(0, min(index, count - 1))
    }
}

#Preview {
    @Previewable @State var tab = "home"
    @Previewable @State var motion = TabBarMotion()

    FloatingTabBar(
        items: [
            TabBarItem(id: "home", title: "Home", icon: .home),
            TabBarItem(id: "catalog", title: "Catalog", icon: .symbol("square.grid.2x2")),
            TabBarItem(id: "favorites", title: "Favorites", icon: .symbol("heart")),
            TabBarItem(id: "cart", title: "Cart", icon: .symbol("bag"), badge: 3),
            TabBarItem(id: "profile", title: "Profile", icon: .symbol("person"))
        ],
        selection: $tab,
        motion: motion
    )
    .padding()
}
