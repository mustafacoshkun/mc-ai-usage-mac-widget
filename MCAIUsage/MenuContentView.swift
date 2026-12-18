/* Menu bar panel showing every provider's limits with the app controls. */

import SwiftUI

struct MenuContentView: View {
    let store: UsageStore

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            if let snapshot = store.snapshot {
                TimelineView(.everyMinute) { context in
                    VStack(alignment: .leading, spacing: 12) {
                        ForEach(snapshot.providers) { usage in
                            ProviderSectionView(usage: usage, showsResetTimes: true, now: context.date)
                        }
                    }
                }
                Text("Updated \(Text(snapshot.generatedAt, style: .time))")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            } else {
                Text("No data yet")
                    .foregroundStyle(.secondary)
            }
            if store.cacheWriteFailed {
                Text("Cache unavailable")
                    .font(.caption)
                    .foregroundStyle(.red)
            }
            Divider()
            HStack {
                Button("Refresh") {
                    Task { await store.refresh() }
                }
                .keyboardShortcut("r")
                SettingsLink {
                    Text("Settings…")
                }
                .keyboardShortcut(",")
                Spacer()
                Button("Quit") {
                    NSApplication.shared.terminate(nil)
                }
                .keyboardShortcut("q")
            }
        }
        .padding()
        .frame(width: 280)
    }
}
