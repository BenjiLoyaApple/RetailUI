import SwiftUI

/// Two pages that replace each other in a wide window: a catalog and the opened card.
///
/// While one page fades into the other, the `hero` view moves between them. Give it and its places on both
/// pages the same `matchedGeometryEffect` namespace.
///
/// ```swift
/// CardDetailPages(navigation: navigation) { product, showsDetail in
///     MovingPhoto(target: showsDetail ? .detail : .card(product.id), namespace: photos)
/// } catalog: {
///     ProductsPage(onOpen: { navigation.open($0) })
/// } detail: { product in
///     ProductPage(product: product, onClose: { navigation.close() })
/// }
/// ```
public struct CardDetailPages<Route, Catalog: View, Detail: View, Hero: View>: View {
    private let navigation: CardDetailNavigation<Route>
    private let hero: (Route, Bool) -> Hero?
    private let catalog: Catalog
    private let detail: (Route) -> Detail

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// Creates the pages.
    ///
    /// - Parameters:
    ///   - navigation: Opens and closes the detail page.
    ///   - hero: The view that moves between the pages. Its second value is `true` when the detail page is shown.
    ///   - catalog: The first page.
    ///   - detail: The page of an opened card.
    public init(
        navigation: CardDetailNavigation<Route>,
        hero: @escaping (Route, Bool) -> Hero?,
        @ViewBuilder catalog: () -> Catalog,
        @ViewBuilder detail: @escaping (Route) -> Detail
    ) {
        self.navigation = navigation
        self.hero = hero
        self.catalog = catalog()
        self.detail = detail
    }

    public var body: some View {
        ZStack {
            catalog
                .modifier(CardPageFade(progress: navigation.showsDetail ? 1 : 0, isDetail: false))
                .allowsHitTesting(navigation.detail == nil)
                .disabled(navigation.detail != nil && navigation.transition == nil)
                .accessibilityHidden(navigation.detail != nil)

            if let route = navigation.detail {
                detail(route)
                    .modifier(CardPageFade(progress: navigation.showsDetail ? 1 : 0, isDetail: true))
                    .allowsHitTesting(navigation.transition == nil)
                    .accessibilityHidden(navigation.transition != nil)
            }
        }
        .overlay {
            if let route = navigation.detail, let transition = navigation.transition {
                let movingHero = transition.animatesHero && !reduceMotion ? hero(route, navigation.showsDetail) : nil

                Color.clear
                    .overlay {
                        movingHero
                    }
                    .clipped()
                    .allowsHitTesting(false)
                    .task {
                        navigation.animate(transition, movesHero: movingHero != nil)
                    }
            }
        }
    }
}

/// Opens and closes the detail page of ``CardDetailPages``.
@Observable
@MainActor
public final class CardDetailNavigation<Route> {
    /// A running change between the pages.
    public struct Transition: Equatable, Sendable {
        let opensDetail: Bool
        let animatesHero: Bool
    }

    /// The opened card, or `nil` on the catalog.
    public private(set) var detail: Route?
    /// Whether the toolbar should show the detail page's buttons.
    public private(set) var showsDetailToolbar = false
    private(set) var showsDetail = false
    /// Whether the pages should hide their own copies of the moving view.
    public private(set) var hidesHero = false
    /// The running change, or `nil`.
    public private(set) var transition: Transition?

    /// Creates a navigation that shows the catalog.
    public init() {}

    /// Opens a card.
    public func open(_ route: Route) {
        guard detail == nil else { return }
        detail = route
        transition = Transition(opensDetail: true, animatesHero: true)
    }

    /// Returns to the catalog.
    ///
    /// - Parameter animateHero: Moves the hero back to its card. Pass `false` when the card is gone.
    public func close(animateHero: Bool = true) {
        guard detail != nil, transition == nil else { return }
        transition = Transition(opensDetail: false, animatesHero: animateHero)
    }

    func animate(_ transition: Transition, movesHero: Bool) {
        guard self.transition == transition, showsDetail != transition.opensDetail else { return }
        hidesHero = movesHero
        withAnimation(.easeInOut(duration: movesHero ? 0.44 : 0.24), completionCriteria: .removed) {
            showsDetail = transition.opensDetail
        } completion: {
            self.showsDetailToolbar = transition.opensDetail
            if !transition.opensDetail {
                self.detail = nil
            }
            self.transition = nil
            self.hidesHero = false
        }
    }
}

private struct CardPageFade: ViewModifier, Animatable {
    var progress: Double
    let isDetail: Bool

    nonisolated var animatableData: Double {
        get { progress }
        set { progress = newValue }
    }

    func body(content: Content) -> some View {
        let offset = isDetail ? 0.36 : 0.0
        let duration = isDetail ? 0.64 : 0.52
        let fraction = min(1, max(0, (progress - offset) / duration))
        let opacity = fraction * fraction * (3 - 2 * fraction)
        content.opacity(isDetail ? opacity : 1 - opacity)
    }
}
