import SwiftUI

/// A house with an arched door, softer than the system symbol. Used for the home tab, addresses and delivery.
public struct HomeGlyph: View {
    private let isFilled: Bool
    private let size: CGFloat
    private let color: Color

    /// Creates a glyph.
    ///
    /// - Parameters:
    ///   - isFilled: Fills the house. The change is animated inside `withAnimation`.
    ///   - size: The width and height.
    ///   - color: The color. Black in light mode and white in dark mode by default.
    public init(isFilled: Bool = false, size: CGFloat = 21, color: Color? = nil) {
        self.isFilled = isFilled
        self.size = size
        self.color = color ?? .ink
    }

    public var body: some View {
        ZStack {
            HouseShape()
                .stroke(color, style: StrokeStyle(lineWidth: size * 0.09, lineCap: .round, lineJoin: .round))
                .background {
                    if isFilled {
                        HouseShape()
                            .fill(color)
                    }
                }
                .id(isFilled)
                .transition(.scale(scale: 0.4).combined(with: .opacity))
        }
        .frame(width: size, height: size)
    }
}

private struct HouseShape: Shape {
    func path(in rect: CGRect) -> Path {
        let size = min(rect.width, rect.height)
        let eave = rect.minY + rect.height * 0.3
        let doorWidth = rect.width * 0.4
        let doorTop = rect.maxY - rect.height * 0.46
        let doorLeft = rect.midX - doorWidth / 2
        let doorRight = rect.midX + doorWidth / 2

        var path = Path()
        path.move(to: CGPoint(x: doorRight, y: rect.maxY))
        path.addArc(
            tangent1End: CGPoint(x: rect.maxX, y: rect.maxY),
            tangent2End: CGPoint(x: rect.maxX, y: eave),
            radius: size * 0.17
        )
        path.addArc(
            tangent1End: CGPoint(x: rect.maxX, y: eave),
            tangent2End: CGPoint(x: rect.midX, y: rect.minY),
            radius: size * 0.12
        )
        path.addArc(
            tangent1End: CGPoint(x: rect.midX, y: rect.minY),
            tangent2End: CGPoint(x: rect.minX, y: eave),
            radius: size * 0.1
        )
        path.addArc(
            tangent1End: CGPoint(x: rect.minX, y: eave),
            tangent2End: CGPoint(x: rect.minX, y: rect.maxY),
            radius: size * 0.12
        )
        path.addArc(
            tangent1End: CGPoint(x: rect.minX, y: rect.maxY),
            tangent2End: CGPoint(x: doorLeft, y: rect.maxY),
            radius: size * 0.17
        )
        path.addLine(to: CGPoint(x: doorLeft, y: rect.maxY))
        path.addArc(
            tangent1End: CGPoint(x: doorLeft, y: doorTop),
            tangent2End: CGPoint(x: rect.midX, y: doorTop),
            radius: doorWidth / 2
        )
        path.addArc(
            tangent1End: CGPoint(x: doorRight, y: doorTop),
            tangent2End: CGPoint(x: doorRight, y: rect.maxY),
            radius: doorWidth / 2
        )
        path.closeSubpath()
        return path
    }
}

#Preview {
    HStack(spacing: 24) {
        HomeGlyph(isFilled: false)
        HomeGlyph(isFilled: true)
        HomeGlyph(isFilled: true, size: 13, color: .orange)
    }
    .padding()
}
