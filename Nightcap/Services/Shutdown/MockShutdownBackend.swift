#if DEBUG
import Foundation
import UserNotifications

struct MockShutdownBackend: ShutdownBackend {
    func shutdown() async -> Bool {
        sendNotification(forceMode: false)
        return true
    }

    func forceQuitAndShutdown() async -> Bool {
        sendNotification(forceMode: true)
        return true
    }

    private func sendNotification(forceMode: Bool) {
        let content = UNMutableNotificationContent()
        content.title = "Nightcap [TEST MODE]"
        content.body = forceMode
            ? "Shutdown triggered (force mode). Computer would shut down now."
            : "Shutdown triggered. Computer would shut down now."
        content.sound = .default
        let request = UNNotificationRequest(
            identifier: "mock_shutdown_\(UUID().uuidString)",
            content: content,
            trigger: nil
        )
        UNUserNotificationCenter.current().add(request)
    }
}
#endif
