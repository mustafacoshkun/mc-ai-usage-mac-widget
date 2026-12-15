/* Division of a limit window into hours or days, counted in units left until the reset. */

import Foundation

struct WindowScale {
    enum Window {
        case session
        case week

        var unitCount: Int {
            switch self {
            case .session: 5
            case .week: 7
            }
        }

        var secondsPerUnit: TimeInterval {
            switch self {
            case .session: 3600
            case .week: 86400
            }
        }
    }

    let window: Window
    /// Share of the window left until the reset, or nil when the reset time is unknown or past.
    let remainingFraction: Double?

    init(window: Window, resetsAt: Date?, now: Date) {
        self.window = window
        remainingFraction = resetsAt.flatMap { resetsAt in
            let remaining = resetsAt.timeIntervalSince(now) / (Double(window.unitCount) * window.secondsPerUnit)
            return remaining > 0 ? min(remaining, 1) : nil
        }
    }

    var innerUnits: Range<Int> { 1..<window.unitCount }

    func fraction(ofUnit unit: Int) -> Double {
        Double(unit) / Double(window.unitCount)
    }
}

extension UsageLimit {
    private var window: WindowScale.Window? {
        if id == "session" { return .session }
        return id.hasPrefix("weekly") ? .week : nil
    }

    func windowScale(at now: Date) -> WindowScale? {
        window.map { WindowScale(window: $0, resetsAt: resetsAt, now: now) }
    }
}
