import SwiftUI

struct SylvaxPrefsRegistry {
    static let shared = SylvaxPrefsRegistry()

    @AppStorage("APP_STRUCT_TEXT") var text = ""
    @AppStorage("FIRST_LAUNCH") var isFirstLaunch = true
}
