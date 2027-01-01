import SwiftUI

/// A capsule for one option of a filter or a product variant.
///
/// The chip only draws itself; put it inside a `Button` to make it tappable.
///
/// ```swift
/// Button { color = .blue } label: {
///     ChoiceChip(title: "Blue", swatch: .blue, isSelected: color == .blue)
/// }
/// .buttonStyle(.plain)
/// ```
public struct ChoiceChip: View {
    private let title: String
    private let systemImage: String?
    private let swatch: Color?
    private let isSelected: Bool

    /// Creates a chip.
    ///
    /// - Parameters:
    ///   - title: The option's name, shown as it is.
    ///   - systemImage: The name of an SF Symbol shown before the title.
    ///   - swatch: A color dot shown before the title, for color options.
    ///   - isSelected: Fills the chip with black in light mode and white in dark mode.
    public init(title: String, systemImage: String? = nil, swatch: Color? = nil, isSelected: Bool = false) {
        self.title = title
        self.systemImage = systemImage
        self.swatch = swatch
        self.isSelected = isSelected
    }

    public var body: some View {
        HStack(spacing: 7) {
            if let swatch {
                Circle()
                    .fill(swatch)
                    .strokeBorder(Color.primary.opacity(0.15))
                    .frame(width: 15, height: 15)
            }
            if let systemImage {
                Image(systemName: systemImage)
                    .font(.footnote.weight(.semibold))
            }
            SymbolText(title)
                .lineLimit(1)
        }
        .font(.subheadline.weight(.medium))
        .foregroundStyle(isSelected ? Color.canvas : .primary)
        .padding(.horizontal, 14)
        .frame(height: 36)
        .background(isSelected ? Color.primary : .primary.opacity(0.07), in: .capsule)
        .contentShape(.capsule)
        .animation(.smooth(duration: 0.2), value: isSelected)
    }
}

#Preview {
    HStack {
        ChoiceChip(title: "iPhone", isSelected: true)
        ChoiceChip(title: "Blue", swatch: .blue)
        ChoiceChip(title: "Value", systemImage: "plus")
    }
    .padding()
}
