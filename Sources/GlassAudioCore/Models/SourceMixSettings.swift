import Foundation

public struct SourceMixSettings: Codable, Hashable, Sendable {
    public var volume: Double
    public var pan: Double
    public var isMuted: Bool
    public var isCaptured: Bool

    public init(volume: Double = 1, pan: Double = 0, isMuted: Bool = false, isCaptured: Bool = true) {
        self.volume = VolumeMath.clampVolume(volume)
        self.pan = VolumeMath.clampPan(pan)
        self.isMuted = isMuted
        self.isCaptured = isCaptured
    }
}
