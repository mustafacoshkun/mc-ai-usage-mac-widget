/* Reads Anthropic subscription limits from the web app's undocumented usage endpoint. */

import Foundation

struct AnthropicUsageProvider: UsageProvider {
    let providerID: ProviderID = .anthropic
    let endpoints: AnthropicEndpoints?
    let credential: KeychainItem

    private static let urlSession: URLSession = {
        let configuration = URLSessionConfiguration.ephemeral
        configuration.httpCookieStorage = nil
        configuration.httpShouldSetCookies = false
        configuration.urlCache = nil
        configuration.timeoutIntervalForRequest = 20
        return URLSession(configuration: configuration)
    }()

    func fetchUsage() async throws -> ProviderUsage {
        guard let endpoints else { throw UsageProviderError.unavailable }
        guard let sessionKey = try credential.read(), !sessionKey.isEmpty else {
            throw UsageProviderError.notConfigured
        }
        let cookie = "\(endpoints.sessionCookieName)=\(sessionKey)"
        let organizations: [AnthropicOrganization] = try await get(endpoints.organizationsURL(), cookie: cookie)
        guard let organization = organizations.first(where: { $0.capabilities?.contains("chat") == true }) ?? organizations.first else {
            throw UsageProviderError.unavailable
        }
        let usage: AnthropicUsageResponse = try await get(endpoints.usageURL(organizationID: organization.uuid), cookie: cookie)
        return ProviderUsage(providerID: providerID, status: .available, limits: try usage.limits(), updatedAt: .now)
    }

    private func get<Response: Decodable>(_ url: URL?, cookie: String) async throws -> Response {
        guard let url else { throw UsageProviderError.unavailable }
        var request = URLRequest(url: url)
        request.setValue(cookie, forHTTPHeaderField: "Cookie")
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        let (data, response) = try await Self.urlSession.data(for: request)
        guard let http = response as? HTTPURLResponse else { throw UsageProviderError.unavailable }
        switch http.statusCode {
        case 200..<300:
            return try JSONDecoder().decode(Response.self, from: data)
        case 401:
            throw UsageProviderError.sessionExpired
        case 403 where http.mimeType == "application/json":
            throw UsageProviderError.sessionExpired
        default:
            throw UsageProviderError.unavailable
        }
    }
}
