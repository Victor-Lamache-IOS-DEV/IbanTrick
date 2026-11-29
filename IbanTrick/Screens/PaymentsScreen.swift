import SwiftUI

/// Inert payments hub. Every tap shows the demo alert; nothing collects or sends money.
struct PaymentsScreen: View {
    @EnvironmentObject var session: Session
    @EnvironmentObject var settings: SettingsStore
    @State private var showDemoAlert = false

    private let primary: [MenuItem] = [
        MenuItem(title: "Send money", symbol: "paperplane", subtitle: "To a contact or an IBAN"),
        MenuItem(title: "Request money", symbol: "arrow.down.left", subtitle: "From a friend or contact"),
    ]

    private let recurring: [MenuItem] = [
        MenuItem(title: "Scheduled payments", symbol: "calendar", subtitle: "None scheduled"),
        MenuItem(title: "Direct debits", symbol: "arrow.triangle.2.circlepath", subtitle: "2 active"),
        MenuItem(title: "Standing orders", symbol: "repeat", subtitle: "1 active"),
    ]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 26) {
                    RecentPayeesStrip {
                        showDemoAlert = true
                    }
                    MenuGroup(items: primary) { _ in
                        showDemoAlert = true
                    }
                    VStack(alignment: .leading, spacing: 12) {
                        SectionHeader("Recurring")
                        MenuGroup(items: recurring) { _ in
                            showDemoAlert = true
                        }
                    }
                }
                .padding(Theme.spacing)
            }
            .background(Theme.background.ignoresSafeArea())
            .navigationTitle("Payments")
            .demoAlert(isPresented: $showDemoAlert)
        }
    }
}

private struct RecentPayeesStrip: View {
    let onTap: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader("Recent payees")
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(alignment: .top, spacing: 18) {
                    ForEach(DemoData.payees, id: \.self) { name in
                        Button(action: onTap) {
                            PayeeBubble(name: name)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, Theme.spacing)
            }
            .padding(.horizontal, -Theme.spacing)
        }
    }
}

private struct PayeeBubble: View {
    let name: String

    private var firstName: String {
        if let first = name.split(separator: " ").first {
            return String(first)
        }
        return name
    }

    var body: some View {
        VStack(spacing: 8) {
            InitialsAvatar(name: name, size: 56, tint: Theme.textPrimary)
            Text(firstName)
                .font(.caption.weight(.medium))
                .foregroundStyle(Theme.textPrimary)
                .lineLimit(1)
        }
        .frame(width: 64)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(name)
    }
}
