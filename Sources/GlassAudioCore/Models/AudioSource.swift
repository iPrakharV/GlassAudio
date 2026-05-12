import Foundation

public struct AudioSource: Identifiable, Codable, Hashable, Sendable {
    public enum Kind: String, Codable, Hashable, Sendable, CaseIterable {
        case system
        case application
        case virtualInput
    }

    public var id: UUID
    public var kind: Kind
    public var processID: Int32?
    public var bundleID: String?
    public var displayName: String
    public var symbolName: String
    public var volume: Double
    public var pan: Double
    public var isMuted: Bool
    public var isCaptured: Bool
    public var level: AudioLevel

    public init(
        id: UUID = UUID(),
        kind: Kind,
        processID: Int32? = nil,
        bundleID: String? = nil,
        displayName: String,
        symbolName: String = "app.dashed",
        volume: Double = 1,
        pan: Double = 0,
        isMuted: Bool = false,
        isCaptured: Bool = true,
        level: AudioLevel = AudioLevel()
    ) {
        self.id = id
        self.kind = kind
        self.processID = processID
        self.bundleID = bundleID
        self.displayName = displayName
        self.symbolName = symbolName
        self.volume = VolumeMath.clampVolume(volume)
        self.pan = VolumeMath.clampPan(pan)
        self.isMuted = isMuted
        self.isCaptured = isCaptured
        self.level = level
    }

    public var mixKey: String {
        bundleID ?? processID.map { "pid:\($0)" } ?? id.uuidString
    }
}
