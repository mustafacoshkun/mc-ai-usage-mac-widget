/* Decodable shapes of the undocumented usage responses and their mapping to limits. */

import Foundation

struct AnthropicOrganization: Decodable {
    let uuid: String
    let capabilities: [String]?

    /// Team and Enterprise organizations carry the "raven" capability; they win over a personal organization.
    var selectionRank: Int {
        let capabilities = capabilities ?? []
        if capabilities.contains("raven") { return 2 }
        if capabilities.contains("chat") { return 1 }
        return 0
    }
}

struct AnthropicUsageResponse: Decodable {
    struct Window: Decodable {
        let utilization: Double?
        let resetsAt: String?

        enum CodingKeys: String, CodingKey {
            case utilization
            case resetsAt = "resets_at"
        }
    }

    /// One entry of the generic `limits` list, which also carries per-model limits such as Fable.
    struct Limit: Decodable {
        let kind: String
        let percent: Double?
        let percentPrecise: Double?
        let resetsAt: String?
        let scopeName: String?

        enum CodingKeys: String, CodingKey {
            case kind, percent, scope
            case percentPrecise = "percent_precise"
            case resetsAt = "resets_at"
        }

        private struct Named: Decodable {
            let displayName: String?

            enum CodingKeys: String, CodingKey {
                case displayName = "display_name"
            }
        }

        private enum ScopeKeys: String, CodingKey {
            case model, surface
        }

        init(from decoder: Decoder) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)
            kind = try container.decode(String.self, forKey: .kind)
            percent = try? container.decodeIfPresent(Double.self, forKey: .percent)
            percentPrecise = try? container.decodeIfPresent(Double.self, forKey: .percentPrecise)
            resetsAt = try? container.decodeIfPresent(String.self, forKey: .resetsAt)
            let scope = try? container.nestedContainer(keyedBy: ScopeKeys.self, forKey: .scope)
            let model = (try? scope?.decodeIfPresent(Named.self, forKey: .model))?.displayName
            let surface = (try? scope?.decodeIfPresent(Named.self, forKey: .surface))?.displayName
            scopeName = [model, surface].compactMap { $0 }.joined(separator: " · ").nilIfEmpty
        }
    }

    let fiveHour: Window?
    let sevenDay: Window?
    let limitList: [Limit]?

    enum CodingKeys: String, CodingKey {
        case fiveHour = "five_hour"
        case sevenDay = "seven_day"
        case limitList = "limits"
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        fiveHour = try? container.decodeIfPresent(Window.self, forKey: .fiveHour)
        sevenDay = try? container.decodeIfPresent(Window.self, forKey: .sevenDay)
        limitList = try? container.decodeIfPresent([Limit].self, forKey: .limitList)
    }

    func limits() throws -> [UsageLimit] {
        let fromList = (limitList ?? []).compactMap(Self.limit(from:))
        if !fromList.isEmpty { return fromList }
        let fromWindows = [("session", "Session", fiveHour), ("weekly_all", "Weekly", sevenDay)].compactMap { id, title, window in
            window.flatMap { Self.limit(id: id, title: title, percent: $0.utilization, resetsAt: $0.resetsAt) }
        }
        guard !fromWindows.isEmpty else { throw UsageProviderError.unavailable }
        return fromWindows
    }

    private static func limit(from limit: Limit) -> UsageLimit? {
        let title: String
        switch limit.kind {
        case "session": title = "Session"
        case "weekly_all": title = "Weekly"
        default: title = limit.scopeName ?? limit.kind.replacing("_", with: " ").capitalized
        }
        let id = [limit.kind, limit.scopeName].compactMap { $0 }.joined(separator: ":")
        return Self.limit(id: id, title: title, percent: limit.percentPrecise ?? limit.percent, resetsAt: limit.resetsAt)
    }

    private static func limit(id: String, title: String, percent: Double?, resetsAt: String?) -> UsageLimit? {
        guard let percent, percent >= 0 else { return nil }
        return UsageLimit(id: id, title: title, usedFraction: percent / 100, resetsAt: resetsAt.flatMap(date(from:)))
    }

    private static func date(from string: String) -> Date? {
        try? Date(string.replacing(/\.\d+/, with: ""), strategy: .iso8601)
    }
}

private extension String {
    var nilIfEmpty: String? { isEmpty ? nil : self }
}
