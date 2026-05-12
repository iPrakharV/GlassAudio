import Foundation

public enum AudioEngineCapability: String, Codable, Hashable, Sendable, CaseIterable {
    case masterOutputVolume
    case processTaps
    case perAppVolume
    case builtInRecording
    case externalCaptureDevice
    case appIntents
}

public struct AudioEngineStatus: Codable, Hashable, Sendable {
    public var isRunning: Bool
    public var backendName: String
    public var capabilities: Set<AudioEngineCapability>
    public var message: String

    public init(
        isRunning: Bool,
        backendName: String,
        capabilities: Set<AudioEngineCapability>,
        message: String
    ) {
        self.isRunning = isRunning
        self.backendName = backendName
        self.capabilities = capabilities
        self.message = message
    }
}

@MainActor
public protocol AudioEngine: AnyObject {
    var status: AudioEngineStatus { get }

    func start() async throws -> [AudioSource]
    func refreshSources() async throws -> [AudioSource]
    func apply(settings: SourceMixSettings, to source: AudioSource) async throws
    func switchProfile(_ profile: MixProfile) async throws
    func startRecording(_ session: RecordingSession) async throws -> RecordingSession
    func stopRecording(_ session: RecordingSession) async throws -> RecordingSession
    func installCaptureDevice() async throws -> CaptureDeviceState
    func uninstallCaptureDevice() async throws -> CaptureDeviceState
}
