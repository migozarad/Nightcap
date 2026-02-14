import Foundation
import AppKit

final class SleepWatcher {
    private let appState: AppState

    init(appState: AppState) {
        self.appState = appState

        let workspace = NSWorkspace.shared.notificationCenter
        workspace.addObserver(
            self, selector: #selector(willSleep),
            name: NSWorkspace.willSleepNotification, object: nil
        )
        workspace.addObserver(
            self, selector: #selector(didWake),
            name: NSWorkspace.didWakeNotification, object: nil
        )
    }

    @objc private func willSleep(_ note: Notification) {
        appState.isMacAsleep = true
    }

    @objc private func didWake(_ note: Notification) {
        appState.isMacAsleep = false
        appState.reschedule()
    }
}
