import Foundation

@MainActor
public final class ProcessTapAudioEngine: AudioEngine {
    public private(set) var status = AudioEngineStatus(
        isRunning: false,
        backendName: "Core Audio Process Taps",
        capabilities: [.processTaps, .builtInRecording, .externalCaptureDevice, .appIntents],
        message: "Menu bar shell online. Per-app audio control still needs the virtual mixer backend."
    )

    private var sources: [AudioSource]
    private var captureState = CaptureDeviceState()

    public init(sources: [AudioSource] = ProcessTapAudioEngine.previewSources) {
        self.sources = sources
    }

    public func start() async throws -> [AudioSource] {
        status.isRunning = true
        status.message = "System output volume is live. Per-app sliders are disabled until the virtual mixer backend is implemented."
        return sources
    }

    public func refreshSources() async throws -> [AudioSource] {
        sources = sources.map { source in
            var updated = source
            if updated.isMuted || !updated.isCaptured {
                updated.level = AudioLevel()
            } else {
                let seed = abs(updated.displayName.hashValue % 100)
                updated.level = AudioLevel(
                    peak: Float(0.02 + (Double(seed % 40) / 100.0)),
                    rms: Float(0.01 + (Double(seed % 22) / 100.0))
                )
            }
            return updated
        }
        return sources
    }

    public func apply(settings: SourceMixSettings, to source: AudioSource) async throws {
        guard let index = sources.firstIndex(where: { $0.id == source.id }) else {
            return
        }

        sources[index].volume = settings.volume
        sources[index].pan = settings.pan
        sources[index].isMuted = settings.isMuted
        sources[index].isCaptured = settings.isCaptured
    }

    public func switchProfile(_ profile: MixProfile) async throws {
        for index in sources.indices {
            let key = sources[index].mixKey
            if let settings = profile.sourceSettings[key] {
                sources[index].volume = settings.volume
                sources[index].pan = settings.pan
                sources[index].isMuted = settings.isMuted
                sources[index].isCaptured = settings.isCaptured
            }
        }
    }

    public func startRecording(_ session: RecordingSession) async throws -> RecordingSession {
        var active = session
        active.state = .recording
        active.startedAt = Date()
        return active
    }

    public func stopRecording(_ session: RecordingSession) async throws -> RecordingSession {
        var finished = session
        finished.state = .finished
        finished.endedAt = Date()
        return finished
    }

    public func installCaptureDevice() async throws -> CaptureDeviceState {
        captureState = CaptureDeviceState(installState: .needsRestart, isActive: false)
        return captureState
    }

    public func uninstallCaptureDevice() async throws -> CaptureDeviceState {
        captureState = CaptureDeviceState(installState: .notInstalled, isActive: false)
        return captureState
    }

    public static let previewSources: [AudioSource] = [
        AudioSource(kind: .system, displayName: "System Audio", symbolName: "speaker.wave.3", level: AudioLevel(peak: 0.18, rms: 0.1)),
        AudioSource(kind: .application, processID: 501, bundleID: "com.apple.Music", displayName: "Music", symbolName: "music.note", volume: 0.75, level: AudioLevel(peak: 0.31, rms: 0.2)),
        AudioSource(kind: .application, processID: 502, bundleID: "com.apple.FaceTime", displayName: "FaceTime", symbolName: "video", level: AudioLevel(peak: 0.52, rms: 0.3)),
        AudioSource(kind: .application, processID: 503, bundleID: "com.apple.Safari", displayName: "Safari", symbolName: "safari", volume: 0.9, pan: -0.1, level: AudioLevel(peak: 0.16, rms: 0.08)),
        AudioSource(kind: .virtualInput, displayName: "GlassAudio Capture", symbolName: "recordingtape", level: AudioLevel())
    ]
}
