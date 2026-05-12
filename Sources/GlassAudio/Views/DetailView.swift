import GlassAudioCore
import SwiftUI

struct DetailView: View {
    var store: GlassAudioStore
    let selectedSource: AudioSource?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                StatusStrip(store: store)

                if let selectedSource {
                    SourceControlPanel(store: store, source: selectedSource)
                } else {
                    EmptyStateView()
                }

                RecordingPanel(store: store)
                CaptureDevicePanel(store: store)
            }
            .padding(24)
        }
        .backgroundExtensionEffect()
    }
}

private struct StatusStrip: View {
    var store: GlassAudioStore

    var body: some View {
        HStack(spacing: 12) {
            StatusTile(
                title: store.engineStatus.backendName,
                value: store.engineStatus.isRunning ? "Online" : "Idle",
                systemImage: "waveform.path.ecg"
            )
            StatusTile(
                title: "Profile",
                value: store.selectedProfile.name,
                systemImage: store.selectedProfile.symbolName
            )
            StatusTile(
                title: "Ducking",
                value: store.duckingDecision.shouldDuck ? "\(Int(store.duckingDecision.gain * 100))%" : "Clear",
                systemImage: "arrow.down.forward.and.arrow.up.backward"
            )
        }
    }
}

private struct StatusTile: View {
    let title: String
    let value: String
    let systemImage: String

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: systemImage)
                .font(.title3)
                .foregroundStyle(.secondary)

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Text(value)
                    .font(.headline)
                    .lineLimit(1)
            }

            Spacer(minLength: 0)
        }
        .padding(14)
        .frame(maxWidth: .infinity, minHeight: 72)
        .glassEffect(.regular.interactive(), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
    }
}

private struct EmptyStateView: View {
    var body: some View {
        ContentUnavailableView(
            "No Source Selected",
            systemImage: "waveform",
            description: Text("Choose a source in the sidebar to inspect controls.")
        )
        .frame(maxWidth: .infinity, minHeight: 260)
    }
}
