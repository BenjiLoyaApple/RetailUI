#if os(macOS)
import SwiftUI

/// An order in a calendar column: number, time, customer, products, status and total on a tinted surface.
///
/// ```swift
/// Button { open(order) } label: {
///     OrderCalendarCard(number: "RA-7K2M9Q", time: "4:12 PM", customer: "Alex Morgan", systemImage: "truck.box", status: "New", tint: .purple, products: [.init(title: "Orbit X1 Pro")], amount: "$1,099")
/// }
/// .buttonStyle(.pressable)
/// ```
public struct OrderCalendarCard<Surface: View>: View {
    private let number: String
    private let time: String
    private let customer: String
    private let systemImage: String
    private let systemImageHelp: String
    private let status: String
    private let tint: Color
    private let products: [OrderCalendarProduct]
    private let amount: String
    private let surface: Surface

    private let productLimit = 2

    /// Creates a card. Texts are shown as they are.
    ///
    /// - Parameters:
    ///   - number: The order's number.
    ///   - time: The time of the order.
    ///   - customer: The customer's name.
    ///   - systemImage: The name of an SF Symbol before the number, such as a truck.
    ///   - systemImageHelp: The symbol's tooltip.
    ///   - status: The status's name.
    ///   - tint: The status's color.
    ///   - products: The products. The first two are shown, the rest are counted.
    ///   - amount: The formatted total.
    ///   - surface: The background. Pass your own ``TintedOrderSurface`` to move it between screens.
    public init(
        number: String,
        time: String,
        customer: String,
        systemImage: String,
        systemImageHelp: String = "",
        status: String,
        tint: Color,
        products: [OrderCalendarProduct],
        amount: String,
        @ViewBuilder surface: () -> Surface
    ) {
        self.number = number
        self.time = time
        self.customer = customer
        self.systemImage = systemImage
        self.systemImageHelp = systemImageHelp
        self.status = status
        self.tint = tint
        self.products = products
        self.amount = amount
        self.surface = surface()
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            identity
            if !products.isEmpty {
                productList
            }
            Spacer(minLength: 6)
            payment
        }
        .frame(minHeight: 124, alignment: .top)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .background {
            surface
        }
        .contentShape(.rect(cornerRadius: 18))
    }

    private var identity: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 6) {
                Image(systemName: systemImage)
                    .foregroundStyle(tint)
                    .help(systemImageHelp)
                Text(number)
                    .fontWeight(.semibold)
                Spacer(minLength: 0)
                Text(time)
                    .monospacedDigit()
            }
            .font(.caption.monospacedDigit())
            Text(customer)
                .font(.headline)
        }
        .lineLimit(1)
    }

    private var productList: some View {
        let extraProducts = products.dropFirst(productLimit)

        return VStack(alignment: .leading, spacing: 4) {
            ForEach(Array(products.prefix(productLimit).enumerated()), id: \.offset) { _, product in
                HStack(alignment: .firstTextBaseline, spacing: 5) {
                    Text(product.title)
                        .lineLimit(1)
                        .help(product.title)
                    Spacer(minLength: 0)
                    if product.quantity > 1 {
                        Text(verbatim: "×\(product.quantity.formatted())")
                            .monospacedDigit()
                            .fixedSize()
                    }
                }
            }
            if !extraProducts.isEmpty {
                Text(extraProducts.count, format: .number.sign(strategy: .always()))
                    .monospacedDigit()
                    .help(extraProducts.map(\.title).joined(separator: "\n"))
            }
        }
        .font(.callout)
        .foregroundStyle(.secondary)
    }

    private var payment: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 8) {
                statusBadge
                Spacer(minLength: 0)
                total
            }
            VStack(alignment: .leading, spacing: 5) {
                statusBadge
                total
            }
        }
    }

    private var statusBadge: some View {
        Text(status)
            .font(.caption.weight(.medium))
            .lineLimit(1)
            .padding(.horizontal, 8)
            .padding(.vertical, 3)
            .background(Color(nsColor: .windowBackgroundColor).opacity(0.82), in: .capsule)
    }

    private var total: some View {
        SymbolText(amount)
            .font(.headline)
            .monospacedDigit()
            .lineLimit(1)
            .minimumScaleFactor(0.75)
    }
}

extension OrderCalendarCard where Surface == TintedOrderSurface {
    /// Creates a card on a ``TintedOrderSurface``.
    public init(
        number: String,
        time: String,
        customer: String,
        systemImage: String,
        systemImageHelp: String = "",
        status: String,
        tint: Color,
        products: [OrderCalendarProduct],
        amount: String
    ) {
        self.init(
            number: number,
            time: time,
            customer: customer,
            systemImage: systemImage,
            systemImageHelp: systemImageHelp,
            status: status,
            tint: tint,
            products: products,
            amount: amount
        ) {
            TintedOrderSurface(tint: tint)
        }
    }
}

/// A product of an ``OrderCalendarCard``.
public struct OrderCalendarProduct: Hashable, Sendable {
    let title: String
    let quantity: Int

    /// Creates a product.
    ///
    /// - Parameters:
    ///   - title: The product's name.
    ///   - quantity: The number of pieces, shown from two.
    public init(title: String, quantity: Int = 1) {
        self.title = title
        self.quantity = quantity
    }
}

/// A rounded surface with a diagonal wash of a status's color.
public struct TintedOrderSurface: View {
    private let tint: Color
    private let fillsBackground: Bool

    @Environment(\.colorScheme) private var colorScheme

    /// Creates a surface.
    ///
    /// - Parameters:
    ///   - tint: The wash's color.
    ///   - fillsBackground: Puts the window's background under the wash.
    public init(tint: Color, fillsBackground: Bool = true) {
        self.tint = tint
        self.fillsBackground = fillsBackground
    }

    public var body: some View {
        let shape = RoundedRectangle(cornerRadius: 18)

        shape
            .fill(
                LinearGradient(
                    colors: [tint.opacity(0.03), tint.opacity(colorScheme == .dark ? 0.25 : 0.28)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .background {
                if fillsBackground {
                    shape.fill(.background)
                }
            }
            .overlay {
                shape.strokeBorder(tint.opacity(0.15))
            }
            .allowsHitTesting(false)
    }
}

#Preview {
    HStack(alignment: .top, spacing: 8) {
        OrderCalendarCard(
            number: "RA-7K2M9Q",
            time: "4:12 PM",
            customer: "Alex Morgan",
            systemImage: "truck.box",
            status: "New",
            tint: .purple,
            products: [.init(title: "Orbit X1 Pro"), .init(title: "Classic Tee", quantity: 2)],
            amount: "$1,149"
        )
        OrderCalendarCard(
            number: "RA-E9HQ4D",
            time: "2:12 PM",
            customer: "Emma Reyes",
            systemImage: "bag",
            status: "Ready for pickup",
            tint: .orange,
            products: [],
            amount: "$49"
        )
    }
    .frame(width: 500)
    .padding()
}
#endif
