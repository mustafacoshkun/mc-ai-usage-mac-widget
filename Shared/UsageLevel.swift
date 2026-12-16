/* Level of a limit derived from its remaining share and the time left until its reset. */

import SwiftUI

enum UsageLevel {
    case normal
    case warning
    case critical

    init(remainingFraction: Double, remainingTimeFraction: Double?) {
        if let remainingTimeFraction, remainingFraction < remainingTimeFraction {
            self = .critical
            return
        }
        switch remainingFraction {
        case ..<0.10: self = .critical
        case ...0.25: self = .warning
        default: self = .normal
        }
    }

    var color: Color {
        switch self {
        case .normal: .green
        case .warning: .orange
        case .critical: .red
        }
    }
}

extension UsageLimit {
    func level(on scale: WindowScale?) -> UsageLevel {
        UsageLevel(remainingFraction: remainingFraction, remainingTimeFraction: scale?.remainingFraction)
    }
}
