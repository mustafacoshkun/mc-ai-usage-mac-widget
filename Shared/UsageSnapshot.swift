/* Cached usage model shared by the app and the widget. */

import Foundation

enum ProviderID: String, Codable, Sendable {
    case anthropic

    var displayName: String {
        switch self {
        case .anthropic: "Anthropic"
        }
    }
}

struct UsageLimit: Codable, Sendable, Equatable, Identifiable {
    /// Stable key of the limit, such as "session" or "weekly_scoped:Fable".
    let id: String
    let title: String
    let usedFraction: Double
    let resetsAt: Date?

    var remainingFraction: Double {
        min(max(1 - usedFraction, 0), 1)
    }
}

enum ProviderStatus: String, Codable, Sendable {
    case available
    case unavailable
    case notConfigured
    case sessionExpired

    var message: String? {
        switch self {
        case .available: nil
        case .unavailable: "Data unavailable"
        case .notConfigured: "Not signed in"
        case .sessionExpired: "Session expired"
        }
    }
}

struct ProviderUsage: Codable, Sendable, Equatable, Identifiable {
    let providerID: ProviderID
    let status: ProviderStatus
    let limits: [UsageLimit]
    let updatedAt: Date

    var id: ProviderID { providerID }

    static func withoutData(_ providerID: ProviderID, status: ProviderStatus, at date: Date) -> ProviderUsage {
        ProviderUsage(providerID: providerID, status: status, limits: [], updatedAt: date)
    }
}

struct UsageSnapshot: Codable, Sendable, Equatable {
    let generatedAt: Date
    let providers: [ProviderUsage]
}
