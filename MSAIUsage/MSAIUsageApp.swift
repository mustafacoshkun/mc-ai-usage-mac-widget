/* Menu bar entry point of the MS AI Usage app. */

import SwiftUI

@main
struct MSAIUsageApp: App {
    var body: some Scene {
        MenuBarExtra("MS AI Usage", systemImage: "gauge.with.dots.needle.33percent") {
            Button("Quit") {
                NSApplication.shared.terminate(nil)
            }
            .keyboardShortcut("q")
        }
    }
}
