import Foundation
import SwiftUI
import ServiceManagement

@Observable
final class AppState {
    var countdownDuration: Int { config.countdownMinutes * 60 }

    var config: ScheduleConfig = .load() {
        didSet { config.save() }
    }

    var isCountdownActive = false
    var countdownSecondsRemaining = 0
    var scheduledShutdownDate: Date?
    var isMacAsleep = false
    var isScreenLocked = false
    var shouldShowSettings = false
    var isStarted = false

    var scheduleService: ScheduleService?
    var sleepWatcher: SleepWatcher?
    var notificationService: NotificationService?

    var menuBarIcon: String {
        config.isEffectivelyEnabled ? "MenuBarIconActive" : "MenuBarIcon"
    }

    var nextShutdownDisplay: String {
        if isCountdownActive {
            let minutes = countdownSecondsRemaining / 60
            let seconds = countdownSecondsRemaining % 60
            return String(format: "%d:%02d", minutes, seconds)
        }

        guard config.isEffectivelyEnabled, let date = scheduledShutdownDate else {
            return String(localized: "menu.next_shutdown_off")
        }

        let calendar = Calendar.current
        let now = Date()
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        formatter.dateStyle = .none
        let timeString = formatter.string(from: date)

        if calendar.isDateInToday(date) && date > now {
            return String(localized: "menu.next_shutdown \(timeString)")
        } else if calendar.isDateInTomorrow(date) {
            return String(localized: "menu.next_shutdown_tomorrow \(timeString)")
        } else {
            let dayFormatter = DateFormatter()
            dayFormatter.dateFormat = "EEE"
            let dayName = dayFormatter.string(from: date)
            return String(localized: "menu.next_shutdown_weekday \(dayName) \(timeString)")
        }
    }

    func start() {
        guard !isStarted else { return }
        isStarted = true

        let notifService = NotificationService()
        self.notificationService = notifService
        notifService.requestPermissionIfNeeded()

        #if DEBUG
        let shutdownBackend: ShutdownBackend = MockShutdownBackend()
        #else
        let shutdownBackend: ShutdownBackend = AppleScriptShutdownBackend()
        #endif
        let shutdownService = ShutdownService(backend: shutdownBackend)

        let sleepWatcher = SleepWatcher(appState: self)
        self.sleepWatcher = sleepWatcher

        let scheduleService = ScheduleService(
            appState: self,
            shutdownService: shutdownService,
            notificationService: notifService
        )
        self.scheduleService = scheduleService
        OverlayController.shared.appState = self
        SettingsWindowController.shared.setup(appState: self)

        scheduleService.reschedule()

        try? SMAppService.mainApp.register()

        let hasLaunched = UserDefaults.standard.bool(forKey: "hasLaunchedBefore")
        if !hasLaunched {
            UserDefaults.standard.set(true, forKey: "hasLaunchedBefore")
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                SettingsWindowController.shared.showSettings()
            }
        }
    }

    func reschedule() {
        scheduleService?.reschedule()
    }
}
