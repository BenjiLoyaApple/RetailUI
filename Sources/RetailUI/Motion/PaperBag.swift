import SwiftUI

/// A white paper shopping bag drawn in code, with your content sticking out of it.
///
/// Place the content around ``rimCenter``; everything below the rim is hidden behind the front wall.
///
/// ```swift
/// PaperBag(logo: Image(.logo)) {
///     Image(.phone)
///         .position(PaperBag<EmptyView>.rimCenter)
/// }
/// ```
public struct PaperBag<Content: View>: View {
    /// The bag's size in points.
    public static var size: CGSize { CGSize(width: 196, height: 282) }
    /// The middle of the opening, where the content goes in.
    public static var rimCenter: CGPoint { CGPoint(x: 98, y: 80) }

    private let logo: Image?
    private let content: Content

    /// Creates a bag.
    ///
    /// - Parameters:
    ///   - logo: A picture or a symbol printed on the front, tinted gray.
    ///   - content: What is in the bag.
    public init(logo: Image? = nil, @ViewBuilder content: () -> Content) {
        self.logo = logo
        self.content = content()
    }

    public var body: some View {
        ZStack {
            shadow
            inside
            handle(from: CGPoint(x: 80, y: 90), to: CGPoint(x: 140, y: 90), height: 78, shade: 0.76)
            content
            depth
            handle(from: CGPoint(x: 52, y: 92), to: CGPoint(x: 112, y: 92), height: 72, shade: 0.93)
                .compositingGroup()
                .shadow(color: .black.opacity(0.22), radius: 2.5, x: 2, y: 2)
            side
            front
        }
        .frame(width: Self.size.width, height: Self.size.height)
    }

    // MARK: - Inside
    private var shadow: some View {
        ZStack {
            Ellipse()
                .fill(.black.opacity(0.2))
                .frame(width: 206, height: 20)
                .blur(radius: 11)
                .position(x: 106, y: 278)
            BagShape.ground
                .fill(.black.opacity(0.4))
                .blur(radius: 3)
        }
    }

    private var inside: some View {
        ZStack {
            BagShape.opening
                .fill(LinearGradient(
                    colors: [Color(white: 0.72), Color(white: 0.86)],
                    startPoint: .leading,
                    endPoint: .trailing
                ))
            BagShape.innerWall
                .fill(LinearGradient(
                    colors: [Color(white: 0.7), Color(white: 0.56)],
                    startPoint: .leading,
                    endPoint: .trailing
                ))
            line([(30, 73), (192, 73)], color: .white.opacity(0.8), width: 0.8)
        }
    }

    private var depth: some View {
        BagShape.opening
            .fill(LinearGradient(
                stops: [
                    .init(color: .clear, location: 0.26),
                    .init(color: .black.opacity(0.42), location: 0.3)
                ],
                startPoint: .top,
                endPoint: .bottom
            ))
    }

    // MARK: - Side
    private var side: some View {
        ZStack {
            BagShape.side
                .fill(Color(white: 0.8))
            BagShape.sideFront
                .fill(LinearGradient(
                    colors: [Color(white: 0.8), Color(white: 0.7)],
                    startPoint: UnitPoint(x: 0.835, y: 0.5),
                    endPoint: UnitPoint(x: 0.89, y: 0.5)
                ))
            BagShape.sideBack
                .fill(LinearGradient(
                    colors: [Color(white: 0.76), Color(white: 0.86), Color(white: 0.88)],
                    startPoint: UnitPoint(x: 0.885, y: 0.5),
                    endPoint: UnitPoint(x: 0.98, y: 0.5)
                ))
            BagShape.sideBase
                .fill(LinearGradient(
                    colors: [Color(white: 0.84), Color(white: 0.74)],
                    startPoint: UnitPoint(x: 0.9, y: 0.83),
                    endPoint: UnitPoint(x: 0.9, y: 1)
                ))

            line([(173, 79), (175, 236)], color: .black.opacity(0.22), width: 5, blur: 3)
            line([(175, 236), (163, 282)], color: .black.opacity(0.22), width: 2.5, blur: 1.6)
            line([(175, 236), (190, 263)], color: .black.opacity(0.16), width: 2.5, blur: 1.6)
            line([(175.6, 236.5), (189.6, 262)], color: .white.opacity(0.35), width: 0.5)
            line([(164, 84), (163, 282)], color: .black.opacity(0.12), width: 6, blur: 4)
            line([(163, 84.4), (173, 79.4), (192, 73.4)], color: .white.opacity(0.75), width: 1)
        }
        .clipShape(BagShape.side)
    }

