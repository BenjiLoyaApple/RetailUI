import DesignKit
import SwiftUI

/// A black membership card with a gold balance and progress to the next level.
///
/// Put it in a ``TiltReader``: the card leans and its light moves with scrolling and with the phone.
///
/// ```swift
/// TiltReader { tilt in
///     LoyaltyCard(title: "Store", balance: 4_000, progress: 0.38, footer: "$3,100 to VIP", tilt: tilt) { $0.money() }
/// }
/// .frame(height: 190)
/// ```
public struct LoyaltyCard: View {
    /// The card's corner radius, for a matching transition or shadow.
    public static let cornerRadius: CGFloat = 26

    private let title: String
    private let balance: Int
    private let progress: Double
    private let footer: String
    private let footerSymbol: String?
    private let tilt: CGSize
    private let format: (Int) -> String

    /// Creates a card. It takes all the space it is given.
    ///
    /// - Parameters:
    ///   - title: The name at the top, such as the store's.
    ///   - balance: The balance. The digits roll when it changes.
    ///   - progress: How full the gold bar is, from `0` to `1`.
    ///   - footer: The line under the bar.
    ///   - footerSymbol: An SF Symbol before the footer.
    ///   - tilt: The value from ``TiltReader``.
    ///   - format: Turns the balance into text.
    public init(
        title: String,
        balance: Int,
        progress: Double,
        footer: String,
        footerSymbol: String? = nil,
        tilt: CGSize = .zero,
        format: @escaping (Int) -> String
    ) {
        self.title = title
        self.balance = balance
        self.progress = progress
        self.footer = footer
        self.footerSymbol = footerSymbol
        self.tilt = tilt
        self.format = format
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(title)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.white)

            Spacer(minLength: 0)

            AnimatedNumberText(value: balance, format: format)
                .font(.system(size: 46, weight: .bold))
                .tracking(-1.6)
                .foregroundStyle(LinearGradient.gold)
                .lineLimit(1)
                .minimumScaleFactor(0.5)

            GoldBar(progress: progress, height: 4)
                .padding(.top, 8)

            footerLabel
                .font(.footnote)
                .foregroundStyle(.white.opacity(0.62))
                .lineLimit(1)
                .minimumScaleFactor(0.8)
                .padding(.top, 8)
        }
        .padding(17)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        .background { SheenSurface(cornerRadius: Self.cornerRadius, tilt: tilt) }
        .contentShape(.rect(cornerRadius: Self.cornerRadius))
        .rotation3DEffect(.degrees(tilt.width * 7), axis: (x: 0, y: 1, z: 0), perspective: 0.5)
        .rotation3DEffect(.degrees(tilt.height * -7), axis: (x: 1, y: 0, z: 0), perspective: 0.5)
    }

    @ViewBuilder
    private var footerLabel: some View {
        if let footerSymbol {
            Label(footer, systemImage: footerSymbol)
        } else {
            Text(footer)
        }
    }
}

struct GoldBar: View {
    let progress: Double
    let height: CGFloat

    var body: some View {
        GeometryReader { proxy in
            Capsule()
                .fill(.white.opacity(0.14))
                .overlay(alignment: .leading) {
                    Capsule()
                        .fill(LinearGradient.gold)
                        .frame(width: max(height, proxy.size.width * min(max(progress, 0), 1)))
                        .animation(.smooth(duration: 1), value: progress)
                }
        }
        .frame(height: height)
    }
}

#Preview {
    HStack {
        LoyaltyCard(title: "Store", balance: 40, progress: 0.38, footer: "$3,100 to VIP") { "$\($0)" }
        LoyaltyCard(title: "Store", balance: 1_200, progress: 1, footer: "VIP Member", footerSymbol: "checkmark.seal.fill") { "$\($0)" }
    }
    .frame(height: 190)
    .padding(.horizontal, 15)
}
