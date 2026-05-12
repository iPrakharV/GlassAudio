import Foundation
import Observation

@MainActor
@Observable
public final class GlassAudioStore {
    public private(set) var engineStatus: AudioEngineStatus
    public private(set) var systemOutputVolume: Double = 0.5
    public private(set) var systemOutputDeviceName: String = "Mac Output"
    public private(set) var isSystemOutputVolumeAvailable = true
    public private(set) var systemOutputVolumeError: String?

    @ObservationIgnored
    private let engine: AudioEngine
    @ObservationIgnored
    private let outputVolume: any OutputVolumeControlling

    public init(engine: AudioEngine = MenuBarAudioEngine(), outputVolume: any OutputVolumeControlling = SystemOutputVolume()) {
        self.engine = engine
        self.outputVolume = outputVolume
        self.engineStatus = engine.status
    }

    public func start() async {
        do {
            try await engine.start()
            engineStatus = engine.status
            refreshSystemOutputVolume()
        } catch {
            engineStatus.message = error.localizedDescription
        }
    }

    public func refresh() async {
        do {
            try await engine.refresh()
            refreshSystemOutputVolume()
        } catch {
            engineStatus.message = error.localizedDescription
        }
    }

    public func refreshSystemOutputVolume() {
        do {
            systemOutputDeviceName = try outputVolume.currentDeviceName()
            systemOutputVolume = try outputVolume.currentVolume()
            isSystemOutputVolumeAvailable = true
            systemOutputVolumeError = nil
        } catch {
            isSystemOutputVolumeAvailable = false
            systemOutputVolumeError = error.localizedDescription
            engineStatus.message = error.localizedDescription
        }
    }

    public func setSystemOutputVolume(_ volume: Double) {
        let clamped = min(max(volume, 0), 1)
        systemOutputVolume = clamped
        do {
            try outputVolume.setVolume(clamped)
            systemOutputVolume = try outputVolume.currentVolume()
            isSystemOutputVolumeAvailable = true
            systemOutputVolumeError = nil
        } catch {
            isSystemOutputVolumeAvailable = false
            systemOutputVolumeError = error.localizedDescription
            engineStatus.message = error.localizedDescription
        }
    }
}
