import AppKit
import SwiftUI

final class SettingsWindowController: NSObject, NSWindowDelegate {
    static let shared = SettingsWindowController()

    private var window: NSWindow?
    private var appState: AppState?

    func setup(appState: AppState) {
        self.appState = appState
    }

    func showSettings() {
        if let window, window.isVisible {
            window.makeKeyAndOrderFront(nil)
            NSApp.activate(ignoringOtherApps: true)
            return
        }

        guard let appState else { return }

        // LSUIElement apps need .regular policy to show windows
        NSApp.setActivationPolicy(.regular)

        let settingsView = SettingsWindow(appState: appState)
        let controller = NSHostingController(rootView: settingsView)
        let window = NSWindow(contentViewController: controller)
        window.title = String(localized: "settings.title")
        window.setContentSize(NSSize(width: 400, height: 350))
        window.styleMask = [.titled, .closable, .resizable]
        window.delegate = self
        window.center()
        window.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
        self.window = window
    }

    func windowWillClose(_ notification: Notification) {
        // Return to accessory (menu bar only) when settings closes
        DispatchQueue.main.async {
            if NSApp.windows.allSatisfy({ !$0.isVisible || $0.className.contains("StatusBar") }) {
                NSApp.setActivationPolicy(.accessory)
            }
        }
    }
}
