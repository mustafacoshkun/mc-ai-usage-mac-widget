/* Collects usage from all providers on a fixed interval, caches it and reloads the widgets. */

import Foundation
import Observation
import WidgetKit

@MainActor
@Observable
final class UsageStore {
    private(set) var snapshot: UsageSnapshot?
    private(set) var cacheWriteFailed = false
    private(set) var hasSessionKey: Bool
    private(set) var organizationID: String

    private let providers: [any UsageProvider]
    private let sessionCredential: KeychainItem
    private var refreshTask: Task<Void, Never>?

    private static let refreshInterval: Duration = .seconds(180)

    init(providers: [any UsageProvider], sessionCredential: KeychainItem) {
        self.providers = providers
        self.sessionCredential = sessionCredential
        hasSessionKey = (try? sessionCredential.read()) != nil
        organizationID = UserDefaults.standard.string(forKey: AnthropicUsageProvider.organizationIDDefaultsKey) ?? ""
        snapshot = UsageCache.load()
    }

    func startAutoRefresh() {
        guard refreshTask == nil else { return }
        refreshTask = Task { [weak self] in
            while !Task.isCancelled {
                await self?.refresh()
                try? await Task.sleep(for: Self.refreshInterval)
            }
        }
    }

    func refresh() async {
        var results: [ProviderUsage] = []
        for provider in providers {
            results.append(await usage(from: provider))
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

    func saveSessionKey(_ value: String) async throws {
        try sessionCredential.save(value)
        hasSessionKey = true
        await refresh()
    }

    func removeSessionKey() async throws {
        try sessionCredential.delete()
        hasSessionKey = false
        await refresh()
    }

    func setOrganizationID(_ value: String) async {
        if value.isEmpty {
            UserDefaults.standard.removeObject(forKey: AnthropicUsageProvider.organizationIDDefaultsKey)
        } else {
            UserDefaults.standard.set(value, forKey: AnthropicUsageProvider.organizationIDDefaultsKey)
        }
        organizationID = value
        await refresh()
    }

    private func usage(from provider: any UsageProvider) async -> ProviderUsage {
        do {
            return try await provider.fetchUsage()
        } catch let error as UsageProviderError {
            return .withoutData(provider.providerID, status: error.status, at: .now)
        } catch {
            return .withoutData(provider.providerID, status: .unavailable, at: .now)
        }
    }
}
