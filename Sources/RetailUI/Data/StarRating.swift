import SwiftUI

/// A row of stars that shows a rating.
public struct StarRating: View {
    private let rating: Int
    private let maxRating: Int
    private let size: CGFloat
    private let tint: Color
    private let emptyTint: Color

    /// Creates a rating.
    ///
    /// - Parameters:
    ///   - rating: The number of filled stars.
    ///   - maxRating: The number of stars.
    ///   - size: The stars' font size.
    ///   - tint: The filled stars' color.
    ///   - emptyTint: The outlined stars' color.
    public init(
        rating: Int,
        maxRating: Int = 5,
        size: CGFloat = 12,
        tint: Color = .orange,
        emptyTint: Color = .secondary.opacity(0.4)
    ) {
        self.rating = rating
        self.maxRating = maxRating
        self.size = size
        self.tint = tint
        self.emptyTint = emptyTint
    }

    public var body: some View {
        HStack(spacing: 2) {
            ForEach(0..<maxRating, id: \.self) { index in
                Image(systemName: index < rating ? "star.fill" : "star")
                    .font(.system(size: size))
                    .foregroundStyle(index < rating ? tint : emptyTint)
            }
        }
    }
}

#Preview {
    StarRating(rating: 4)
        .padding()
}
