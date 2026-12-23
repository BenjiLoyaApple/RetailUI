import SwiftUI

/// How much of a product is left.
public enum StockLevel: Sendable {
    /// Enough. Green.
    case available
    /// Running out. Orange.
    case low
    /// Nothing left. Red.
    case none

    var color: Color {
        switch self {
        case .available: .green
        case .low: .orange
        case .none: .red
        }
    }
}

/// A colored dot with the number of pieces in stock.
///
/// ```swift
/// StockBadge(title: "14 pcs", level: .available)
/// ```
public struct StockBadge: View {
    private let title: String
    private let level: StockLevel

    /// Creates a badge.
    ///
    /// - Parameters:
    ///   - title: The number of pieces, shown as it is.
    ///   - level: The dot's color.
    public init(title: String, level: StockLevel) {
        self.title = title
        self.level = level
    }

    public var body: some View {
        HStack(spacing: 5) {
            StockDot(level: level)
            Text(title)
                .font(.footnote)
                .foregroundStyle(.secondary)
                .contentTransition(.numericText())
        }
    }
}

/// The dot of a ``StockBadge`` alone.
public struct StockDot: View {
    private let level: StockLevel

    /// Creates a dot.
    public init(level: StockLevel) {
        self.level = level
    }

    public var body: some View {
        Circle()
            .fill(level.color)
            .frame(width: 7, height: 7)
    }
}

#Preview {
    HStack(spacing: 20) {
        StockBadge(title: "14 pcs", level: .available)
        StockBadge(title: "2 pcs", level: .low)
        StockBadge(title: "none", level: .none)
    }
}