    // MARK: - Front
    private var front: some View {
        ZStack {
            BagShape.front
                .fill(LinearGradient(
                    stops: [
                        .init(color: Color(white: 0.9), location: 0),
                        .init(color: Color(white: 0.965), location: 0.05),
                        .init(color: Color(white: 0.99), location: 0.22),
                        .init(color: Color(white: 0.975), location: 0.6),
                        .init(color: Color(white: 0.945), location: 0.835)
                    ],
                    startPoint: .leading,
                    endPoint: .trailing
                ))
            BagShape.front
                .fill(LinearGradient(
                    colors: [.clear, .black.opacity(0.075)],
                    startPoint: UnitPoint(x: 0.35, y: 0.5),
                    endPoint: UnitPoint(x: 0.5, y: 1)
                ))

            line([(-6, 236), (60, 296)], color: .black.opacity(0.05), width: 16, blur: 9)
            line([(120, 300), (172, 214)], color: .black.opacity(0.055), width: 14, blur: 8)
            line([(30, 120), (70, 262)], color: .white.opacity(0.7), width: 16, blur: 11)
            line([(53, 86), (54, 104)], color: .black.opacity(0.09), width: 9, blur: 4)
            line([(111, 86), (110, 104)], color: .black.opacity(0.09), width: 9, blur: 4)

            line([(1, 281.5), (163, 281.5)], color: .black.opacity(0.16), width: 2, blur: 1.2)

            line([(163.5, 84), (162.5, 282)], color: .white.opacity(0.7), width: 1.2, blur: 0.4)
            line([(0, 84.5), (164, 84.5)], color: .white, width: 1.2)

            if let logo {
                logo
                    .font(.system(size: 24))
                    .foregroundStyle(Color(white: 0.58))
                    .position(x: 82, y: 180)
            }
        }
        .clipShape(BagShape.front)
    }

    private func line(_ points: [(x: CGFloat, y: CGFloat)], color: Color, width: CGFloat, blur: CGFloat = 0) -> some View {
        Path { $0.addLines(points.map { CGPoint(x: $0.x, y: $0.y) }) }
            .stroke(color, style: StrokeStyle(lineWidth: width, lineCap: .round, lineJoin: .round))
            .blur(radius: blur)
    }

    // MARK: - Handles
    private func handle(from start: CGPoint, to end: CGPoint, height: CGFloat, shade: Double) -> some View {
        let path = Path { path in
            path.move(to: start)
            path.addCurve(
                to: end,
                control1: CGPoint(x: start.x + 1, y: start.y - height * 1.32),
                control2: CGPoint(x: end.x - 1, y: end.y - height * 1.32)
            )
        }
        return ZStack {
            path.stroke(Color(white: shade - 0.13), style: StrokeStyle(lineWidth: 5, lineCap: .round))
            path.stroke(Color(white: shade), style: StrokeStyle(lineWidth: 4, lineCap: .round))
            path.stroke(Color(white: shade - 0.06), style: StrokeStyle(lineWidth: 3.8, dash: [0.8, 1.8]))
        }
    }
}

private enum BagShape {
    static let front = Polygon(points: [(0, 84), (164, 84), (163, 282), (1, 282)])
    static let side = Polygon(points: [(163, 84), (173, 79), (192, 73), (190, 263), (163, 282)])
    static let sideFront = Polygon(points: [(163, 84), (173, 79), (175, 236), (163, 282)])
    static let sideBack = Polygon(points: [(173, 79), (192, 73), (190, 263), (175, 236)])
    static let sideBase = Polygon(points: [(175, 236), (190, 263), (163, 282)])
    static let opening = Polygon(points: [(0, 84), (30, 73), (192, 73), (173, 79), (164, 84)])
    static let innerWall = Polygon(points: [(0, 84), (30, 73), (30, 84)])
    static let ground = Polygon(points: [(4, 279), (30, 268), (192, 262), (164, 284), (2, 284)])
}

private struct Polygon: Shape {
    let points: [(x: CGFloat, y: CGFloat)]

    func path(in rect: CGRect) -> Path {
        Path { path in
            path.addLines(points.map { CGPoint(x: $0.x, y: $0.y) })
            path.closeSubpath()
        }
    }
}

#Preview {
    HStack(spacing: 0) {
        ForEach([ColorScheme.light, .dark], id: \.self) { scheme in
            PaperBag(logo: Image(systemName: "leaf.fill")) {
                Image(systemName: "iphone.gen3")
                    .font(.system(size: 90))
                    .position(PaperBag<EmptyView>.rimCenter)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Color.canvas)
            .environment(\.colorScheme, scheme)
        }
    }
}
