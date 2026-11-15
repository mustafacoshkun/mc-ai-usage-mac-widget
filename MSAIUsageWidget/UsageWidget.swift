/* Widget configuration for MS AI Usage. */

import SwiftUI
import WidgetKit

struct UsageWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "UsageWidget", provider: UsageTimelineProvider()) { entry in
            UsageWidgetView(entry: entry)
        }
        .configurationDisplayName("MS AI Usage")
        .description("Remaining subscription usage limits.")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
    }
}
