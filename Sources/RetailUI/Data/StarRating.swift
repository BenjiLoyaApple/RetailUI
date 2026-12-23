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

/// Large stars that set a rating with a tap.
public struct StarPicker: View {
    private let maxRating: Int
    private let tint: Color
    @Binding private var rating: Int

    /// Creates a picker.
    ///
    /// - Parameters:
    ///   - rating: The chosen rating, from one; zero while nothing is chosen.
    ///   - maxRating: The number of stars.
    ///   - tint: The filled stars' color.
    public init(rating: Binding<Int>, maxRating: Int = 5, tint: Color = .orange) {
        self._rating = rating
        self.maxRating = maxRating
        self.tint = tint
    }

    public var body: some View {
        HStack(spacing: 14) {
            ForEach(0..<maxRating, id: \.self) { index in
                Button {
                    rating = index + 1
                } label: {
                    Image(systemName: index < rating ? "star.fill" : "star")
                        .font(.system(size: 32))
                        .foregroundStyle(index < rating ? tint : .secondary.opacity(0.5))
                        .symbolEffect(.bounce, value: rating == index + 1)
                }
                .buttonStyle(.plain)
            }
        }
        .sensoryFeedback(.selection, trigger: rating)
    }
}

#Preview {
    @Previewable @State var rating = 4

    VStack(spacing: 20) {
        StarRating(rating: rating)
        StarPicker(rating: $rating)
    }
    .padding()
}
