import SwiftUI

struct SettingsScreen: View {
    @EnvironmentObject var session: Session
    @EnvironmentObject var settings: SettingsStore
    @Environment(\.dismiss) private var dismiss

    @State private var ibanText = ""
    @State private var ibanInvalid = false

    var body: some View {
        NavigationStack {
            Form {
                Section("Profile") {
                    TextField("Stage name", text: $settings.stageName)
                    TextField("Balance", value: $settings.balance, format: .number)
                        .keyboardType(.numbersAndPunctuation)
                }

                Section("IBAN") {
                    TextField("Base IBAN", text: $ibanText)
                        .font(Theme.mono(.body))
                        .textInputAutocapitalization(.characters)
                        .autocorrectionDisabled()
                        .onSubmit(applyIban)
                    Button("Apply IBAN", action: applyIban)
                    if ibanInvalid {
                        Text("Invalid IBAN, default restored.")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }
                    Stepper("Secret digits: \(settings.digitCount)",
                            value: $settings.digitCount, in: 2...6)
                }

                Section("Transactions") {
                    ForEach($settings.transactions) { $tx in
                        VStack(alignment: .leading) {
                            TextField("Merchant", text: $tx.merchant)
                            DatePicker("Date", selection: $tx.date, displayedComponents: .date)
                            TextField("Amount", value: $tx.amount, format: .number)
                                .keyboardType(.numbersAndPunctuation)
                        }
                    }
                    .onDelete { settings.transactions.remove(atOffsets: $0) }
                    Button("Add transaction") {
                        settings.transactions.append(
                            Transaction(id: UUID(), merchant: "New", date: Date(), amount: 0)
                        )
                    }
                }

                Section("Behaviour") {
                    Toggle("Haptics", isOn: $settings.hapticsOn)
                    Toggle("Fallback input (capture events)", isOn: $settings.useCaptureInput)
                }

                Section {
                    Button("Clear secret") { _ = session.handle(.holdDown) }
                    Button("Enter Pocket Mode") {
                        session.isPocketMode = true
                        dismiss()
                    }
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
            .onAppear { ibanText = settings.baseIban }
        }
    }

    private func applyIban() {
        let typed = ibanText
        ibanInvalid = IbanBuilder.normalize(typed) == nil
        settings.baseIban = typed
        ibanText = settings.baseIban
    }
}
