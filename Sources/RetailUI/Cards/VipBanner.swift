import SwiftUI

/// A black banner about a membership level: the progress to it, or the badge once it is reached.
///
/// ```swift
/// VipBanner(title: "Progress to VIP", detail: "Earn $5,000 to unlock VIP", progress: 0.4, value: "$3,000", valueCaption: "to go")
///
/// VipBanner(title: "VIP Member", detail: "Lifetime earned: $6,200")
/// ```
public struct VipBanner: View {
    private struct Progress {
        let share: Double
        let value: String
        let caption: String
    }

    private let title: String
    private let detail: String
    private let progress: Progress?
    private let tilt: CGSize

    /// Creates a banner with progress.
    ///
    /// - Parameters:
    ///   - title: The headline.
    ///   - detail: The line under the bar.
    ///   - progress: How full the gold bar is, from `0` to `1`. The percentage is shown next to `detail`.
    ///   - value: What is left.
    ///   - valueCaption: The small text under `value`.
    ///   - tilt: The value from ``TiltReader``.
    public init(title: String, detail: String, progress: Double, value: String, valueCaption: String, tilt: CGSize = .zero) {
        self.title = title
        self.detail = detail
        self.progress = Progress(share: progress, value: value, caption: valueCaption)
        self.tilt = tilt
    }

    /// Creates a banner with a gold badge.
    ///
    /// - Parameters:
    ///   - title: The level's name.
    ///   - detail: The line under it.
    ///   - tilt: The value from ``TiltReader``.
    public init(title: String, detail: String, tilt: CGSize = .zero) {
        self.title = title
        self.detail = detail
        progress = nil
        self.tilt = tilt
    }

    public var body: some View {
        ZStack {
            if let progress {
                progressContent(progress)
            } else {
                badgeContent
            }
        }
        .background { SheenSurface(cornerRadius: 20, tilt: tilt) }
    }

    private func progressContent(_ progress: Progress) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .firstTextBaseline) {
                Text(title)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(.white)

                Spacer()

                VStack(alignment: .trailing, spacing: 1) {
                    SymbolText(progress.value)
                        .font(.system(size: 15, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)

                    SymbolText(progress.caption)
                        .font(.system(size: 10))
                        .foregroundStyle(.white.opacity(0.62))
                }
            }

            GoldBar(progress: progress.share, height: 8)

            HStack {
                SymbolText(detail)
                    .font(.system(size: 12))

                Spacer()

                Text(progress.share, format: .percent.precision(.fractionLength(0)))
                    .font(.system(size: 12, weight: .semibold, design: .rounded))
            }
            .foregroundStyle(.white.opacity(0.62))
        }
        .padding(18)
    }

    private var badgeContent: some View {
        HStack(spacing: 16) {
            Image(systemName: "checkmark.seal.fill")
                .font(.system(size: 40))
                .foregroundStyle(LinearGradient.gold)

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(.white)

                SymbolText(detail)
                    .font(.system(size: 13))
                    .foregroundStyle(.white.opacity(0.62))
            }
            Spacer()
        }
        .padding(20)
    }
}

#Preview {
    VStack(spacing: 20) {
        VipBanner(title: "Progress to VIP", detail: "Earn $5,000 to unlock VIP", progress: 0.4, value: "$3,000", valueCaption: "to go")
        VipBanner(title: "VIP Member", detail: "Lifetime earned: $6,200")
    }
    .padding()
}
