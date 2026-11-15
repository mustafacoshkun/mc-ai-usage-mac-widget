/* Horizontal bar whose filled part stays distinct from the track in every widget rendering mode. */

import SwiftUI
import WidgetKit

struct UsageBarView: View {
    let fraction: Double
    let level: UsageLevel

    var body: some View {
        Capsule()
            .fill(.tertiary)
            .overlay(alignment: .leading) {
                GeometryReader { proxy in
                    Capsule()
                        .fill(level.color)
                        .frame(width: proxy.size.width * min(max(fraction, 0), 1))
                        .widgetAccentable()
                }
            }
            .frame(height: 6)
    }
}
