/* Root widget view that adapts the cached usage to the widget family. */

import SwiftUI
import WidgetKit

struct UsageWidgetView: View {
    @Environment(\.widgetFamily) private var family

    let entry: UsageEntry

    var body: some View {
        content
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .containerBackground(.fill.tertiary, for: .widget)
    }

    @ViewBuilder
    private var content: some View {
        if let snapshot = entry.snapshot, !snapshot.providers.isEmpty {
            VStack(alignment: .leading, spacing: 12) {
                ForEach(visibleProviders(of: snapshot)) { usage in
                    ProviderSectionView(usage: usage, showsResetTimes: family != .systemSmall)
                }
                if family != .systemSmall {
                    Spacer(minLength: 0)
                    Text("Updated \(Text(snapshot.generatedAt, style: .time))")
                        .font(.caption2)
                        .foregroundStyle(.tertiary)
                }
            }
        } else {
            VStack(alignment: .leading, spacing: 4) {
                Text("MC AI Usage")
                    .font(.headline)
                Text("Data unavailable")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
    }

    private func visibleProviders(of snapshot: UsageSnapshot) -> [ProviderUsage] {
        family == .systemSmall ? Array(snapshot.providers.prefix(1)) : snapshot.providers
    }
}

#Preview("Small", as: .systemSmall) {
    UsageWidget()
} timeline: {
    UsageEntry(date: .now, snapshot: .sample())
    UsageEntry(date: .now, snapshot: .unavailable())
    UsageEntry(date: .now, snapshot: nil)
}

#Preview("Medium", as: .systemMedium) {
    UsageWidget()
} timeline: {
    UsageEntry(date: .now, snapshot: .sample())
    UsageEntry(date: .now, snapshot: .unavailable())
}

#Preview("Large", as: .systemLarge) {
    UsageWidget()
} timeline: {
    UsageEntry(date: .now, snapshot: .sample())
    UsageEntry(date: .now, snapshot: .unavailable())
}
