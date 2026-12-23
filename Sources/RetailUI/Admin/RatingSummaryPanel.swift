import SwiftUI

/// The average rating with its stars, and a bar for every number of stars, for the top of a wide window.
///
/// For a phone use ``RatingDistribution``.
///
/// ```swift
/// RatingSummaryPanel(average: 4.7, starCounts: [0, 0, 0, 1, 2], caption: "3 reviews")
/// ```
public struct RatingSummaryPanel: View {
    private let average: Double
    private let starCounts: [Int]
    private let caption: String

    /// Creates a panel.
    ///
    /// - Parameters:
    ///   - average: The mean rating.
    ///   - starCounts: The number of reviews with one star, two stars and so on.
    ///   - caption: The text under the stars.
    public init(average: Double, starCounts: [Int], caption: String) {
        self.average = average
        self.starCounts = starCounts
        self.caption = caption
    }

    public var body: some View {
        HStack(alignment: .center, spacing: 20) {
            VStack(spacing: 2) {
                Text(average, format: .number.precision(.fractionLength(1)))
                    .font(.system(size: 32, weight: .semibold, design: .rounded))
                    .monospacedDigit()
                StarRating(rating: Int(average.rounded()), maxRating: starCounts.count, size: 10, tint: .yellow, emptyTint: .secondary)
                Text(caption)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            VStack(alignment: .leading, spacing: 2) {
                ForEach(starCounts.indices.reversed(), id: \.self) { index in
                    row(stars: index + 1, count: starCounts[index])
                }
            }

            Spacer(minLength: 0)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
    }

    private func row(stars: Int, count: Int) -> some View {
        let total = starCounts.reduce(0, +)
        let fraction = total == 0 ? 0 : Double(count) / Double(total)
        return HStack(spacing: 6) {
            Text(verbatim: "\(stars)")
                .font(.caption)
                .monospacedDigit()
                .frame(width: 10, alignment: .trailing)

            Image(systemName: "star.fill")
                .font(.caption2)
                .foregroundStyle(.yellow)

            Capsule()
                .fill(.quaternary)
                .frame(height: 6)
                .overlay(alignment: .leading) {
                    GeometryReader { proxy in
                        Capsule()
                            .fill(.yellow)
                            .frame(width: proxy.size.width * fraction)
                    }
                }
                .frame(minWidth: 40, maxWidth: 160)

            Text(verbatim: "\(count)")
                .font(.caption)
                .monospacedDigit()
                .foregroundStyle(.secondary)
                .frame(width: 28, alignment: .trailing)
        }
    }
}

#Preview {
    RatingSummaryPanel(average: 4.7, starCounts: [0, 0, 0, 1, 2], caption: "3 reviews")
        .frame(width: 600)
}
