import SwiftUI

/// An order in one line: a colored stripe, the customer, the amount and the status.
///
/// ```swift
/// OrderMiniRow(title: "Alex Morgan", detail: "RA-7K2M9Q · Dec 23", amount: "$129", status: "New", tint: .purple)
/// ```
public struct OrderMiniRow: View {
    private let title: String
    private let detail: String
    private let amount: String
    private let status: String
    private let tint: Color
    private let messageHelp: String
    private let onMessage: (() -> Void)?

    /// Creates a row. Texts are shown as they are.
    ///
    /// - Parameters:
    ///   - title: The customer's name.
    ///   - detail: The order's number and date.
    ///   - amount: The formatted total.
    ///   - status: The status's name.
    ///   - tint: The status's color.
    ///   - messageHelp: The tooltip of the message button.
    ///   - onMessage: Runs on a tap on the message button. There is no button when it is `nil`.
    public init(
        title: String,
        detail: String,
        amount: String,
        status: String,
        tint: Color,
        messageHelp: String = "",
        onMessage: (() -> Void)? = nil
    ) {
        self.title = title
        self.detail = detail
        self.amount = amount
        self.status = status
        self.tint = tint
        self.messageHelp = messageHelp
        self.onMessage = onMessage
    }

    public var body: some View {
        HStack(spacing: 10) {
            RoundedRectangle(cornerRadius: 1.5)
                .fill(tint)
                .frame(width: 3, height: 30)

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .lineLimit(1)
                SymbolText(detail)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }

            Spacer(minLength: 4)

            if let onMessage {
                Button(action: onMessage) {
                    Image(systemName: "message")
                }
                .buttonStyle(.borderless)
                .help(messageHelp)
            }

            SymbolText(amount)
                .font(.callout)
                .monospacedDigit()

            Badge(status)
                .tint(tint)
                .controlSize(.small)
        }
    }
}

#Preview {
    VStack(spacing: 8) {
        OrderMiniRow(title: "Alex Morgan", detail: "RA-7K2M9Q · Dec 23", amount: "$129", status: "New", tint: .purple, onMessage: {})
        OrderMiniRow(title: "Emma Reyes", detail: "RA-E9HQ4D · Dec 22", amount: "$59", status: "Ready", tint: .orange)
    }
    .frame(width: 420)
    .padding()
}
