import AppKit

enum StrictModeKiller {
    static func forceQuitUserApps() {
        let ownBundleID = Bundle.main.bundleIdentifier
        let excluded: Set<String> = ["com.apple.finder"]

        for app in NSWorkspace.shared.runningApplications {
            guard app.activationPolicy == .regular else { continue }
            if let bundleID = app.bundleIdentifier {
                if excluded.contains(bundleID) { continue }
                if bundleID == ownBundleID { continue }
            }
            app.forceTerminate()
        }
    }
}
