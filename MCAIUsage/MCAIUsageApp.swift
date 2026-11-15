/* Menu bar entry point of the MC AI Usage app. */

import SwiftUI

@main
struct MCAIUsageApp: App {
    @State private var store: UsageStore

    init() {
        let credential = KeychainItem.anthropicSession
        let provider = AnthropicUsageProvider(endpoints: AnthropicEndpoints.load(), credential: credential)
        let store = UsageStore(providers: [provider], sessionCredential: credential)
        _store = State(initialValue: store)
        store.startAutoRefresh()
    }

    var body: some Scene {
        MenuBarExtra("MC AI Usage", systemImage: "gauge.with.dots.needle.33percent") {
            MenuContentView(store: store)
        }
        .menuBarExtraStyle(.window)
        Settings {
            SettingsView(store: store)
        }
    }
}
