import AppIntents
import Foundation
import GlassAudioCore

struct SetAppVolumeIntent: AppIntent {
    static let title: LocalizedStringResource = "Set App Volume"
    static let description = IntentDescription("Set the volume for an application by bundle identifier.")

    @Parameter(title: "Bundle ID")
    var bundleID: String

    @Parameter(title: "Volume")
    var volume: Double

    @MainActor
    func perform() async throws -> some IntentResult {
        guard let store = IntentRuntime.shared.currentStore() else {
            return .result(dialog: "GlassAudio is not running.")
        }

        let didApply = await store.setVolume(bundleID: bundleID, volume: volume)
        return .result(dialog: didApply ? "Volume updated." : "No matching app is active.")
    }
}

struct MuteAppIntent: AppIntent {
    static let title: LocalizedStringResource = "Mute App"
    static let description = IntentDescription("Mute or unmute an application by bundle identifier.")

    @Parameter(title: "Bundle ID")
    var bundleID: String

    @Parameter(title: "Muted")
    var isMuted: Bool

    @MainActor
    func perform() async throws -> some IntentResult {
        guard let store = IntentRuntime.shared.currentStore() else {
            return .result(dialog: "GlassAudio is not running.")
        }

        let didApply = await store.setMuted(bundleID: bundleID, isMuted: isMuted)
        return .result(dialog: didApply ? "Mute state updated." : "No matching app is active.")
    }
}

struct SwitchProfileIntent: AppIntent {
    static let title: LocalizedStringResource = "Switch Audio Profile"
    static let description = IntentDescription("Switch to one of the built-in GlassAudio profiles.")

    @Parameter(title: "Profile")
    var profileName: String

    @MainActor
    func perform() async throws -> some IntentResult {
        guard let store = IntentRuntime.shared.currentStore() else {
            return .result(dialog: "GlassAudio is not running.")
        }

        guard let profile = store.profiles.first(where: { $0.name.localizedCaseInsensitiveCompare(profileName) == .orderedSame }) else {
            return .result(dialog: "Profile not found.")
        }

        await store.selectProfile(profile.id)
        return .result(dialog: "Switched to \(profile.name).")
    }
}

struct StartRecordingIntent: AppIntent {
    static let title: LocalizedStringResource = "Start Recording"
    static let description = IntentDescription("Start a GlassAudio system recording.")

    @MainActor
    func perform() async throws -> some IntentResult {
        guard let store = IntentRuntime.shared.currentStore() else {
            return .result(dialog: "GlassAudio is not running.")
        }

        await store.startRecording(mode: .system)
        return .result(dialog: "Recording started.")
    }
}

struct StopRecordingIntent: AppIntent {
    static let title: LocalizedStringResource = "Stop Recording"
    static let description = IntentDescription("Stop the active GlassAudio recording.")

    @MainActor
    func perform() async throws -> some IntentResult {
        guard let store = IntentRuntime.shared.currentStore() else {
            return .result(dialog: "GlassAudio is not running.")
        }

        await store.stopRecording()
        return .result(dialog: "Recording stopped.")
    }
}

struct ToggleDuckingIntent: AppIntent {
    static let title: LocalizedStringResource = "Set Ducking"
    static let description = IntentDescription("Enable or disable automatic ducking.")

    @Parameter(title: "Enabled")
    var enabled: Bool

    @MainActor
    func perform() async throws -> some IntentResult {
        guard let store = IntentRuntime.shared.currentStore() else {
            return .result(dialog: "GlassAudio is not running.")
        }

        store.setDuckingEnabled(enabled)
        return .result(dialog: enabled ? "Ducking enabled." : "Ducking disabled.")
    }
}

struct GlassAudioShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: StartRecordingIntent(),
            phrases: ["Start recording with \(.applicationName)"],
            shortTitle: "Start Recording",
            systemImageName: "record.circle"
        )

        AppShortcut(
            intent: StopRecordingIntent(),
            phrases: ["Stop recording with \(.applicationName)"],
            shortTitle: "Stop Recording",
            systemImageName: "stop.circle"
        )
    }
}
