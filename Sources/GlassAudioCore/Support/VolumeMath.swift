import Foundation

public enum VolumeMath {
    public static let maxBoost: Double = 2.0

    public static func clampVolume(_ value: Double) -> Double {
        min(max(value, 0), maxBoost)
    }

    public static func clampPan(_ value: Double) -> Double {
        min(max(value, -1), 1)
    }

    public static func decibels(fromLinear linear: Double) -> Double {
        let clamped = max(linear, 0.000_001)
        return 20 * log10(clamped)
    }

    public static func linear(fromDecibels decibels: Double) -> Double {
        pow(10, decibels / 20)
    }

    public static func displayPercent(for volume: Double) -> Int {
        Int((clampVolume(volume) * 100).rounded())
    }
}
