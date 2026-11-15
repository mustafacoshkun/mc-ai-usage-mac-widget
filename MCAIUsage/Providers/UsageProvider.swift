/* Contract implemented by every usage data source. */

protocol UsageProvider: Sendable {
    var providerID: ProviderID { get }

    func fetchUsage() async throws -> ProviderUsage
}
