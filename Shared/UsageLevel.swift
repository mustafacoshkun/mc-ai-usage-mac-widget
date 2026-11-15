/* Threshold level of a limit derived from its remaining share. */

import SwiftUI

enum UsageLevel {
    case normal
    case warning
    case critical

    init(remainingFraction: Double) {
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
    var level: UsageLevel {
        UsageLevel(remainingFraction: remainingFraction)
    }
}
