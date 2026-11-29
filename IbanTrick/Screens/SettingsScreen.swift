import SwiftUI
import AVFoundation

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
                    Toggle("Experimental: capture-button input", isOn: $settings.useCaptureInput)
                    Text("Off = volume-change input (default). The capture-button input may not fire outside camera apps.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }

                InputTestSection(debug: InputDebug.shared)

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
                    Button("Done") {
                        applyIban()
                        dismiss()
                    }
                }
            }
            .onAppear { ibanText = settings.baseIban }
            .onDisappear { applyIban() }
        }
    }

    private func applyIban() {
        let typed = ibanText
        ibanInvalid = IbanBuilder.normalize(typed) == nil
        settings.baseIban = typed
        ibanText = settings.baseIban
    }
}

/// Performer-only rehearsal panel: live view of the volume input. In-memory only.
private struct InputTestSection: View {
    @EnvironmentObject var session: Session
    @EnvironmentObject var settings: SettingsStore
    @ObservedObject var debug: InputDebug
    @State private var currentVolume: String = "?"

    private func refreshVolume() {
        currentVolume = String(format: "%.2f", Double(AVAudioSession.sharedInstance().outputVolume))
    }

    private var inputName: String {
        settings.useCaptureInput ? "Capture-button input" : "Volume-change input (default)"
    }

    private var eventsText: String {
        debug.lastEvents.isEmpty ? "No events yet" : debug.lastEvents.joined(separator: ", ")
    }

    private var digitsText: String {
        let digits: [Int] = session.entry.digits
        var parts: [String] = []
        for index in 0..<settings.digitCount {
            parts.append(index < digits.count ? String(digits[index]) : "–")
        }
        return parts.joined(separator: " ")
    }

    private var howItWorks: String {
        "Press Volume Up once for each count, then press Volume Down once to confirm that digit. Example: Up 4 times then Down enters 4. Down on its own enters 0. After all digits are entered the IBAN changes. Hold Down (capture input only) or press Up 10 times then Down to clear."
    }

    var body: some View {
        Section("Input test") {
            LabeledContent("Active input", value: inputName)
            Toggle("Hide volume pop-up (experimental)", isOn: $settings.hideVolumeHUD)
            Text("Off = the system volume pop-up shows (most reliable). Turn on to hide it; if presses stop registering, turn it off.")
                .font(.footnote)
                .foregroundStyle(.secondary)
            Text("Start with the volume around the middle. Presses at maximum or minimum volume cannot be detected; two warning vibrations when entering Pocket Mode mean the volume is too high or too low.")
                .font(.footnote)
                .foregroundStyle(.secondary)
            LabeledContent("Events", value: String(debug.eventCount))
            LabeledContent("Raw volume changes", value: String(debug.rawVolumeChanges))
            LabeledContent("Last raw volume", value: debug.lastRawVolume)
            LabeledContent("Current system volume", value: currentVolume)
            VStack(alignment: .leading, spacing: 4) {
                Text("Audio / KVO status")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                Text(debug.kvoStatus)
                    .font(.footnote.monospaced())
            }
            Button("Reset counters") { debug.resetCounters() }
            LabeledContent("Last outcome", value: debug.lastOutcome)
            VStack(alignment: .leading, spacing: 4) {
                Text("Last events (newest first)")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                Text(eventsText)
                    .font(.body)
            }
            LabeledContent("Entered digits") {
                Text(digitsText)
                    .font(.body.monospaced())
            }
            Text(howItWorks)
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
        .onAppear { refreshVolume() }
        .onChange(of: debug.rawVolumeChanges) { _, _ in refreshVolume() }
    }
}
