import SwiftUI

/// A name at the leading edge and its value at the trailing edge. The value can be selected and copied.
///
/// ```swift
/// DetailRow(title: "Email", value: customer.email, systemImage: "envelope")
/// ```
public struct DetailRow: View {
    private let title: LocalizedStringResource
    private let value: String
    private let systemImage: String?

    /// Creates a row.
    ///
    /// - Parameters:
    ///   - title: The value's name, from your string catalog.
    ///   - value: The formatted value.
    ///   - systemImage: The name of an SF Symbol before the name.
    public init(title: LocalizedStringResource, value: String, systemImage: String? = nil) {
        self.title = title
        self.value = value
        self.systemImage = systemImage
    }

    public var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 12) {
            if let systemImage {
                Label(title, systemImage: systemImage)
            } else {
                Text(title)
            }
            Spacer(minLength: 4)
            SymbolText(value)
                .foregroundStyle(.secondary)
                .monospacedDigit()
                .multilineTextAlignment(.trailing)
                .textSelection(.enabled)
        }
        .accessibilityElement(children: .combine)
    }
}

/// A saved address: its name with an optional note, the street and the city.
///
/// ```swift
/// AddressRow(label: "Home", address: "350 5th Ave", city: "New York", note: "Default")
/// ```
public struct AddressRow: View {
    private let label: String
    private let address: String
    private let city: String
    private let note: String?

    /// Creates a row. Texts are shown as they are.
    ///
    /// - Parameters:
    ///   - label: The address's name.
    ///   - address: The street and the house.
    ///   - city: The city.
    ///   - note: A short note after the name.
    public init(label: String, address: String, city: String, note: String? = nil) {
        self.label = label
        self.address = address
        self.city = city
        self.note = note
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack(spacing: 6) {
                Text(label)
                    .font(.subheadline.weight(.semibold))
                if let note {
                    SymbolText(note)
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
            }
            Text(address)
                .font(.subheadline)
            Text(city)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }
}

#Preview {
    VStack(alignment: .leading, spacing: 12) {
        DetailRow(title: "Email", value: "alex@example.com", systemImage: "envelope")
        DetailRow(title: "Orders", value: "12")
        AddressRow(label: "Home", address: "350 5th Ave", city: "New York", note: "Default")
    }
    .frame(width: 360)
    .padding()
}
