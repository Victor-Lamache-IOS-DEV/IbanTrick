import SwiftUI

struct HomeScreen: View {
    @EnvironmentObject var session: Session
    @EnvironmentObject var settings: SettingsStore
    @State private var showSettings = false
    @State private var showDemoAlert = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 28) {
                    HomeHeader(showSettings: $showSettings)
                    HomeBalanceCard()
                    HomeQuickActions(showDemoAlert: $showDemoAlert)
                    HomeCardsStrip(showDemoAlert: $showDemoAlert)
                    WeeklySpendCard()
                    SavingsPotsSection()
                    RecentActivitySection()
                }
                .padding(.horizontal, Theme.spacing)
                .padding(.top, 8)
                .padding(.bottom, 32)
            }
            .background(Theme.background.ignoresSafeArea())
            .toolbar(.hidden, for: .navigationBar)
            .demoAlert(isPresented: $showDemoAlert)
        }
        .sheet(isPresented: $showSettings) {
            SettingsScreen()
        }
    }
}
