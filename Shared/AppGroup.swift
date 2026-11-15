/* App Group shared by the app and the widget extension. */

import Foundation

enum AppGroup {
    static let identifier = "J8WXGTF8GR.com.mustafacoshkun.MSAIUsage"

    static var containerURL: URL? {
        FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: identifier)
    }
}
