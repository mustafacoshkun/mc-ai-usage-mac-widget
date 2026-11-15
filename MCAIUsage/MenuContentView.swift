/* Minimal menu bar menu until the full menu UI is built. */

import SwiftUI

struct MenuContentView: View {
    let store: UsageStore

    var body: some View {
        if let snapshot = store.snapshot {
            ForEach(snapshot.providers) { usage in
                if let message = usage.status.message {
                    Text("\(usage.providerID.displayName): \(message)")
                }
            }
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
        SettingsLink {
            Text("Settings…")
        }
        .keyboardShortcut(",")
        Divider()
        Button("Quit") {
            NSApplication.shared.terminate(nil)
        }
        .keyboardShortcut("q")
    }
}
