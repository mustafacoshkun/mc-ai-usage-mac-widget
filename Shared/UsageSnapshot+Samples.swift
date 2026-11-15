/* Sample data for previews, widget placeholders and the mock provider. */

import Foundation

extension ProviderUsage {
    static func sampleAnthropic(at date: Date = .now) -> ProviderUsage {
        ProviderUsage(
            providerID: .anthropic,
            status: .available,
            limits: [
                UsageLimit(kind: .session, usedFraction: 0.42, resetsAt: date.addingTimeInterval(2 * 3600 + 18 * 60)),
                UsageLimit(kind: .weekly, usedFraction: 0.18, resetsAt: date.addingTimeInterval(4 * 86400 + 3 * 3600))
            ],
            updatedAt: date
        )
    }
}

extension UsageSnapshot {
    static func sample(at date: Date = .now) -> UsageSnapshot {
        UsageSnapshot(generatedAt: date, providers: [.sampleAnthropic(at: date)])
    }

    static func unavailable(at date: Date = .now) -> UsageSnapshot {
        UsageSnapshot(generatedAt: date, providers: [.unavailable(.anthropic, at: date)])
    }
}
