/* Reads and writes the usage snapshot as JSON in the App Group container. */

import Foundation

enum UsageCacheError: Error {
    case containerUnavailable
}

enum UsageCache {
    private static let fileName = "usage.json"

    private static var fileURL: URL? {
        AppGroup.containerURL?.appending(path: fileName)
    }

    static func load() -> UsageSnapshot? {
        guard let fileURL, let data = try? Data(contentsOf: fileURL) else {
            return nil
        }
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return try? decoder.decode(UsageSnapshot.self, from: data)
    }

    static func save(_ snapshot: UsageSnapshot) throws {
        guard let fileURL else {
            throw UsageCacheError.containerUnavailable
        }
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        try encoder.encode(snapshot).write(to: fileURL, options: .atomic)
    }
}
