import Foundation

public struct AudioLevel: Codable, Hashable, Sendable {
    public var peak: Float
    public var rms: Float

    public init(peak: Float = 0, rms: Float = 0) {
        self.peak = peak
        self.rms = rms
    }

    public var isAudible: Bool {
        peak > 0.012 || rms > 0.006
    }
}
