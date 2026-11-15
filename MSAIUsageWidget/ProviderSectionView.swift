/* One provider block with its limits or an unavailable notice. */

import SwiftUI

struct ProviderSectionView: View {
    let usage: ProviderUsage
    let showsResetTimes: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(usage.providerID.displayName)
                .font(.headline)
            switch usage.status {
            case .available:
                ForEach(usage.limits) { limit in
                    LimitRowView(limit: limit, showsResetTime: showsResetTimes)
                }
            case .unavailable:
                Text("Data unavailable")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
    }
}
