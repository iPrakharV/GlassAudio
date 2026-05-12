import Foundation
import Observation

@MainActor
@Observable
public final class GlassAudioStore {
    public private(set) var sources: [AudioSource] = []
    public private(set) var profiles: [MixProfile]
    public private(set) var selectedProfileID: MixProfile.ID
    public private(set) var recordingSession = RecordingSession()
    public private(set) var captureDeviceState = CaptureDeviceState()
    public private(set) var engineStatus: AudioEngineStatus
    public private(set) var duckingDecision = DuckingDecision(shouldDuck: false, gain: 1)
    public private(set) var systemOutputVolume: Double = 0.5
    public private(set) var systemOutputDeviceName: String = "Mac Output"
    public private(set) var isSystemOutputVolumeAvailable = true
    public private(set) var systemOutputVolumeError: String?
    public var isDuckingEnabled = true

    @ObservationIgnored
    private let engine: AudioEngine
    @ObservationIgnored
    private let outputVolume: any OutputVolumeControlling

    public init(engine: AudioEngine = ProcessTapAudioEngine(), outputVolume: any OutputVolumeControlling = SystemOutputVolume()) {
        let defaultProfiles = MixProfile.defaults
        self.engine = engine
        self.outputVolume = outputVolume
        self.profiles = defaultProfiles
        self.engineStatus = engine.status
        self.selectedProfileID = defaultProfiles[0].id
    }

    public var selectedProfile: MixProfile {
        profiles.first(where: { $0.id == selectedProfileID }) ?? profiles[0]
    }

    public func start() async {
        do {
            sources = try await engine.start()
            engineStatus = engine.status
            refreshSystemOutputVolume()
            updateDuckingDecision()
        } catch {
            engineStatus.message = error.localizedDescription
        }
    }

    public func refresh() async {
        do {
            sources = try await engine.refreshSources()
            refreshSystemOutputVolume()
            updateDuckingDecision()
        } catch {
            engineStatus.message = error.localizedDescription
        }
    }

    public func source(id: AudioSource.ID?) -> AudioSource? {
        guard let id else { return sources.first }
        return sources.first(where: { $0.id == id })
    }

    public func setVolume(_ volume: Double, for sourceID: AudioSource.ID) {
        updateSource(sourceID) { $0.volume = VolumeMath.clampVolume(volume) }
    }

    public func setPan(_ pan: Double, for sourceID: AudioSource.ID) {
        updateSource(sourceID) { $0.pan = VolumeMath.clampPan(pan) }
    }

    public func setMuted(_ isMuted: Bool, for sourceID: AudioSource.ID) {
        updateSource(sourceID) { $0.isMuted = isMuted }
    }

    public func setCaptured(_ isCaptured: Bool, for sourceID: AudioSource.ID) {
        updateSource(sourceID) { $0.isCaptured = isCaptured }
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

    public func selectProfile(_ profileID: MixProfile.ID) async {
        guard let profile = profiles.first(where: { $0.id == profileID }) else {
            return
        }

        selectedProfileID = profileID
        do {
            try await engine.switchProfile(profile)
            updateDuckingDecision()
        } catch {
            engineStatus.message = error.localizedDescription
        }
    }

    public func startRecording(mode: RecordingSession.Mode = .system) async {
        do {
            let next = RecordingSession(mode: mode)
            recordingSession = try await engine.startRecording(next)
        } catch {
            recordingSession.state = .failed
            engineStatus.message = error.localizedDescription
        }
    }

    public func setRecordingMode(_ mode: RecordingSession.Mode) {
        guard recordingSession.state != .recording else {
            return
        }

        recordingSession.mode = mode
    }

    public func stopRecording() async {
        do {
            recordingSession = try await engine.stopRecording(recordingSession)
        } catch {
            recordingSession.state = .failed
            engineStatus.message = error.localizedDescription
        }
    }

    public func installCaptureDevice() async {
        do {
            captureDeviceState = try await engine.installCaptureDevice()
        } catch {
            captureDeviceState.lastError = error.localizedDescription
        }
    }

    public func uninstallCaptureDevice() async {
        do {
            captureDeviceState = try await engine.uninstallCaptureDevice()
        } catch {
            captureDeviceState.lastError = error.localizedDescription
        }
    }

    public func setDuckingEnabled(_ enabled: Bool) {
        isDuckingEnabled = enabled
        updateDuckingDecision()
    }

    public func setVolume(bundleID: String, volume: Double) async -> Bool {
        guard let source = sources.first(where: { $0.bundleID == bundleID }) else {
            return false
        }
        setVolume(volume, for: source.id)
        return true
    }

    public func setMuted(bundleID: String, isMuted: Bool) async -> Bool {
        guard let source = sources.first(where: { $0.bundleID == bundleID }) else {
            return false
        }
        setMuted(isMuted, for: source.id)
        return true
    }

    private func updateSource(_ sourceID: AudioSource.ID, mutate: (inout AudioSource) -> Void) {
        guard let index = sources.firstIndex(where: { $0.id == sourceID }) else {
            return
        }

        mutate(&sources[index])
        let settings = SourceMixSettings(
            volume: sources[index].volume,
            pan: sources[index].pan,
            isMuted: sources[index].isMuted,
            isCaptured: sources[index].isCaptured
        )
        let source = sources[index]

        Task { [engine] in
            try? await engine.apply(settings: settings, to: source)
        }

        updateDuckingDecision()
    }

    private func updateDuckingDecision() {
        var rule = selectedProfile.duckingRule
        rule.isEnabled = rule.isEnabled && isDuckingEnabled
        duckingDecision = DuckingProcessor.decision(for: sources, rule: rule)
    }
}
