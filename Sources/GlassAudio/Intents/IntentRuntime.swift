import GlassAudioCore
import Foundation

@MainActor
final class IntentRuntime {
    static let shared = IntentRuntime()

    private weak var store: GlassAudioStore?

    private init() {}

    func register(store: GlassAudioStore) {
        self.store = store
    }

    func currentStore() -> GlassAudioStore? {
        store
    }
}
