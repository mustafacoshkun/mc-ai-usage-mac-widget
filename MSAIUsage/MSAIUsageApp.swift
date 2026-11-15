/* Menu bar entry point of the MS AI Usage app. */

import SwiftUI

@main
struct MSAIUsageApp: App {
    @State private var store: UsageStore

    init() {
        let store = UsageStore(providers: [MockUsageProvider()])
        _store = State(initialValue: store)
        Task { await store.refresh() }
    }

    var body: some Scene {
        MenuBarExtra("MS AI Usage", systemImage: "gauge.with.dots.needle.33percent") {
            MenuContentView(store: store)
        }
    }
}
