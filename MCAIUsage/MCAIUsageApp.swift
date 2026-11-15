/* Menu bar entry point of the MC AI Usage app. */

import SwiftUI

@main
struct MCAIUsageApp: App {
    @State private var store: UsageStore

    init() {
        let store = UsageStore(providers: [MockUsageProvider()])
        _store = State(initialValue: store)
        Task { await store.refresh() }
    }

    var body: some Scene {
        MenuBarExtra("MC AI Usage", systemImage: "gauge.with.dots.needle.33percent") {
            MenuContentView(store: store)
        }
    }
}
