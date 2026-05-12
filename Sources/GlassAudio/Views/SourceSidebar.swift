import GlassAudioCore
import SwiftUI

struct SourceSidebar: View {
    let sources: [AudioSource]
    @Binding var selectedID: UUID?

    var body: some View {
        List(selection: $selectedID) {
            Section("Sources") {
                ForEach(sources) { source in
                    SourceRow(source: source)
                        .tag(source.id)
                }
            }
        }
        .listStyle(.sidebar)
    }
}

private struct SourceRow: View {
    let source: AudioSource

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: source.symbolName)
                .foregroundStyle(source.isMuted ? .tertiary : .secondary)
                .frame(width: 18)

            VStack(alignment: .leading, spacing: 2) {
                Text(source.displayName)
                    .lineLimit(1)

                Text(source.kind.rawValue.capitalized)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }

            Spacer()

            LevelMeter(level: source.level)
                .frame(width: 34, height: 8)
        }
    }
}
