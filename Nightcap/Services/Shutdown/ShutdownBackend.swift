protocol ShutdownBackend {
    func shutdown() async -> Bool
    func forceQuitAndShutdown() async -> Bool
}
