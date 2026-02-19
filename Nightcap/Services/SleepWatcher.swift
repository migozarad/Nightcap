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

        DistributedNotificationCenter.default().addObserver(
            self, selector: #selector(screenDidLock),
            name: NSNotification.Name("com.apple.screenIsLocked"), object: nil
        )
        DistributedNotificationCenter.default().addObserver(
            self, selector: #selector(screenDidUnlock),
            name: NSNotification.Name("com.apple.screenIsUnlocked"), object: nil
        )
    }

    @objc private func willSleep(_ note: Notification) {
        appState.isMacAsleep = true
    }

    @objc private func didWake(_ note: Notification) {
        appState.isMacAsleep = false
        appState.reschedule()
    }

    @objc private func screenDidLock(_ note: Notification) {
        appState.isScreenLocked = true
    }

    @objc private func screenDidUnlock(_ note: Notification) {
        appState.isScreenLocked = false
    }
}
