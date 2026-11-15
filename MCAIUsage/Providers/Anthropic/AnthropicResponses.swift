/* Decodable shapes of the undocumented usage responses and their mapping to limits. */

import Foundation

struct AnthropicOrganization: Decodable {
    let uuid: String
    let capabilities: [String]?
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

    let fiveHour: Window?
    let sevenDay: Window?

    enum CodingKeys: String, CodingKey {
        case fiveHour = "five_hour"
        case sevenDay = "seven_day"
    }

    func limits() throws -> [UsageLimit] {
        let limits = try [(LimitKind.session, fiveHour), (LimitKind.weekly, sevenDay)].compactMap { kind, window in
            try window.map { try Self.limit(kind: kind, window: $0) }
        }
        guard !limits.isEmpty else { throw UsageProviderError.unavailable }
        return limits
    }

    private static func limit(kind: LimitKind, window: Window) throws -> UsageLimit {
        guard let utilization = window.utilization, utilization >= 0 else {
            throw UsageProviderError.unavailable
        }
        return UsageLimit(kind: kind, usedFraction: utilization / 100, resetsAt: window.resetsAt.flatMap(date(from:)))
    }

    private static func date(from string: String) -> Date? {
        try? Date(string.replacing(/\.\d+/, with: ""), strategy: .iso8601)
    }
}
