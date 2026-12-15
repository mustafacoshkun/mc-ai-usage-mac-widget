/* Remaining share of a single usage limit with an optional reset countdown. */

import SwiftUI

struct LimitRowView: View {
    let limit: UsageLimit
    let showsResetTime: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            HStack {
                Text(limit.title)
                Spacer()
                Text("\(limit.remainingFraction.formatted(.percent.precision(.fractionLength(0)))) left")
                    .monospacedDigit()
            }
            .font(.caption)
            UsageBarView(
                fraction: limit.remainingFraction,
                level: limit.level,
                scale: limit.windowScale(at: .now)
            )
            if showsResetTime, let resetsAt = limit.resetsAt {
                Text("Resets in \(Text(resetsAt, style: .relative))")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
        }
    }
}
