import SwiftUI

struct LockScreen: View {
    @EnvironmentObject var session: Session
    @State private var didAutoPrompt = false
    @State private var failed = false
    @State private var isAuthenticating = false

    var body: some View {
        ZStack {
            LockBackground()
            VStack(spacing: Theme.spacing) {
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
                .tint(Theme.accent)
            }
            .padding(Theme.spacing)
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
        VStack(spacing: 18) {
            LumenLogo(size: 96)
            VStack(spacing: 6) {
                Text("Lumen Bank")
                    .font(.largeTitle.weight(.bold))
                    .foregroundStyle(Theme.textPrimary)
                Text("Banking, brightly.")
                    .font(.title3)
                    .foregroundStyle(Theme.textSecondary)
            }
        }
    }
}

private struct FaceIDButtonLabel: View {
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: "faceid")
                .font(.system(size: 34, weight: .regular))
                .foregroundStyle(Theme.accent)
                .frame(width: 76, height: 76)
                .background(Theme.card, in: Circle())
                .overlay(Circle().strokeBorder(Theme.accent.opacity(0.4), lineWidth: 1))
                .accessibilityHidden(true)
            Text("Unlock with Face ID")
                .font(.headline)
                .foregroundStyle(Theme.textPrimary)
        }
        .padding(.vertical, 8)
        .contentShape(Rectangle())
    }
}
