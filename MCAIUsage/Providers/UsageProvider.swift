/* Contract implemented by every usage data source. */

protocol UsageProvider: Sendable {
    var providerID: ProviderID { get }

    func fetchUsage() async throws -> ProviderUsage
}

enum UsageProviderError: Error {
    case notConfigured
    case sessionExpired
    case unavailable

    var status: ProviderStatus {
        switch self {
        case .notConfigured: .notConfigured
        case .sessionExpired: .sessionExpired
        case .unavailable: .unavailable
        }
    }
}
