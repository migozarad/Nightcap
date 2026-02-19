final class ShutdownService {
    private let backend: ShutdownBackend

    init(backend: ShutdownBackend) {
        self.backend = backend
    }

    func performShutdown(forceMode: Bool) async -> Bool {
        if forceMode {
            return await backend.forceQuitAndShutdown()
        } else {
            return await backend.shutdown()
        }
    }
}
