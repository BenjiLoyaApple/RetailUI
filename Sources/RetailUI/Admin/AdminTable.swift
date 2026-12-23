import SwiftUI

/// A line of a table whose columns share the width.
///
/// ```swift
/// AdminTableColumns(widths: [0.5, 0.25, 0.25], height: 34) { column in
///     Text(titles[column])
/// }
/// ```
public struct AdminTableColumns<Cell: View>: View {
    private let widths: [CGFloat]
    private let height: CGFloat
    private let alignment: (Int) -> Alignment
    private let cell: (Int) -> Cell

    private let spacing: CGFloat = 12

    /// Creates a line.
    ///
    /// - Parameters:
    ///   - widths: The columns' parts of the width. Their sum is one.
    ///   - height: The line's height.
    ///   - alignment: The alignment of a column by its index.
    ///   - cell: The content of a column by its index.
    public init(
        widths: [CGFloat],
        height: CGFloat,
        alignment: @escaping (Int) -> Alignment = { _ in .leading },
        @ViewBuilder cell: @escaping (Int) -> Cell
    ) {
        self.widths = widths
        self.height = height
        self.alignment = alignment
        self.cell = cell
    }

    public var body: some View {
        GeometryReader { geometry in
            let available = max(0, geometry.size.width - spacing * CGFloat(widths.count - 1))
            HStack(spacing: spacing) {
                ForEach(widths.indices, id: \.self) { index in
                    cell(index)
                        .lineLimit(1)
                        .frame(width: available * widths[index], alignment: alignment(index))
                }
            }
            .frame(height: height)
        }
        .frame(height: height)
    }
}

/// A hairline between rows, as thin as the screen can draw.
public struct AdminTableDivider: View {
    private let opacity: Double

    @Environment(\.pixelLength) private var pixelLength
    @Environment(\.colorScheme) private var colorScheme

    /// Creates a divider.
    ///
    /// - Parameter opacity: How dark the line is.
    public init(opacity: Double = 0.06) {
        self.opacity = opacity
    }

    public var body: some View {
        Rectangle()
            .fill((colorScheme == .dark ? Color.white : Color.black).opacity(opacity))
            .frame(height: pixelLength)
            .allowsHitTesting(false)
    }
}

/// Rows with an ``AdminTableDivider`` between them.
public struct AdminTableRows<Row: Identifiable, Content: View>: View {
    private let rows: [Row]
    private let inset: CGFloat
    private let content: (Row) -> Content

    /// Creates rows.
    ///
    /// - Parameters:
    ///   - rows: The rows' data.
    ///   - inset: The space on both sides of the dividers.
    ///   - content: The view of a row.
    public init(rows: [Row], inset: CGFloat = 0, @ViewBuilder content: @escaping (Row) -> Content) {
        self.rows = rows
        self.inset = inset
        self.content = content
    }

    public var body: some View {
        LazyVStack(spacing: 0) {
            ForEach(rows) { row in
                content(row)
                if row.id != rows.last?.id {
                    AdminTableDivider().padding(.horizontal, inset)
                }
            }
        }
    }
}

/// A row that is selected with a click and opened with a double click.
public struct AdminTableRowButton<Content: View>: View {
    private let selected: Bool
    private let onSelect: () -> Void
    private let onOpen: () -> Void
    private let content: Content

    /// Creates a row.
    ///
    /// - Parameters:
    ///   - selected: Highlights the row.
    ///   - onSelect: Runs on a click.
    ///   - onOpen: Runs on a double click.
    ///   - content: The row's content.
    public init(
        selected: Bool,
        onSelect: @escaping () -> Void,
        onOpen: @escaping () -> Void,
        @ViewBuilder content: () -> Content
    ) {
        self.selected = selected
        self.onSelect = onSelect
        self.onOpen = onOpen
        self.content = content()
    }

    public var body: some View {
        Button(action: onSelect) {
            content
                .background {
                    if selected {
                        RoundedRectangle(cornerRadius: 8)
                            .fill(.primary.opacity(0.07))
                            .padding(.horizontal, 5)
                    }
                }
                .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .simultaneousGesture(TapGesture(count: 2).onEnded { onOpen() })
        .accessibilityAddTraits(selected ? .isSelected : [])
    }
}

private struct PreviewRow: Identifiable {
    let id: String
    let amount: String
}

#Preview {
    @Previewable @State var selection: String? = "Alex Morgan"

    AdminTableRows(rows: [PreviewRow(id: "Alex Morgan", amount: "$388"), PreviewRow(id: "Emma Reyes", amount: "$1,124")]) { row in
        AdminTableRowButton(selected: selection == row.id) {
            selection = row.id
        } onOpen: {
        } content: {
            AdminTableColumns(widths: [0.7, 0.3], height: 40, alignment: { $0 == 0 ? .leading : .trailing }) { column in
                Text(column == 0 ? row.id : row.amount)
            }
            .padding(.horizontal, 14)
        }
    }
    .frame(width: 420)
    .padding()
}
