import SwiftUI

struct LockScreen: View {
    @EnvironmentObject var session: Session
    @State private var didAutoPrompt = false
    @State private var failed = false
    @State private var isAuthenticating = false

    var body: some View {
        ZStack {
            Theme.background
                .ignoresSafeArea()
            VStack(spacing: 16) {
                Spacer()
                LockBrand()
                Spacer()
                if failed {
                    Text("Could not unlock")
                        .font(.footnote)
                        .foregroundStyle(Theme.textSecondary)
                }
                Button {
                    Task { await unlock() }
                } label: {
                    FaceIDButtonLabel()
                }
                .buttonStyle(.plain)

                Button("Try again") {
                    Task { await unlock() }
                }
                .font(.subheadline)
                .tint(Theme.textSecondary)
            }
            .padding(.horizontal, 32)
            .padding(.vertical, Theme.spacing)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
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

private struct LockBrand: View {
    var body: some View {
        VStack(spacing: 20) {
            LumenLogo(size: 64)
            Text("Lumen Bank")
                .font(.title2.weight(.medium))
                .foregroundStyle(Theme.textPrimary)
        }
    }
}

private struct FaceIDButtonLabel: View {
    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: "faceid")
                .font(.body)
                .accessibilityHidden(true)
            Text("Unlock with Face ID")
                .font(.body.weight(.medium))
        }
        .foregroundStyle(Theme.background)
        .frame(maxWidth: .infinity)
        .frame(height: 52)
        .background(Theme.accent, in: Capsule())
        .contentShape(Capsule())
    }
}
