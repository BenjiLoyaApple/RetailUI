import SwiftUI

/// The average rating next to a bar for every number of stars.
///
/// ```swift
/// RatingDistribution(average: 4.7, starCounts: [0, 0, 0, 1, 2], caption: "3 reviews")
/// ```
public struct RatingDistribution: View {
    private let average: Double
    private let starCounts: [Int]
    private let caption: String
    private let tint: Color

    /// Creates a summary.
    ///
    /// - Parameters:
    ///   - average: The mean rating.
    ///   - starCounts: The number of reviews with one star, two stars and so on.
    ///   - caption: The line under the stars, such as the number of reviews, shown as it is.
    ///   - tint: The color of the stars and bars.
    public init(average: Double, starCounts: [Int], caption: String, tint: Color = .orange) {
        self.average = average
        self.starCounts = starCounts
        self.caption = caption
        self.tint = tint
    }

    public var body: some View {
        HStack(alignment: .center, spacing: 16) {
            VStack(spacing: 4) {
                Text(average, format: .number.precision(.fractionLength(1)))
                    .font(.system(size: 40, weight: .bold, design: .rounded))
                StarRating(rating: Int(average.rounded()), maxRating: starCounts.count, tint: tint)
                Text(caption)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            VStack(spacing: 4) {
                ForEach(starCounts.indices.reversed(), id: \.self) { index in
                    HStack(spacing: 6) {
                        Text(index + 1, format: .number)
                            .frame(width: 10)
                        bar(fraction: fraction(starCounts[index]))
                        Text(starCounts[index], format: .number)
                            .frame(width: 22, alignment: .trailing)
                    }
                }
            }
            .font(.caption.monospacedDigit())
            .foregroundStyle(.secondary)
        }
    }

    private func bar(fraction: CGFloat) -> some View {
        GeometryReader { proxy in
            Capsule()
                .fill(Color.secondary.opacity(0.15))
                .overlay(alignment: .leading) {
                    Capsule()
                        .fill(tint)
                        .frame(width: proxy.size.width * fraction)
                }
        }
        .frame(height: 6)
    }

    private func fraction(_ starCount: Int) -> CGFloat {
        let total = starCounts.reduce(0, +)
        return total == 0 ? 0 : CGFloat(starCount) / CGFloat(total)
    }
}

#Preview {
    RatingDistribution(average: 4.7, starCounts: [0, 0, 0, 1, 2], caption: "3 reviews")
        .padding()
}
