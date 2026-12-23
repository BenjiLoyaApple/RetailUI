import SwiftUI

/// A search capsule of Liquid Glass. A round cancel button splits off it while the user is searching.
///
/// ```swift
/// GlassSearchBar(text: $query, prompt: "Search products")
///     .padding(.horizontal, 15)
/// ```
public struct GlassSearchBar: View {
    @Binding private var text: String
    private let prompt: String
    private let tint: Color

    @FocusState private var isFocused: Bool
    @Namespace private var glass

    private var isActive: Bool { isFocused || !text.isEmpty }

    /// Creates a search bar.
    ///
    /// - Parameters:
    ///   - text: The search text.
    ///   - prompt: The text of an empty field.
    ///   - tint: The magnifying glass's color during a search.
    public init(text: Binding<String>, prompt: String, tint: Color = .orange) {
        _text = text
        self.prompt = prompt
        self.tint = tint
    }

    public var body: some View {
        GlassEffectContainer(spacing: 10) {
            HStack(spacing: 10) {
                field

                if isActive {
                    Button {
                        text = ""
                        isFocused = false
                    } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 17, weight: .semibold))
                            .foregroundStyle(.primary)
                            .frame(width: 50, height: 50)
                            .contentShape(.circle)
                            .glassEffect(.regular.interactive(), in: .circle)
                            .glassEffectID("cancel", in: glass)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .animation(.bouncy(duration: 0.4), value: isActive)
    }

    private var field: some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(isActive ? tint : Color.primary)
                .symbolEffect(.bounce, value: isFocused)

            TextField(prompt, text: $text)
                .textFieldStyle(.plain)
                .focused($isFocused)
                .submitLabel(.search)
                .autocorrectionDisabled()
        }
        .padding(.horizontal, 18)
        .frame(height: 50)
        .contentShape(.capsule)
        .onTapGesture { isFocused = true }
        .glassEffect(.regular.interactive(), in: .capsule)
        .glassEffectID("field", in: glass)
    }
}

#Preview {
    @Previewable @State var text = ""

    GlassSearchBar(text: $text, prompt: "Search products")
        .padding()
}
