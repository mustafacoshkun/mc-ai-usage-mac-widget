/* Provider that returns fixed sample data without any network access. */

import Foundation

struct MockUsageProvider: UsageProvider {
    let providerID: ProviderID = .anthropic

    func fetchUsage() async throws -> ProviderUsage {
        .sampleAnthropic(at: .now)
    }
}
