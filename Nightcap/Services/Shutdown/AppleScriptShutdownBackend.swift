import Foundation

final class AppleScriptShutdownBackend: ShutdownBackend {
    func shutdown() async -> Bool {
        let source = "tell application \"System Events\" to shut down"
        guard let script = NSAppleScript(source: source) else { return false }
        var error: NSDictionary?
        script.executeAndReturnError(&error)
        return error == nil
    }

    func forceQuitAndShutdown() async -> Bool {
        StrictModeKiller.forceQuitUserApps()
        try? await Task.sleep(for: .seconds(1))
        return await shutdown()
    }
}
