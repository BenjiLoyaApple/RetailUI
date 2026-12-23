import SwiftUI

/// A date on a glass tile. A tap opens a wheel picker next to it.
///
/// The picker follows the calendar and the time zone of the environment.
///
/// ```swift
/// DateTile(title: "Date of birth", date: $birthDate, prompt: "Select date") {
///     $0.formatted(date: .abbreviated, time: .omitted)
/// }
/// ```
public struct DateTile: View {
    private let title: String
    @Binding private var date: Date?
    private let latest: Date
    private let prompt: String
    private let error: String?
    private let format: (Date) -> String

    @State private var isPickerPresented = false

    /// Creates a tile.
    ///
    /// - Parameters:
    ///   - title: The date's name.
    ///   - date: The date. While it is `nil`, the first tap sets it to `latest`.
    ///   - latest: The last date that can be chosen.
    ///   - prompt: The text while there is no date.
    ///   - error: The error under the date, or `nil`.
    ///   - format: Turns the date into text.
    public init(
        title: String,
        date: Binding<Date?>,
        latest: Date = .now,
        prompt: String,
        error: String? = nil,
        format: @escaping (Date) -> String
    ) {
        self.title = title
        _date = date
        self.latest = latest
        self.prompt = prompt
        self.error = error
        self.format = format
    }

    public var body: some View {
        Button {
            if date == nil { date = latest }
            isPickerPresented = true
        } label: {
            VStack(alignment: .leading, spacing: 2) {
                TileIcon(systemName: "calendar")
                    .symbolEffect(.bounce, value: isPickerPresented)
                    .frame(maxWidth: .infinity, alignment: .trailing)

                Spacer(minLength: 0)

                Text(title)
                    .font(.footnote)
                    .foregroundStyle(.secondary)

                Text(date.map(format) ?? prompt)
                    .font(.headline)
                    .foregroundStyle(date == nil ? .secondary : .primary)
                    .contentTransition(.numericText())

                if let error {
                    Text(error)
                        .font(.caption2)
                        .foregroundStyle(.red)
                }
            }
            .multilineTextAlignment(.leading)
            .padding(15)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
            .glassTile(isInteractive: true)
            .animation(.smooth(duration: 0.25), value: date)
        }
        .buttonStyle(.plain)
        .popover(isPresented: $isPickerPresented) {
            DatePicker(
                title,
                selection: Binding(get: { date ?? latest }, set: { date = $0 }),
                in: ...latest,
                displayedComponents: .date
            )
            #if os(iOS)
            .datePickerStyle(.wheel)
            #else
            .datePickerStyle(.graphical)
            #endif
            .labelsHidden()
            .padding()
            .presentationCompactAdaptation(.popover)
        }
    }
}

#Preview {
    @Previewable @State var date: Date? = .now

    DateTile(title: "Date of birth", date: $date, prompt: "Select date") {
        $0.formatted(date: .abbreviated, time: .omitted)
    }
    .frame(width: 180, height: 160)
}
