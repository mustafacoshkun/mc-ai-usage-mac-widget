/* Supplies widget entries from the cached usage snapshot. */

import Foundation
import WidgetKit

struct UsageEntry: TimelineEntry {
    let date: Date
    let snapshot: UsageSnapshot?
}

struct UsageTimelineProvider: TimelineProvider {
    private let fallbackRefreshInterval: TimeInterval = 15 * 60

    func placeholder(in context: Context) -> UsageEntry {
        UsageEntry(date: .now, snapshot: .sample())
    }

    func getSnapshot(in context: Context, completion: @escaping (UsageEntry) -> Void) {
        let cached = UsageCache.load()
        completion(UsageEntry(date: .now, snapshot: context.isPreview ? cached ?? .sample() : cached))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<UsageEntry>) -> Void) {
        let entry = UsageEntry(date: .now, snapshot: UsageCache.load())
        completion(Timeline(entries: [entry], policy: .after(.now.addingTimeInterval(fallbackRefreshInterval))))
    }
}
