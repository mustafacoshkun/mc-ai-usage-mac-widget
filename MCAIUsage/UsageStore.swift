/* Collects usage from all providers, caches it and reloads the widgets. */

import Foundation
import Observation
import WidgetKit

@MainActor
@Observable
final class UsageStore {
    private(set) var snapshot: UsageSnapshot?
    private(set) var cacheWriteFailed = false

    private let providers: [any UsageProvider]

    init(providers: [any UsageProvider]) {
        self.providers = providers
        snapshot = UsageCache.load()
    }

    func refresh() async {
        var results: [ProviderUsage] = []
        for provider in providers {
            do {
                results.append(try await provider.fetchUsage())
            } catch {
                results.append(.unavailable(provider.providerID, at: .now))
            }
        }
        let snapshot = UsageSnapshot(generatedAt: .now, providers: results)
        self.snapshot = snapshot
        do {
            try UsageCache.save(snapshot)
            cacheWriteFailed = false
            WidgetCenter.shared.reloadAllTimelines()
        } catch {
            cacheWriteFailed = true
        }
    }
}
