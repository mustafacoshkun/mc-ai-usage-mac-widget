/* Widget configuration for MC AI Usage. */

import SwiftUI
import WidgetKit

struct UsageWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "UsageWidget", provider: UsageTimelineProvider()) { entry in
            UsageWidgetView(entry: entry)
        }
        .configurationDisplayName("MC AI Usage")
        .description("Remaining subscription usage limits.")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
    }
}
