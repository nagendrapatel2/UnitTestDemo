import SwiftUI

struct RootView: View {
    @EnvironmentObject private var store: BankStore

    var body: some View {
        Group {
            if store.isAuthenticated {
                MainTabView()
                    .transition(.opacity)
            } else {
                LoginView()
                    .transition(.opacity)
            }
        }
        .animation(.easeInOut, value: store.isAuthenticated)
    }
}
