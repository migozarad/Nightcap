import AppKit
import QuartzCore
import SwiftUI

final class OverlayController {
    static let shared = OverlayController()

    var appState: AppState?
    private var windows: [NSWindow] = []
    private var isCentered = false
    private var activeAnimators: [ObjectIdentifier: DisplayLinkAnimator] = [:]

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
        stopAllAnimations()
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
            let size = window.frame.size
            let newOrigin = isCentered
                ? centeredOrigin(for: screen, size: size)
                : defaultOrigin(for: screen, size: size)
            animateWindow(window, to: newOrigin)
        }
    }

    private func makeWindow(for screen: NSScreen, appState: AppState) -> NSWindow {
        let overlayView = CountdownOverlayView(appState: appState)
            .animation(.easeIn(duration: 0.3), value: appState.isCountdownActive)

        let overlayWidth: CGFloat = 480
        let overlayHeight: CGFloat = 300

        let origin = defaultOrigin(
            for: screen,
            size: NSSize(width: overlayWidth, height: overlayHeight)
        )
        let frame = NSRect(
            x: origin.x,
            y: origin.y,
            width: overlayWidth,
            height: overlayHeight
        )

        let window = OverlayWindow(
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
        window.isMovableByWindowBackground = false
        window.contentView = NSHostingView(rootView: overlayView)
        window.onDoubleClick = { [weak self] in
            self?.togglePosition()
        }

        return window
    }

    private func animateWindow(_ window: NSWindow, to origin: NSPoint) {
        let from = window.frame.origin
        let to = origin

        let dx = to.x - from.x
        let dy = to.y - from.y

        let key = ObjectIdentifier(window)
        activeAnimators[key]?.stop()

        let displayLink = DisplayLinkAnimator(duration: 0.8) { [weak window, weak self] t in
            guard let self, let window else { return }
            let springT = self.evaluateSpring(t: t, damping: 14, stiffness: 160, mass: 1.0)
            let currentX = from.x + dx * springT
            let currentY = from.y + dy * springT
            window.setFrameOrigin(NSPoint(x: currentX, y: currentY))

            if t >= 1.0 {
                self.activeAnimators.removeValue(forKey: key)
            }
        }
        activeAnimators[key] = displayLink
        displayLink.start()
    }

    private func evaluateSpring(t: CGFloat, damping: CGFloat, stiffness: CGFloat, mass: CGFloat) -> CGFloat {
        let omega = sqrt(stiffness / mass)
        let zeta = damping / (2 * sqrt(stiffness * mass))
        let clampedZeta = min(max(zeta, 0), 0.999)
        let dampedOmega = omega * sqrt(1 - clampedZeta * clampedZeta)
        let envelope = exp(-clampedZeta * omega * t)
        return 1 - envelope * (
            cos(dampedOmega * t) + (clampedZeta * omega / dampedOmega) * sin(dampedOmega * t)
        )
    }

    private func centeredOrigin(for screen: NSScreen, size: NSSize) -> NSPoint {
        let visibleFrame = screen.visibleFrame
        let x = visibleFrame.origin.x + (visibleFrame.width - size.width) / 2
        let y = visibleFrame.origin.y + (visibleFrame.height - size.height) / 2
        return NSPoint(x: x, y: y)
    }

    private func defaultOrigin(for screen: NSScreen, size: NSSize) -> NSPoint {
        let visibleFrame = screen.visibleFrame
        let x = visibleFrame.origin.x + (visibleFrame.width - size.width) / 2
        let y = visibleFrame.origin.y - size.height / 2 + 35
        return NSPoint(x: x, y: y)
    }

    private func stopAllAnimations() {
        for animator in activeAnimators.values {
            animator.stop()
        }
        activeAnimators.removeAll()
    }

    @objc private func screenParamsChanged(_ note: Notification) {
        if !windows.isEmpty {
            reconfigureWindows()
        }
    }
}

private final class OverlayWindow: NSWindow {
    var onDoubleClick: (() -> Void)?

    override var canBecomeKey: Bool { true }

    override func sendEvent(_ event: NSEvent) {
        if event.type == .leftMouseDown, event.clickCount == 2 {
            onDoubleClick?()
            return
        }
        super.sendEvent(event)
    }

    override func mouseDragged(with event: NSEvent) {
        let origin = frame.origin
        setFrameOrigin(NSPoint(x: origin.x + event.deltaX, y: origin.y - event.deltaY))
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

    func stop() {
        if let link = displayLink {
            CVDisplayLinkStop(link)
        }
        displayLink = nil
    }

    deinit {
        stop()
    }
}
