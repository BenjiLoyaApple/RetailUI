import SwiftUI

/// A layout that places views in a row and wraps them to the next line, like words in a text.
///
/// ```swift
/// FlowLayout {
///     ForEach(tags, id: \.self) { ChoiceChip(title: $0) }
/// }
/// ```
public struct FlowLayout: Layout {
    private let spacing: CGFloat

    /// Creates a layout.
    ///
    /// - Parameter spacing: The space between views and between lines.
    public init(spacing: CGFloat = 8) {
        self.spacing = spacing
    }

    public func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let result = arrange(in: proposal.width ?? .infinity, subviews: subviews)
        return CGSize(width: proposal.width ?? result.size.width, height: result.size.height)
    }

    public func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let result = arrange(in: bounds.width, subviews: subviews)
        for (subview, origin) in zip(subviews, result.origins) {
            subview.place(
                at: CGPoint(x: bounds.minX + origin.x, y: bounds.minY + origin.y),
                proposal: ProposedViewSize(width: bounds.width, height: nil)
            )
        }
    }

    private func arrange(in width: CGFloat, subviews: Subviews) -> (origins: [CGPoint], size: CGSize) {
        var origins: [CGPoint] = []
        var point = CGPoint.zero
        var rowHeight: CGFloat = 0
        var maxX: CGFloat = 0
        for subview in subviews {
            let size = subview.sizeThatFits(ProposedViewSize(width: width, height: nil))
            if point.x > 0, point.x + size.width > width {
                point = CGPoint(x: 0, y: point.y + rowHeight + spacing)
                rowHeight = 0
            }
            origins.append(point)
            maxX = max(maxX, point.x + size.width)
            rowHeight = max(rowHeight, size.height)
            point.x += size.width + spacing
        }
        return (origins, CGSize(width: maxX, height: point.y + rowHeight))
    }
}

#Preview {
    FlowLayout {
        ForEach(["iPhone", "Mac", "Accessories", "Headphones", "Clothes"], id: \.self) {
            ChoiceChip(title: $0, isSelected: $0 == "Mac")
        }
    }
    .padding()
}
