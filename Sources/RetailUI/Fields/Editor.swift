#if os(macOS)
import SwiftUI

/// An editor sheet for the Mac: a preview with a summary on the side, a form in the middle and glass buttons at the bottom.
///
/// ```swift
/// EditorLayout(title: "Edit promo", error: model.error, saveTitle: "Save", cancelTitle: "Cancel", canSave: model.hasChanges, onSave: model.save) {
///     CoverPreview()
/// } sidebar: {
///     EditorSidebarSection(title: "Details") { EditorSummaryRow(title: "Code", value: "WEEKEND20") }
/// } content: {
///     EditorSection(title: "General") { TextFieldRow(title: "Title", text: $title) }
/// }
/// ```
public struct EditorLayout<Hero: View, Sidebar: View, Content: View>: View {
    private let title: String
    private let error: String?
    private let saveTitle: String
    private let cancelTitle: String
    private let canSave: Bool
    private let onSave: () async -> Void
    private let hero: Hero
    private let sidebar: Sidebar
    private let content: Content

    @Environment(\.dismiss) private var dismiss

    /// Creates a sheet. Texts are shown as they are.
    ///
    /// - Parameters:
    ///   - title: The window's title.
    ///   - error: The message under the preview, or `nil`.
    ///   - saveTitle: The title of the save button.
    ///   - cancelTitle: The title of the button that closes the sheet.
    ///   - canSave: Turns the save button on.
    ///   - onSave: Runs on a tap on the save button.
    ///   - hero: The preview at the top of the side column.
    ///   - sidebar: The summary under the preview.
    ///   - content: The form's sections.
    public init(
        title: String,
        error: String?,
        saveTitle: String,
        cancelTitle: String,
        canSave: Bool,
        onSave: @escaping () async -> Void,
        @ViewBuilder hero: () -> Hero,
        @ViewBuilder sidebar: () -> Sidebar,
        @ViewBuilder content: () -> Content
    ) {
        self.title = title
        self.error = error
        self.saveTitle = saveTitle
        self.cancelTitle = cancelTitle
        self.canSave = canSave
        self.onSave = onSave
        self.hero = hero()
        self.sidebar = sidebar()
        self.content = content()
    }

    public var body: some View {
        NavigationSplitView(columnVisibility: .constant(.all)) {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    hero

                    if let error {
                        Label(error, systemImage: "exclamationmark.triangle.fill")
                            .foregroundStyle(.red)
                            .padding(10)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(.red.opacity(0.1), in: .rect(cornerRadius: 8))
                            .transition(.move(edge: .top).combined(with: .opacity))
                    }

                    sidebar
                        .padding(.horizontal, 8)
                }
                .padding(12)
                .animation(.snappy(duration: 0.2), value: error)
            }
            .navigationSplitViewColumnWidth(320)
            .toolbar(removing: .sidebarToggle)
        } detail: {
            ScrollView {
                VStack(alignment: .leading, spacing: 36) {
                    content
                }
                .padding(.horizontal, 28)
                .padding(.vertical, 12)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .toggleStyle(.switch)
            .navigationTitle(title)
            .safeAreaBar(edge: .bottom) {
                actions
            }
        }
        .frame(width: 960, height: 680)
    }

    private var actions: some View {
        GlassEffectContainer(spacing: 10) {
            HStack(spacing: 10) {
                Spacer()

                Button(cancelTitle) {
                    dismiss()
                }
                .keyboardShortcut(.cancelAction)
                .buttonStyle(.glass)

                Button(saveTitle) {
                    Task { await onSave() }
                }
                .keyboardShortcut(.defaultAction)
                .buttonStyle(.glassProminent)
                .disabled(!canSave)
            }
            .controlSize(.large)
        }
        .padding(16)
    }
}

/// A titled group of an editor's fields.
public struct EditorSection<Content: View>: View {
    private let title: String
    private let footer: String?
    private let content: Content

