/* Minimal menu bar menu until the full menu UI is built. */

import SwiftUI

struct MenuContentView: View {
    let store: UsageStore

    var body: some View {
        if let snapshot = store.snapshot {
            Text("Updated \(snapshot.generatedAt.formatted(date: .omitted, time: .shortened))")
        } else {
            Text("No data yet")
        }
        if store.cacheWriteFailed {
            Text("Cache unavailable")
        }
        Button("Refresh") {
            Task { await store.refresh() }
        }
        .keyboardShortcut("r")
        Divider()
        Button("Quit") {
            NSApplication.shared.terminate(nil)
        }
        .keyboardShortcut("q")
    }
}
