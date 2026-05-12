import GlassAudioCore
import SwiftUI

struct CaptureDevicePanel: View {
    var store: GlassAudioStore

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Label(store.captureDeviceState.deviceName, systemImage: "recordingtape")
                    .font(.headline)

                Spacer()

                Button {
                    Task { await store.installCaptureDevice() }
                } label: {
                    Label("Install", systemImage: "square.and.arrow.down")
                }
                .buttonStyle(.glass)

                Button {
                    Task { await store.uninstallCaptureDevice() }
                } label: {
                    Label("Remove", systemImage: "trash")
                }
                .buttonStyle(.glass)
            }

            Text(captureText)
                .font(.callout)
                .foregroundStyle(.secondary)
        }
        .padding(18)
        .glassEffect(.regular, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
    }

    private var captureText: String {
        switch store.captureDeviceState.installState {
        case .notInstalled:
            return PermissionGuide.virtualDeviceInstall
        case .installed:
            return "The external input is installed and available to apps."
        case .needsRestart:
            return "Install staged. Restart Core Audio or reboot before external apps can see the device."
        case .unavailable:
            return store.captureDeviceState.lastError ?? "The capture device is unavailable."
        }
    }
}
