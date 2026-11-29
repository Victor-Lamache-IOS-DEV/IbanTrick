import SwiftUI

/// Main app shell after unlock. Each tab owns its own NavigationStack.
struct MainTabView: View {
    @EnvironmentObject var session: Session
    @EnvironmentObject var settings: SettingsStore

    var body: some View {
        TabView {
            Tab("Home", systemImage: "house.fill") {
                HomeScreen()
            }
            Tab("Cards", systemImage: "creditcard.fill") {
                CardsScreen()
            }
            Tab("Payments", systemImage: "arrow.left.arrow.right") {
                PaymentsScreen()
            }
            Tab("Insights", systemImage: "chart.pie.fill") {
                InsightsScreen()
            }
            Tab("Profile", systemImage: "person.crop.circle.fill") {
                ProfileScreen()
            }
        }
        .tint(Theme.accent)
    }
}
