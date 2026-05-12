import Foundation

public struct DuckingDecision: Equatable, Sendable {
    public var shouldDuck: Bool
    public var gain: Double
}

public enum DuckingProcessor {
    public static func decision(for sources: [AudioSource], rule: DuckingRule) -> DuckingDecision {
        guard rule.isEnabled else {
            return DuckingDecision(shouldDuck: false, gain: 1)
        }

        let triggerIsActive = sources.contains { source in
            guard source.level.peak >= rule.threshold else {
                return false
            }

            if let bundleID = source.bundleID {
                return rule.triggerBundleIDs.contains(bundleID)
            }

            return source.kind == .system && source.level.isAudible
        }

        return DuckingDecision(shouldDuck: triggerIsActive, gain: triggerIsActive ? rule.targetGain : 1)
    }
}
