import SwiftUI

/// An icon with a small uppercase label and a value under it. A long value can be folded.
///
/// ```swift
/// StackedInfoRow(systemName: "tag.fill", label: "Promo code", value: "SUMMER")
/// ```
public struct StackedInfoRow: View {
    /// The sizes and colors of a row.
    public enum Style: Sendable {
        /// Compact, with a gray icon.
        case standard
        /// Larger, for a page with a few rows.
        case spacious
    }

    private let systemName: String
    private let label: String
    private let value: String
    private let style: Metrics
    private let collapsedLineLimit: Int?
    private let moreTitle: String

    /// Creates a row.
    ///
    /// - Parameters:
    ///   - systemName: The name of an SF Symbol.
    ///   - label: The name of the value.
    ///   - value: The value.
    ///   - style: The sizes and colors.
    ///   - collapsedLineLimit: Folds a longer value to this many lines; a tap unfolds it.
    ///   - moreTitle: The word at the end of a folded value.
    public init(
        systemName: String,
        label: String,
        value: String,
        style: Style = .standard,
        collapsedLineLimit: Int? = nil,
        moreTitle: String = "more"
    ) {
        self.systemName = systemName
        self.label = label
        self.value = value
        self.style = style == .standard ? .standard : .spacious
        self.collapsedLineLimit = collapsedLineLimit
        self.moreTitle = moreTitle
    }

    public var body: some View {
        HStack(alignment: .top, spacing: style.rowSpacing) {
            Image(systemName: systemName)
                .font(.system(size: style.iconSize))
                .foregroundStyle(style.iconColor)
                .frame(width: style.iconWidth)

            VStack(alignment: .leading, spacing: style.textSpacing) {
                Text(label)
                    .font(.system(size: 10, weight: .medium))
                    .tracking(style.labelTracking)
                    .foregroundStyle(style.labelColor)
                    .textCase(.uppercase)

                valueText
                    .font(style.valueFont)
                    .foregroundStyle(.primary)
            }

            Spacer()
        }
        .padding(.vertical, style.verticalPadding)
    }

    @ViewBuilder
    private var valueText: some View {
        if let collapsedLineLimit {
            SymbolText(value)
                .modifier(ExpandableTextModifier(lineLimit: collapsedLineLimit, moreTitle: moreTitle))
        } else {
            SymbolText(value)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}

private struct Metrics {
    var rowSpacing: CGFloat = 14
    var textSpacing: CGFloat = 2
    var iconSize: CGFloat = 16
    var iconWidth: CGFloat = 22
    var iconColor: Color = .secondary
    var labelTracking: CGFloat = 1.6
    var labelColor: Color = .secondary
    var valueFont: Font = .system(size: 15, weight: .medium)
    var verticalPadding: CGFloat = 13

    static let standard = Metrics()

    static let spacious = Metrics(
        rowSpacing: 16,
        textSpacing: 3,
        iconSize: 18,
        iconWidth: 26,
        iconColor: .primary.opacity(0.5),
        labelTracking: 1.8,
        labelColor: .primary.opacity(0.45),
        valueFont: .system(size: 16, weight: .semibold),
        verticalPadding: 14
    )
}

// MARK: - Expandable Text
private struct ExpandableTextModifier: ViewModifier {
    let lineLimit: Int
    let moreTitle: String

    @State private var progress: CGFloat = 0
    @State private var collapsedSize: CGSize = .zero
    @State private var fullHeight: CGFloat = 0
    @State private var moreLabelWidth: CGFloat = 0

    private var isTruncated: Bool { fullHeight > collapsedSize.height + 1 }
    private var isExpanded: Bool { progress == 1 }

    func body(content: Content) -> some View {
        content
            .lineLimit(lineLimit)
            .fixedSize(horizontal: false, vertical: true)
            .hidden()
            .frame(maxWidth: .infinity, alignment: .leading)
            .onGeometryChange(for: CGSize.self) { proxy in
                proxy.size
            } action: { size in
                collapsedSize = size
            }
            .frame(height: isExpanded ? fullHeight : nil, alignment: .top)
            .overlay(alignment: .topLeading) {
                content
                    .textRenderer(
                        ExpandableTextRenderer(
                            visibleLines: isTruncated ? lineLimit : .max,
                            fadeStartX: collapsedSize.width - moreLabelWidth - 8,
                            progress: progress
                        )
                    )
                    .fixedSize(horizontal: false, vertical: true)
                    .onGeometryChange(for: CGFloat.self) { proxy in
                        proxy.size.height
                    } action: { height in
                        fullHeight = height
                    }
                    .allowsHitTesting(false)
            }
            .overlay(alignment: .bottomTrailing) {
                if isTruncated {
                    Text(moreTitle)
                        .foregroundStyle(.secondary)
                        .opacity(1 - progress)
                        .onGeometryChange(for: CGFloat.self) { proxy in
                            proxy.size.width
                        } action: { width in
                            moreLabelWidth = width
                        }
                }
            }
            .contentShape(.rect)
            .onTapGesture {
                guard isTruncated else { return }
                withAnimation(.interpolatingSpring(duration: 0.55, bounce: 0)) {
                    progress = isExpanded ? 0 : 1
                }
            }
    }
}

@Animatable
private struct ExpandableTextRenderer: TextRenderer {
    @AnimatableIgnored var visibleLines: Int
    @AnimatableIgnored var fadeStartX: CGFloat
    var progress: CGFloat

    func draw(layout: Text.Layout, in ctx: inout GraphicsContext) {
        let hiddenLineCount = CGFloat(max(layout.count - visibleLines, 1))

        for (index, line) in layout.enumerated() {
            var lineContext = ctx
            if index < visibleLines - 1 {
                lineContext.draw(line)
            } else if index == visibleLines - 1 {
                drawLastVisibleLine(line, in: lineContext)
            } else {
                let start = CGFloat(index - visibleLines) / hiddenLineCount
                let lineProgress = min(max((progress - start) * hiddenLineCount, 0), 1)
                lineContext.opacity = lineProgress
                lineContext.addFilter(.blur(radius: 5 * (1 - lineProgress)))
                lineContext.draw(line)
            }
        }
    }

    private func drawLastVisibleLine(_ line: Text.Layout.Line, in ctx: GraphicsContext) {
        for run in line {
            for slice in run {
                var sliceContext = ctx
                if slice.typographicBounds.rect.maxX > fadeStartX {
                    sliceContext.opacity = progress
                }
                sliceContext.draw(slice)
            }
        }
    }
}

#Preview {
    VStack(spacing: 0) {
        StackedInfoRow(systemName: "tag.fill", label: "Promo code", value: "SUMMER")
        StackedInfoRow(systemName: "clock", label: "Valid until", value: "Dec 31, 2026", style: .spacious)
        StackedInfoRow(
            systemName: "text.alignleft",
            label: "Description",
            value: String(repeating: "Soft heavyweight cotton with a relaxed fit and a clean, minimal look. ", count: 4),
            collapsedLineLimit: 3
        )
    }
    .padding(20)
}
