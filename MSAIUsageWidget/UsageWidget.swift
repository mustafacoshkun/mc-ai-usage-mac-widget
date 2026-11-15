/* Placeholder usage widget until the cache model exists. */

import SwiftUI
import WidgetKit

struct UsageEntry: TimelineEntry {
    let date: Date
}

struct UsageTimelineProvider: TimelineProvider {
    func placeholder(in context: Context) -> UsageEntry {
        UsageEntry(date: .now)
    }

    func getSnapshot(in context: Context, completion: @escaping (UsageEntry) -> Void) {
        completion(UsageEntry(date: .now))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<UsageEntry>) -> Void) {
        completion(Timeline(entries: [UsageEntry(date: .now)], policy: .never))
    }
}

struct UsageWidgetView: View {
    let entry: UsageEntry

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("MS AI Usage")
                .font(.headline)
            Text("Data unavailable")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .containerBackground(.fill.tertiary, for: .widget)
    }
}

struct UsageWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "UsageWidget", provider: UsageTimelineProvider()) { entry in
            UsageWidgetView(entry: entry)
        }
        .configurationDisplayName("MS AI Usage")
        .description("Remaining subscription usage limits.")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
    }
}
