import Foundation

public struct MixProfile: Identifiable, Codable, Hashable, Sendable {
    public var id: UUID
    public var name: String
    public var symbolName: String
    public var sourceSettings: [String: SourceMixSettings]
    public var duckingRule: DuckingRule

    public init(
        id: UUID = UUID(),
        name: String,
        symbolName: String,
        sourceSettings: [String: SourceMixSettings] = [:],
        duckingRule: DuckingRule = DuckingRule()
    ) {
        self.id = id
        self.name = name
        self.symbolName = symbolName
        self.sourceSettings = sourceSettings
        self.duckingRule = duckingRule
    }

    public static let focus = MixProfile(
        name: "Focus",
        symbolName: "moon.stars",
        duckingRule: DuckingRule(targetGain: 0.35, threshold: 0.04)
    )

    public static let meetings = MixProfile(
        name: "Meetings",
        symbolName: "person.2.wave.2",
        duckingRule: DuckingRule(targetGain: 0.18, threshold: 0.025)
    )

    public static let recording = MixProfile(
        name: "Recording",
        symbolName: "record.circle",
        duckingRule: DuckingRule(isEnabled: false)
    )

    public static let headphones = MixProfile(
        name: "Headphones",
        symbolName: "headphones",
        duckingRule: DuckingRule(targetGain: 0.45, threshold: 0.05)
    )

    public static let speakers = MixProfile(
        name: "Speakers",
        symbolName: "speaker.wave.3",
        duckingRule: DuckingRule(targetGain: 0.5, threshold: 0.06)
    )

    public static let defaults: [MixProfile] = [.focus, .meetings, .recording, .headphones, .speakers]
}
