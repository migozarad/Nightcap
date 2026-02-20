import Foundation
import AppKit

final class ScheduleService {
    private let appState: AppState
    private let shutdownService: ShutdownService
    private let notificationService: NotificationService

    private var scheduleTimer: Timer?
    private var countdownTimer: Timer?
    private var activityToken: NSObjectProtocol?
    private var lastCompletedShutdownDate: Date?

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
        stopCountdown()

        let after = lastCompletedShutdownDate ?? Date()
        lastCompletedShutdownDate = nil
        guard let nextDate = NextOccurrence.nextDate(from: appState.config, after: after) else {
            appState.scheduledShutdownDate = nil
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
            let timer = Timer(timeInterval: interval, repeats: false) { [weak self] _ in
                guard let self else { return }
                self.startCountdown(secondsRemaining: self.appState.countdownDuration)
            }
            RunLoop.current.add(timer, forMode: .common)
            scheduleTimer = timer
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
        let timer = Timer(timeInterval: 1, repeats: true) { [weak self] _ in
            self?.tick()
        }
        RunLoop.current.add(timer, forMode: .common)
        countdownTimer = timer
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
                forceMode: appState.config.forceModeEnabled
            )
            if !success {
                notificationService.sendShutdownFailed()
            }
            lastCompletedShutdownDate = appState.scheduledShutdownDate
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
                forceMode: appState.config.forceModeEnabled
            )
            if !success {
                notificationService.sendShutdownFailed()
            }
            lastCompletedShutdownDate = appState.scheduledShutdownDate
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