    /// Creates a section.
    ///
    /// - Parameters:
    ///   - title: The section's title.
    ///   - footer: A note under the fields.
    ///   - content: The fields.
    public init(title: String, footer: String? = nil, @ViewBuilder content: () -> Content) {
        self.title = title
        self.footer = footer
        self.content = content()
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(title)
                .font(.title3.weight(.semibold))

            VStack(alignment: .leading, spacing: 10) {
                content
            }

            if let footer {
                SymbolText(footer)
                    .font(.callout)
                    .foregroundStyle(.secondary)
            }
        }
    }
}

/// A line of an editor: a name and any control.
public struct EditorRow<Content: View>: View {
    private let title: String
    private let content: Content

    /// Creates a line.
    ///
    /// - Parameters:
    ///   - title: The control's name.
    ///   - content: The control.
    public init(title: String, @ViewBuilder content: () -> Content) {
        self.title = title
        self.content = content()
    }

    public var body: some View {
        HStack(spacing: 16) {
            Text(title)
                .frame(width: 170, alignment: .leading)

            content

            Spacer(minLength: 0)
        }
        .frame(minHeight: 30)
    }
}

/// A gray text field with an accent outline while it is being edited. A capsule for one line, a rounded rectangle for several.
public struct EditorTextField: View {
    private let showsFocusRing: Bool
    private let title: String
    @Binding private var text: String
    private let prompt: Text?
    private let axis: Axis

    @FocusState private var isFocused: Bool

    /// Creates a field.
    ///
    /// - Parameters:
    ///   - showsFocusRing: Shows the outline.
    ///   - title: The field's name for VoiceOver.
    ///   - text: The typed text.
    ///   - prompt: The text of an empty field.
    ///   - axis: `.vertical` for a field that grows.
    public init(
        showsFocusRing: Bool = true,
        title: String,
        text: Binding<String>,
        prompt: Text? = nil,
        axis: Axis = .horizontal
    ) {
        self.showsFocusRing = showsFocusRing
        self.title = title
        self._text = text
        self.prompt = prompt
        self.axis = axis
    }

    private var shape: AnyShape {
        axis == .horizontal ? AnyShape(.capsule) : AnyShape(.rect(cornerRadius: 14))
    }

    public var body: some View {
        TextField(title, text: $text, prompt: prompt, axis: axis)
            .labelsHidden()
            .textFieldStyle(.plain)
            .focused($isFocused)
            .padding(.horizontal, 14)
            .padding(.vertical, 7)
            .editorFieldBackground(in: shape)
            .overlay {
                shape
                    .stroke(Color.accentColor, lineWidth: 2)
                    .opacity(showsFocusRing && isFocused ? 1 : 0)
            }
            .animation(.snappy(duration: 0.15), value: isFocused)
    }
}

extension View {
    /// Puts a view on the background of ``EditorTextField``.
    public func editorFieldBackground(in shape: some Shape = .capsule) -> some View {
        background(.fill.tertiary.opacity(0.4), in: shape)
    }

    /// Makes a menu look like ``EditorTextField``.
    public func editorMenu() -> some View {
        buttonStyle(.borderless)
            .padding(.horizontal, 12)
            .padding(.vertical, 5)
            .editorFieldBackground()
    }
}

/// An ``EditorRow`` with a text field.
public struct TextFieldRow: View {
    private let title: String
    @Binding private var text: String
    private let prompt: Text?
    private let axis: Axis

    /// Creates a line.
    ///
    /// - Parameters:
    ///   - title: The field's name.
    ///   - text: The typed text.
    ///   - prompt: The text of an empty field.
    ///   - axis: `.vertical` for a field that grows.
    public init(title: String, text: Binding<String>, prompt: Text? = nil, axis: Axis = .horizontal) {
        self.title = title
        self._text = text
        self.prompt = prompt
        self.axis = axis
    }

    public var body: some View {
        EditorRow(title: title) {
            EditorTextField(title: title, text: $text, prompt: prompt, axis: axis)
                .frame(width: 300)
        }
    }
}

/// An ``EditorRow`` with a short field for a number and its unit.
public struct NumberField: View {
    private let title: String
    @Binding private var text: String
    private let unit: String?
    private let prompt: String?

