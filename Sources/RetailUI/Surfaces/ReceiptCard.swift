import SwiftUI

/// A paper receipt with a torn edge that slides out from the top when it appears.
///
/// ```swift
/// ReceiptCard {
///     LabeledContent("Subtotal", value: "$1,099")
///     ReceiptDivider()
///     LabeledContent("Total", value: "$1,099")
/// }
/// ```
public struct ReceiptCard<Content: View>: View {
    private let content: Content

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var isPrinted = false

    /// Creates a receipt with its lines in a vertical stack.
    public init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    public var body: some View {
        VStack(spacing: 12) {
            content
        }
        .padding(.horizontal, 18)
        .padding(.top, 18)
        .padding(.bottom, 26)
        .background(Color.photoTile, in: ReceiptShape())
        .visualEffect { [isShown = isPrinted || reduceMotion] content, proxy in
            content.offset(y: isShown ? 0 : -proxy.size.height)
        }
        .clipped()
        .onAppear {
            withAnimation(.smooth(duration: 0.9).delay(0.15)) { isPrinted = true }
        }
    }
}

/// A dashed line between the parts of a ``ReceiptCard``.
public struct ReceiptDivider: View {
    /// Creates a divider.
    public init() { }

    public var body: some View {
        DashedLine()
            .stroke(Color.primary.opacity(0.18), style: StrokeStyle(lineWidth: 1, dash: [4, 4]))
            .frame(height: 1)
            .padding(.vertical, 2)
    }
}

private struct DashedLine: Shape {
    func path(in rect: CGRect) -> Path {
        Path {
            $0.move(to: CGPoint(x: rect.minX, y: rect.midY))
            $0.addLine(to: CGPoint(x: rect.maxX, y: rect.midY))
        }
    }
}

private struct ReceiptShape: Shape {
    private let radius: CGFloat = 26
    private let waveDepth: CGFloat = 6

    func path(in rect: CGRect) -> Path {
        let waves = max(Int(rect.width / 14), 1)
        let step = rect.width / CGFloat(waves)
        let base = rect.maxY - waveDepth

        return Path { path in
            path.move(to: CGPoint(x: rect.minX, y: base))
            path.addArc(tangent1End: CGPoint(x: rect.minX, y: rect.minY), tangent2End: CGPoint(x: rect.midX, y: rect.minY), radius: radius)
            path.addArc(tangent1End: CGPoint(x: rect.maxX, y: rect.minY), tangent2End: CGPoint(x: rect.maxX, y: base), radius: radius)
            path.addLine(to: CGPoint(x: rect.maxX, y: base))
            for index in 0..<waves {
                let start = rect.maxX - CGFloat(index) * step
                path.addQuadCurve(
                    to: CGPoint(x: start - step, y: base),
                    control: CGPoint(x: start - step / 2, y: base + waveDepth * 2)
                )
            }
            path.closeSubpath()
        }
    }
}

#Preview {
    ReceiptCard {
        LabeledContent("iPhone 18 Pro", value: "$1,099")
        ReceiptDivider()
        LabeledContent("Total", value: "$1,099")
            .bold()
    }
    .padding()
}
