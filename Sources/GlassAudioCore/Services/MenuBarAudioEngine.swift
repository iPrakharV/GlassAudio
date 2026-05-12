import Foundation

@MainActor
public final class MenuBarAudioEngine: AudioEngine {
    public private(set) var status = AudioEngineStatus(
        isRunning: false,
        backendName: "Core Audio Output",
        capabilities: [.masterOutputVolume],
        message: "Mac output volume is live. Per-app mixing is not connected yet."
    )

    public init() {}

    public func start() async throws {
        status.isRunning = true
        status.message = "Mac output volume is live. Per-app mixing is not connected yet."
    }

    public func refresh() async throws {}
}
