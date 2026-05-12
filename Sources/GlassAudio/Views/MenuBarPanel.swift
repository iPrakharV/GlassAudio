import GlassAudioCore
import SwiftUI

struct MenuBarPanel: View {
    var store: GlassAudioStore

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Label("GlassAudio", systemImage: "slider.horizontal.3")
                    .font(.headline)
                Spacer()
                Text("Menu Bar")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            OutputVolumeControl(store: store)

            BackendNotice(message: store.engineStatus.message)

            Divider()

            HStack {
                Button {
                    Task { await store.refresh() }
                } label: {
                    Label("Refresh", systemImage: "arrow.clockwise")
                }
                .buttonStyle(.glass)

                SettingsLink {
                    Label("Settings", systemImage: "gear")
                }
                .buttonStyle(.glass)

                Spacer()

                Button("Quit") {
                    NSApplication.shared.terminate(nil)
                }
            }
        }
        .padding(16)
    }
}

private struct OutputVolumeControl: View {
    var store: GlassAudioStore

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Label(store.systemOutputDeviceName, systemImage: "speaker.wave.2")
                    .lineLimit(1)
                Spacer()
                Text("\(Int((store.systemOutputVolume * 100).rounded()))%")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .monospacedDigit()
            }

            Slider(
                value: Binding(
                    get: { store.systemOutputVolume },
                    set: { store.setSystemOutputVolume($0) }
                ),
                in: 0...1
            )
            .disabled(!store.isSystemOutputVolumeAvailable)

            if let error = store.systemOutputVolumeError {
                Text(error)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(10)
        .glassEffect(.regular, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
    }
}

private struct BackendNotice: View {
    let message: String

    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: "info.circle")
                .foregroundStyle(.secondary)
            Text(message)
                .font(.callout)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(10)
        .glassEffect(.regular, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
    }
}
