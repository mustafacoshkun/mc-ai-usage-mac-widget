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
                    ProviderSectionView(usage: usage, showsResetTimes: showsResetTimes(for: usage), now: entry.date)
                }
                if family != .systemSmall, family != .systemMedium {
                    Spacer(minLength: 0)
                    updatedLabel(for: snapshot)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .overlay(alignment: .topTrailing) {
                if family == .systemMedium {
                    updatedLabel(for: snapshot)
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

    /// Shares the heading line in the medium widget, where the scale numbers leave no room below the limits.
    private func updatedLabel(for snapshot: UsageSnapshot) -> some View {
        Text("Updated \(Text(snapshot.generatedAt, style: .time))")
            .font(.caption2)
            .foregroundStyle(.tertiary)
    }

    /// Reset lines fit in the medium widget only while there are at most two limits.
    private func showsResetTimes(for usage: ProviderUsage) -> Bool {
        switch family {
        case .systemSmall: false
        case .systemMedium: usage.limits.count <= 2
        default: true
        }
    }

    private func visibleProviders(of snapshot: UsageSnapshot) -> [ProviderUsage] {
        family == .systemSmall ? Array(snapshot.providers.prefix(1)) : snapshot.providers
    }
}
