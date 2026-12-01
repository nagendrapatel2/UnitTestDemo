import SwiftUI

struct MainTabView: View {
    @State private var selection = 0

    var body: some View {
        TabView(selection: $selection) {
            NavigationStack { DashboardView() }
                .tabItem { Label("Home", systemImage: "house.fill") }
                .tag(0)
                .accessibilityIdentifier("tab.home")

            NavigationStack { MoneyOperationsView() }
                .tabItem { Label("Move money", systemImage: "arrow.left.arrow.right") }
                .tag(1)
                .accessibilityIdentifier("tab.money")

            NavigationStack { ActivityView() }
                .tabItem { Label("Activity", systemImage: "list.bullet.rectangle") }
                .tag(2)
                .accessibilityIdentifier("tab.activity")

            NavigationStack { MoreView() }
                .tabItem { Label("More", systemImage: "ellipsis.circle") }
                .tag(3)
                .accessibilityIdentifier("tab.more")
        }
        .accessibilityIdentifier("main.tabView")
    }
}
