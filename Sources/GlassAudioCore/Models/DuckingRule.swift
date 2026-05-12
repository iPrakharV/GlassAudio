import Foundation

public struct DuckingRule: Codable, Hashable, Sendable {
    public var isEnabled: Bool
    public var triggerBundleIDs: Set<String>
    public var targetGain: Double
    public var threshold: Float
    public var attackMilliseconds: Double
    public var releaseMilliseconds: Double

    public init(
        isEnabled: Bool = true,
        triggerBundleIDs: Set<String> = [
            "com.apple.FaceTime",
            "com.microsoft.teams2",
            "us.zoom.xos",
            "com.hnc.Discord"
        ],
        targetGain: Double = 0.35,
        threshold: Float = 0.035,
        attackMilliseconds: Double = 80,
        releaseMilliseconds: Double = 450
    ) {
        self.isEnabled = isEnabled
        self.triggerBundleIDs = triggerBundleIDs
        self.targetGain = VolumeMath.clampVolume(targetGain)
        self.threshold = max(0, threshold)
        self.attackMilliseconds = max(1, attackMilliseconds)
        self.releaseMilliseconds = max(1, releaseMilliseconds)
    }
}
