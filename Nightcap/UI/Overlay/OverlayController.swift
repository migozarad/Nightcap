import AppKit
import QuartzCore
import SwiftUI

final class OverlayController {
    static let shared = OverlayController()

    var appState: AppState?
    private var windows: [NSWindow] = []
    private var isCentered = false

    private init() {
        NotificationCenter.default.addObserver(
            self, selector: #selector(screenParamsChanged),
            name: NSApplication.didChangeScreenParametersNotification, object: nil
        )
    }

    func showOverlays() {
        hideOverlays()
        isCentered = false
        guard let appState else { return }

        for screen in NSScreen.screens {
            let window = makeWindow(for: screen, appState: appState)
            window.orderFrontRegardless()
            windows.append(window)
        }
    }

    func hideOverlays() {
        for window in windows {
            window.close()
        }
        windows.removeAll()
        isCentered = false
    }

    func reconfigureWindows() {
        guard let appState, !windows.isEmpty else { return }
        hideOverlays()
        for screen in NSScreen.screens {
            let window = makeWindow(for: screen, appState: appState)
            window.orderFrontRegardless()
            windows.append(window)
        }
    }

    func togglePosition() {
        isCentered.toggle()
        for window in windows {
            guard let screen = window.screen ?? NSScreen.main else { continue }
            let visibleFrame = screen.visibleFrame
            let size = window.frame.size

            let x = visibleFrame.origin.x + (visibleFrame.width - size.width) / 2
            let y: CGFloat
            if isCentered {
                y = visibleFrame.origin.y + (visibleFrame.height - size.height) / 2
            } else {
                y = visibleFrame.origin.y - size.height / 2 + 40
            }

            let newOrigin = NSPoint(x: x, y: y)
            animateWindow(window, to: newOrigin)
        }
    }

    private func makeWindow(for screen: NSScreen, appState: AppState) -> NSWindow {
        let overlayView = CountdownOverlayView(appState: appState)
            .animation(.easeIn(duration: 0.3), value: appState.isCountdownActive)

        let visibleFrame = screen.visibleFrame
        let overlayWidth: CGFloat = 480
        let overlayHeight: CGFloat = 300

        let x = visibleFrame.origin.x + (visibleFrame.width - overlayWidth) / 2
        let y = visibleFrame.origin.y - overlayHeight / 2 + 35

        let frame = NSRect(x: x, y: y, width: overlayWidth, height: overlayHeight)

        let window = NSWindow(
            contentRect: frame,
            styleMask: [.borderless],
            backing: .buffered,
            defer: false
        )
        window.isOpaque = false
        window.backgroundColor = .clear
        window.hasShadow = false
        window.level = .floating
        window.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary]
        window.isReleasedWhenClosed = false
        window.ignoresMouseEvents = false
        window.isMovable = true
        window.isMovableByWindowBackground = true
        window.contentView = NSHostingView(rootView: overlayView)

        return window
    }

    private func animateWindow(_ window: NSWindow, to origin: NSPoint) {
        let from = window.frame.origin
        let to = origin

        let dx = to.x - from.x
        let dy = to.y - from.y

        let displayLink = DisplayLinkAnimator(duration: 0.8) { t in
            let springT = self.evaluateSpring(t: t, damping: 14, stiffness: 160, mass: 1.0)
            let currentX = from.x + dx * springT
            let currentY = from.y + dy * springT
            window.setFrameOrigin(NSPoint(x: currentX, y: currentY))
        }
        displayLink.start()
    }

    private func evaluateSpring(t: CGFloat, damping: CGFloat, stiffness: CGFloat, mass: CGFloat) -> CGFloat {
        let omega = sqrt(stiffness / mass)
        let zeta = damping / (2 * sqrt(stiffness * mass))
        let dampedOmega = omega * sqrt(1 - zeta * zeta)
        let envelope = exp(-zeta * omega * t)
        return 1 - envelope * (cos(dampedOmega * t) + (zeta * omega / dampedOmega) * sin(dampedOmega * t))
    }

    @objc private func screenParamsChanged(_ note: Notification) {
        if !windows.isEmpty {
            reconfigureWindows()
        }
    }
}

private final class DisplayLinkAnimator {
    private var displayLink: CVDisplayLink?
    private let duration: CFTimeInterval
    private let update: @Sendable (CGFloat) -> Void
    private var startTime: CFTimeInterval = 0

    init(duration: CFTimeInterval, update: @escaping @Sendable (CGFloat) -> Void) {
        self.duration = duration
        self.update = update
    }

    func start() {
        startTime = CACurrentMediaTime()
        var link: CVDisplayLink?
        CVDisplayLinkCreateWithActiveCGDisplays(&link)
        guard let link else { return }
        displayLink = link

        let duration = self.duration
        let startTime = self.startTime
        let update = self.update

        CVDisplayLinkSetOutputHandler(link) { _, _, _, _, _ in
            let elapsed = CACurrentMediaTime() - startTime
            let t = min(CGFloat(elapsed / duration), 1.0)

            DispatchQueue.main.async {
                update(t)
            }

            if t >= 1.0 {
                CVDisplayLinkStop(link)
            }
            return kCVReturnSuccess
        }
        CVDisplayLinkStart(link)
    }

    deinit {
        if let link = displayLink {
            CVDisplayLinkStop(link)
        }
    }
}
