import Foundation
import UserNotifications

final class NotificationService: NSObject, UNUserNotificationCenterDelegate {
    private let center = UNUserNotificationCenter.current()

    override init() {
        super.init()
        center.delegate = self
    }

    func requestPermissionIfNeeded() {
        center.requestAuthorization(options: [.alert, .sound]) { _, _ in }
    }

    func sendCountdownStarted(minutes: Int) {
        let content = UNMutableNotificationContent()
        content.title = "Nightcap"
        content.body = String(localized: "notif.countdown_started \(minutes)")
        content.sound = .default
        let request = UNNotificationRequest(
            identifier: "countdown_started",
            content: content,
            trigger: nil
        )
        center.add(request)
    }

    func sendShutdownFailed() {
        let content = UNMutableNotificationContent()
        content.title = "Nightcap"
        content.body = String(localized: "notif.shutdown_failed")
        content.sound = .default
        let request = UNNotificationRequest(
            identifier: "shutdown_failed",
            content: content,
            trigger: nil
        )
        center.add(request)
    }

    func sendShutdownSkippedSleep() {
        let content = UNMutableNotificationContent()
        content.title = "Nightcap"
        content.body = String(localized: "notif.shutdown_skipped_sleep")
        content.sound = .default
        let request = UNNotificationRequest(
            identifier: "shutdown_skipped",
            content: content,
            trigger: nil
        )
        center.add(request)
    }

    nonisolated func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification
    ) async -> UNNotificationPresentationOptions {
        [.banner, .sound]
    }
}
