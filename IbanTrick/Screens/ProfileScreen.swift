import SwiftUI

/// Inert profile. No sign-out, no real settings.
struct ProfileScreen: View {
    @EnvironmentObject var session: Session
    @EnvironmentObject var settings: SettingsStore
    @State private var showDemoAlert = false

    private let account: [MenuItem] = [
        MenuItem(title: "Personal details", symbol: "person.text.rectangle"),
        MenuItem(title: "Security", symbol: "lock.shield", subtitle: "Face ID on"),
        MenuItem(title: "Notifications", symbol: "bell.badge"),
        MenuItem(title: "Appearance", symbol: "circle.lefthalf.filled", subtitle: "Dark"),
    ]

    private let support: [MenuItem] = [
        MenuItem(title: "Help & support", symbol: "questionmark.bubble"),
        MenuItem(title: "Legal", symbol: "doc.text"),
    ]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 26) {
                    ProfileHeader(name: settings.stageName)
                    MenuGroup(items: account) { _ in
                        showDemoAlert = true
                    }
                    MenuGroup(items: support) { _ in
                        showDemoAlert = true
                    }
                    Text("Lumen Bank 4.12.0")
                        .font(.footnote)
                        .foregroundStyle(Theme.textTertiary)
                }
                .padding(Theme.spacing)
            }
            .background(Theme.background.ignoresSafeArea())
            .navigationTitle("Profile")
            .demoAlert(isPresented: $showDemoAlert)
        }
    }
}

private struct ProfileHeader: View {
    let name: String

    var body: some View {
        VStack(spacing: 10) {
            InitialsAvatar(name: name, size: 88)
            Text(name)
                .font(.title2.weight(.bold))
                .foregroundStyle(Theme.textPrimary)
            Text(DemoData.customerSince)
                .font(.subheadline)
                .foregroundStyle(Theme.textSecondary)
            Pill(text: DemoData.plan, symbol: "sparkles")
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8)
    }
}
