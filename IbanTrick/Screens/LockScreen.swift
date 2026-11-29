import SwiftUI

struct LockScreen: View {
    @EnvironmentObject var session: Session
    @State private var didAutoPrompt = false
    @State private var failed = false
    @State private var isAuthenticating = false

    var body: some View {
        VStack(spacing: Theme.spacing) {
            Spacer()
            LumenLogo(size: 96)
            Text("Lumen Bank")
                .font(.largeTitle.weight(.semibold))
                .foregroundStyle(Theme.textPrimary)
            Spacer()
            if failed {
                Text("Could not unlock")
                    .font(.footnote)
                    .foregroundStyle(Theme.textSecondary)
            }
            Button {
                Task { await unlock() }
            } label: {
                Text("Unlock with Face ID")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
            }
            .buttonStyle(.borderedProminent)
            .tint(Theme.accent)
            .foregroundStyle(Theme.background)

            Button("Try again") {
                Task { await unlock() }
            }
            .font(.subheadline)
            .tint(Theme.accent)
        }
        .padding(Theme.spacing)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Theme.background.ignoresSafeArea())
        .task {
            guard !didAutoPrompt else { return }
            didAutoPrompt = true
            await unlock()
        }
    }

    private func unlock() async {
        guard !isAuthenticating else { return }
        isAuthenticating = true
        defer { isAuthenticating = false }
        let ok = await Authenticator.authenticate()
        if ok {
            session.isUnlocked = true
        } else {
            failed = true
        }
    }
}
