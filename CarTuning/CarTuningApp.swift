import SwiftUI

@main
struct CamberAtelierApplication: App {
    @StateObject private var garage = AlloyGarageStore()
    @StateObject private var timing = FoundryTimingLink()
    @Environment(\.scenePhase) private var phase

    var body: some Scene {
        WindowGroup {
            SylvaxPortalCanvas(loader: CamberIgnition()){
                CamberAtelierRoot()
                    .environmentObject(garage)
                    .environmentObject(timing)
                    .environment(\.locale, Locale(identifier: "en_US"))
                    .preferredColorScheme(.light)
                    .tint(CamberInk.black)
                    .onChange(of: phase, initial: true) { _, value in
                        timing.setActive(value == .active)
                    }
            }
        }
    }
}
