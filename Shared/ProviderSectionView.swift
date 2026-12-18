/* One provider block with its limits or a status notice. */

import SwiftUI

struct ProviderSectionView: View {
    let usage: ProviderUsage
    let showsResetTimes: Bool
    let now: Date

    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(usage.providerID.displayName)
                .font(.headline)
            if let message = usage.status.message {
                Text(message)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            } else {
                ForEach(usage.limits) { limit in
                    LimitRowView(limit: limit, showsResetTime: showsResetTimes, now: now)
                }
            }
        }
    }
}
