import SwiftUI

struct MenuBarRoot: View {
    @Bindable var appState: AppState

    var body: some View {
        if appState.isCountdownActive {
            Text("menu.shutting_down")
        } else if appState.config.isEffectivelyEnabled {
            Text(appState.nextShutdownDisplay)
        } else {
            Text("menu.next_shutdown_off")
        }

        Divider()

        Toggle(isOn: $appState.config.scheduleEnabled) {
            Text("menu.enable_schedule")
        }

        Button(String(localized: "menu.schedule")) {
            SettingsWindowController.shared.showSettings()
        }

        Divider()

        Toggle(isOn: $appState.config.forceModeEnabled) {
            Text("menu.force_mode")
        }

        Divider()

        Button(String(localized: "menu.quit")) {
            NSApplication.shared.terminate(nil)
        }
    }
}
