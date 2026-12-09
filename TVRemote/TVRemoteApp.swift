import SwiftUI

@main
struct TVRemoteApp: App {
    @StateObject private var model = AppModel()
    @AppStorage(SkinStore.key) private var skin = SkinStore.defaultSkin.rawValue

    init() {
        AppAnalytics.start()
        ReviewPolicy.registerLaunch()
    }
    @Environment(\.scenePhase) private var scenePhase
    /// Set when the app goes to the background, so the next `.active` counts as a new visit.
    @State private var wasInBackground = false

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(model)
                .preferredColorScheme(skin == SkinID.plush.rawValue ? .light : .dark)
                .tint(Neon.cyan)
        }
        .onChange(of: scenePhase) { phase in
            switch phase {
            case .active:
                if wasInBackground {
                    // Coming back from the background is a new visit for the rating prompt:
                    // most people never kill the app, so cold starts alone almost never add up.
                    wasInBackground = false
                    ReviewPolicy.registerLaunch()
                    model.startNewVisit()
                }
                model.reconnectIfNeeded()
            case .background:
                wasInBackground = true
                model.disconnect()
            default: break
            }
        }
    }
}
