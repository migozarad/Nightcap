final class ShutdownService {
    private let backend: ShutdownBackend

    init(backend: ShutdownBackend) {
        self.backend = backend
    }

    func performShutdown(strictMode: Bool) async -> Bool {
        if strictMode {
            return await backend.forceQuitAndShutdown()
        } else {
            return await backend.shutdown()
        }
    }
}
