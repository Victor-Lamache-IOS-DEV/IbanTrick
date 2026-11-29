import SwiftUI

struct AccountDetailsScreen: View {
    @EnvironmentObject var session: Session
    @EnvironmentObject var settings: SettingsStore
    @State private var revealed = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.spacing) {
                field("Account holder") {
                    Text(settings.stageName)
                        .font(.title3)
                        .foregroundStyle(Theme.textPrimary)
                }
                field("IBAN") {
                    Text(session.displayIban)
                        .font(Theme.mono(.title2, weight: .semibold))
                        .minimumScaleFactor(0.5)
                        .lineLimit(2)
                        .foregroundStyle(Theme.textPrimary)
                }
                field("BIC") {
                    Text("LUMNXX00")
                        .font(Theme.mono(.title3))
                        .foregroundStyle(Theme.textPrimary)
                }
            }
            .padding(Theme.spacing)
            .opacity(revealed ? 1 : 0)
            .scaleEffect(revealed ? 1 : 0.96)
        }
        .background(Theme.background.ignoresSafeArea())
        .navigationTitle("Account details")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            withAnimation(.easeOut(duration: 0.5)) { revealed = true }
        }
    }

    private func field<Content: View>(_ title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.subheadline)
                .foregroundStyle(Theme.textSecondary)
            content()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .lumenCard()
    }
}
