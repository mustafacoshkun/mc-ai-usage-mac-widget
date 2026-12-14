/* Sample data for widget placeholders and the mock provider. */

import Foundation

extension ProviderUsage {
    static func sampleAnthropic(at date: Date = .now) -> ProviderUsage {
        ProviderUsage(
            providerID: .anthropic,
            status: .available,
            limits: [
                UsageLimit(id: "session", title: "Session", usedFraction: 0.42, resetsAt: date.addingTimeInterval(2 * 3600 + 18 * 60)),
                UsageLimit(id: "weekly_all", title: "Weekly", usedFraction: 0.18, resetsAt: date.addingTimeInterval(4 * 86400 + 3 * 3600)),
                UsageLimit(id: "weekly_scoped:Fable", title: "Fable", usedFraction: 0.07, resetsAt: date.addingTimeInterval(4 * 86400 + 3 * 3600))
            ],
            updatedAt: date
        )
    }
}

extension UsageSnapshot {
    static func sample(at date: Date = .now) -> UsageSnapshot {
        UsageSnapshot(generatedAt: date, providers: [.sampleAnthropic(at: date)])
    }
}
