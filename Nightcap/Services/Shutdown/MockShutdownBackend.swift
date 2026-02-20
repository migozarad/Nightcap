#if DEBUG
import Foundation
import os

struct MockShutdownBackend: ShutdownBackend {
    private static let logger = Logger(subsystem: Bundle.main.bundleIdentifier ?? "Nightcap", category: "MockShutdown")

    func shutdown() async -> Bool {
        Self.logger.warning("🧪 [TEST MODE] Shutdown triggered. Computer would shut down now.")
        return true
    }

    func forceQuitAndShutdown() async -> Bool {
        Self.logger.warning("🧪 [TEST MODE] Shutdown triggered (force mode). Computer would shut down now.")
        return true
    }
}
#endif