    /// Creates a line.
    ///
    /// - Parameters:
    ///   - title: The field's name.
    ///   - text: The typed text.
    ///   - unit: The unit after the field.
    ///   - prompt: The text of an empty field.
    public init(title: String, text: Binding<String>, unit: String? = nil, prompt: String? = nil) {
        self.title = title
        self._text = text
        self.unit = unit
        self.prompt = prompt
    }

    public var body: some View {
        EditorRow(title: title) {
            EditorTextField(title: title, text: $text, prompt: prompt.map { Text($0) })
                .multilineTextAlignment(.trailing)
                .monospacedDigit()
                .frame(width: 120)

            if let unit {
                SymbolText(unit)
                    .foregroundStyle(.secondary)
            }
        }
    }
}

/// A titled group in the side column of ``EditorLayout``.
public struct EditorSidebarSection<Content: View>: View {
    private let title: String
    private let content: Content

    /// Creates a group.
    ///
    /// - Parameters:
    ///   - title: The group's title.
    ///   - content: The group's rows.
    public init(title: String, @ViewBuilder content: () -> Content) {
        self.title = title
        self.content = content()
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.secondary)

            content
        }
    }
}

/// A name and a value in the side column of ``EditorLayout``.
public struct EditorSummaryRow: View {
    private let title: String
    private let value: String

    /// Creates a row.
    ///
    /// - Parameters:
    ///   - title: The value's name.
    ///   - value: The formatted value.
    public init(title: String, value: String) {
        self.title = title
        self.value = value
    }

    public var body: some View {
        HStack {
            Text(title)
                .foregroundStyle(.secondary)
            Spacer(minLength: 8)
            SymbolText(value)
                .monospacedDigit()
                .lineLimit(1)
        }
    }
}

/// An editor's page: a heading, two columns that stack in a narrow window, and sections as wide as the page.
public struct EditorPage<Heading: View, Media: View, Details: View, Sections: View>: View {
    private let heading: Heading
    private let media: Media
    private let details: Details
    private let sections: Sections

    /// Creates a page.
    ///
    /// - Parameters:
    ///   - heading: The title with the page's buttons.
    ///   - media: The leading column.
    ///   - details: The trailing column.
    ///   - sections: The blocks under the columns.
    public init(
        @ViewBuilder heading: () -> Heading,
        @ViewBuilder media: () -> Media,
        @ViewBuilder details: () -> Details,
        @ViewBuilder sections: () -> Sections
    ) {
        self.heading = heading()
        self.media = media()
        self.details = details()
        self.sections = sections()
    }

    public var body: some View {
        GeometryReader { geometry in
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    heading

                    let columns = geometry.size.width >= 740
                        ? AnyLayout(HStackLayout(alignment: .top, spacing: 16))
                        : AnyLayout(VStackLayout(alignment: .leading, spacing: 16))
                    columns {
                        media.frame(maxWidth: .infinity)
                        details.frame(maxWidth: .infinity)
                    }

                    sections
                }
                .frame(maxWidth: 1280)
                .padding(20)
                .frame(maxWidth: .infinity)
            }
        }
    }
}

#Preview {
    EditorLayout(
        title: "Edit promo",
        error: "Title is required.",
        saveTitle: "Save",
        cancelTitle: "Cancel",
        canSave: true,
        onSave: {}
    ) {
        LinearGradient(colors: [.purple, .pink], startPoint: .topLeading, endPoint: .bottomTrailing)
            .frame(height: 220)
            .clipShape(.rect(cornerRadius: 12))
    } sidebar: {
        EditorSidebarSection(title: "Details") {
            EditorSummaryRow(title: "Code", value: "WEEKEND20")
        }
    } content: {
        EditorSection(title: "General") {
            TextFieldRow(title: "Title", text: .constant("Weekend"))
            NumberField(title: "Discount", text: .constant("20"), unit: "%")
            EditorRow(title: "Active") {
                Toggle("Active", isOn: .constant(true))
                    .labelsHidden()
            }
        }
    }
}
#endif
