import SwiftUI

@main
struct TelecastBankDemoApp: App {
    @StateObject private var store = BankStore()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(store)
        }
    }
}
