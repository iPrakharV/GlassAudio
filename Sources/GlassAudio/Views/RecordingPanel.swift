import GlassAudioCore
import SwiftUI

struct RecordingPanel: View {
    var store: GlassAudioStore

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Label("Built-in Recorder", systemImage: "record.circle")
                    .font(.headline)

                Spacer()

                RecordingButton(store: store)
            }

            Picker("Mode", selection: Binding(
                get: { store.recordingSession.mode },
                set: { store.setRecordingMode($0) }
            )) {
                Text("System").tag(RecordingSession.Mode.system)
                Text("Selected Apps").tag(RecordingSession.Mode.selectedApplications)
                Text("All Except Selected").tag(RecordingSession.Mode.allExceptSelected)
            }
            .pickerStyle(.segmented)

            Text(recordingStatus)
                .font(.callout)
                .foregroundStyle(.secondary)
        }
        .padding(18)
        .glassEffect(.regular, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
    }

    private var recordingStatus: String {
        switch store.recordingSession.state {
        case .idle:
            return "Ready to capture process-tap output into a local recording."
        case .recording:
            return "Recording started."
        case .paused:
            return "Recording paused."
        case .finished:
            return "Recording finished."
        case .failed:
            return "Recording failed."
        }
    }
}

struct RecordingButton: View {
    var store: GlassAudioStore

    var body: some View {
        Button {
            Task {
                if store.recordingSession.state == .recording {
                    await store.stopRecording()
                } else {
                    await store.startRecording(mode: store.recordingSession.mode)
                }
            }
        } label: {
            Label(store.recordingSession.state == .recording ? "Stop" : "Record", systemImage: store.recordingSession.state == .recording ? "stop.fill" : "record.circle")
        }
        .buttonStyle(.glassProminent)
        .tint(store.recordingSession.state == .recording ? .red : .accentColor)
    }
}
