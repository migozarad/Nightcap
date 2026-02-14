import SwiftUI

@main
struct NightcapApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var delegate
    @State private var appState: AppState

    var body: some Scene {
        MenuBarExtra {
            MenuBarRoot(appState: appState)
        } label: {
            Image(systemName: appState.menuBarIcon)
        }
        .menuBarExtraStyle(.menu)
    }

    init() {
        let state = AppState()
        state.start()
        _appState = State(initialValue: state)
        AppDelegate.appState = state
    }
}

final class AppDelegate: NSObject, NSApplicationDelegate {
    static var appState: AppState?

    func applicationDidFinishLaunching(_ notification: Notification) {
        guard let appState = Self.appState, appState.shouldShowSettings else { return }
        appState.shouldShowSettings = false
        SettingsWindowController.shared.showSettings()
    }
}
