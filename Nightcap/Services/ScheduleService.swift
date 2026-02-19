import Foundation
import AppKit

final class ScheduleService {
    private let appState: AppState
    private let shutdownService: ShutdownService
    private let notificationService: NotificationService

    private var scheduleTimer: Timer?
    private var countdownTimer: Timer?
    private var activityToken: NSObjectProtocol?

    init(appState: AppState, shutdownService: ShutdownService, notificationService: NotificationService) {
        self.appState = appState
        self.shutdownService = shutdownService
        self.notificationService = notificationService

        NotificationCenter.default.addObserver(
            self, selector: #selector(timezoneChanged),
            name: .NSSystemTimeZoneDidChange, object: nil
        )
        NotificationCenter.default.addObserver(
            self, selector: #selector(screenParametersChanged),
            name: NSApplication.didChangeScreenParametersNotification, object: nil
        )
    }

    func reschedule() {
        scheduleTimer?.invalidate()
        scheduleTimer = nil

        guard let nextDate = NextOccurrence.nextDate(from: appState.config) else {
            appState.scheduledShutdownDate = nil
            stopCountdown()
            endActivity()
            return
        }

        appState.scheduledShutdownDate = nextDate

        let countdownStart = NextOccurrence.countdownStartDate(for: nextDate, countdownSeconds: appState.countdownDuration)
        let now = Date()

        if now >= countdownStart && now < nextDate {
            let remaining = Int(nextDate.timeIntervalSince(now))
            startCountdown(secondsRemaining: remaining)
        } else if countdownStart > now {
            beginActivity()
            let interval = countdownStart.timeIntervalSince(now)
            scheduleTimer = Timer.scheduledTimer(withTimeInterval: interval, repeats: false) { [weak self] _ in
                guard let self else { return }
                self.startCountdown(secondsRemaining: self.appState.countdownDuration)
            }
        }
    }

    private func startCountdown(secondsRemaining: Int) {
        beginActivity()
        appState.isCountdownActive = true
        appState.countdownSecondsRemaining = secondsRemaining

        OverlayController.shared.showOverlays()
        if appState.isScreenLocked {
            notificationService.sendShutdownImminent()
        }

        countdownTimer?.invalidate()
        countdownTimer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
            self?.tick()
        }
    }

    private func tick() {
        appState.countdownSecondsRemaining -= 1
        if appState.countdownSecondsRemaining <= 0 {
            endCountdown()
        }
    }

    private func endCountdown() {
        countdownTimer?.invalidate()
        countdownTimer = nil
        appState.isCountdownActive = false
        OverlayController.shared.hideOverlays()

        if appState.isMacAsleep {
            notificationService.sendShutdownSkippedSleep()
            reschedule()
            return
        }

        Task {
            let success = await shutdownService.performShutdown(
                strictMode: appState.config.strictModeEnabled
            )
            if !success {
                notificationService.sendShutdownFailed()
            }
            reschedule()
        }
    }

    func shutdownNow() {
        countdownTimer?.invalidate()
        countdownTimer = nil
        appState.isCountdownActive = false
        appState.countdownSecondsRemaining = 0
        OverlayController.shared.hideOverlays()

        Task {
            let success = await shutdownService.performShutdown(
                strictMode: appState.config.strictModeEnabled
            )
            if !success {
                notificationService.sendShutdownFailed()
            }
            reschedule()
        }
    }

    private func stopCountdown() {
        countdownTimer?.invalidate()
        countdownTimer = nil
        appState.isCountdownActive = false
        appState.countdownSecondsRemaining = 0
        OverlayController.shared.hideOverlays()
    }

    private func beginActivity() {
        guard activityToken == nil else { return }
        activityToken = ProcessInfo.processInfo.beginActivity(
            options: [.userInitiated, .idleSystemSleepDisabled],
            reason: "Nightcap schedule timer active"
        )
    }

    private func endActivity() {
        if let token = activityToken {
            ProcessInfo.processInfo.endActivity(token)
            activityToken = nil
        }
    }

    @objc private func timezoneChanged(_ note: Notification) {
        reschedule()
    }

    @objc private func screenParametersChanged(_ note: Notification) {
        if appState.isCountdownActive {
            OverlayController.shared.reconfigureWindows()
        }
    }
}
