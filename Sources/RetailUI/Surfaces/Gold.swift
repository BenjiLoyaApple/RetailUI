import SwiftUI

extension LinearGradient {
    /// The gold of ``LoyaltyCard`` and ``VipBanner``, from leading to trailing.
    public static let gold = LinearGradient(
        colors: [
            Color(red: 0.97, green: 0.89, blue: 0.73),
            Color(red: 0.85, green: 0.67, blue: 0.42),
            Color(red: 0.95, green: 0.85, blue: 0.66)
        ],
        startPoint: .leading,
        endPoint: .trailing
    )
}
