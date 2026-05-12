import GlassAudioCore
import SwiftUI

struct SettingsView: View {
    var store: GlassAudioStore

    var body: some View {
        Form {
            Section("Permissions") {
                Text(PermissionGuide.audioCaptureUsage)
                    .foregroundStyle(.secondary)
            }

            Section("Backend") {
                LabeledContent("Engine", value: store.engineStatus.backendName)
                LabeledContent("Bundle ID", value: "com.ourcompany.GlassAudio")
                LabeledContent("Minimum macOS", value: "26.0")
                LabeledContent("Architecture", value: "arm64")
            }

            Section("Capture Device") {
                Text(PermissionGuide.virtualDeviceInstall)
                    .foregroundStyle(.secondary)
                HStack {
                    Button("Install") {
                        Task { await store.installCaptureDevice() }
                    }
                    Button("Remove") {
                        Task { await store.uninstallCaptureDevice() }
                    }
                }
            }
        }
        .formStyle(.grouped)
        .padding()
        .frame(width: 520)
    }
}
