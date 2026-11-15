/* Service addresses loaded from the git-ignored local configuration file. */

import Foundation

struct AnthropicEndpoints: Decodable, Sendable {
    let baseURL: String
    let organizationsPath: String
    let usagePath: String
    let sessionCookieName: String

    static let organizationPlaceholder = "{organization}"

    static func load(from bundle: Bundle = .main) -> AnthropicEndpoints? {
        guard let url = bundle.url(forResource: "AnthropicEndpoints.local", withExtension: "plist"),
              let data = try? Data(contentsOf: url) else {
            return nil
        }
        return try? PropertyListDecoder().decode(AnthropicEndpoints.self, from: data)
    }

    func organizationsURL() -> URL? {
        URL(string: baseURL + organizationsPath)
    }

    func usageURL(organizationID: String) -> URL? {
        URL(string: baseURL + usagePath.replacing(Self.organizationPlaceholder, with: organizationID))
    }
}
