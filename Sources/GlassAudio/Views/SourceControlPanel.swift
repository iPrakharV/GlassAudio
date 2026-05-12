import GlassAudioCore
import SwiftUI

struct SourceControlPanel: View {
    var store: GlassAudioStore
    let source: AudioSource

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack(alignment: .center, spacing: 14) {
                Image(systemName: source.symbolName)
                    .font(.system(size: 34))
                    .foregroundStyle(.secondary)
                    .frame(width: 46)

                VStack(alignment: .leading, spacing: 4) {
                    Text(source.displayName)
                        .font(.title2.weight(.semibold))
                    Text(source.bundleID ?? source.kind.rawValue.capitalized)
                        .font(.callout)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                Toggle("Captured", isOn: Binding(
                    get: { source.isCaptured },
                    set: { store.setCaptured($0, for: source.id) }
                ))
                .toggleStyle(.switch)
            }

            ControlSlider(
                title: "Volume",
                valueText: "\(VolumeMath.displayPercent(for: source.volume))%",
                systemImage: source.isMuted ? "speaker.slash" : "speaker.wave.2",
                value: Binding(
                    get: { source.volume },
                    set: { store.setVolume($0, for: source.id) }
                ),
                range: 0...VolumeMath.maxBoost
            )

            ControlSlider(
                title: "Pan",
                valueText: panLabel(source.pan),
                systemImage: "arrow.left.and.right",
                value: Binding(
                    get: { source.pan },
                    set: { store.setPan($0, for: source.id) }
                ),
                range: -1...1
            )

            HStack {
                LevelMeter(level: source.level)
                    .frame(width: 160, height: 10)

                Text("Peak \(Int(source.level.peak * 100))%")
                    .font(.caption)
                    .foregroundStyle(.secondary)

                Spacer()

                Button {
                    store.setMuted(!source.isMuted, for: source.id)
                } label: {
                    Label(source.isMuted ? "Unmute" : "Mute", systemImage: source.isMuted ? "speaker.wave.2" : "speaker.slash")
                }
                .buttonStyle(.glass)
            }
        }
        .padding(18)
        .glassEffect(.regular, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
    }

    private func panLabel(_ pan: Double) -> String {
        if abs(pan) < 0.01 {
            return "Center"
        }
        return pan < 0 ? "L \(Int(abs(pan) * 100))" : "R \(Int(pan * 100))"
    }
}

private struct ControlSlider: View {
    let title: String
    let valueText: String
    let systemImage: String
    @Binding var value: Double
    let range: ClosedRange<Double>

    var body: some View {
        Grid(alignment: .leadingFirstTextBaseline, horizontalSpacing: 14, verticalSpacing: 8) {
            GridRow {
                Label(title, systemImage: systemImage)
                    .frame(width: 110, alignment: .leading)

                Slider(value: $value, in: range)

                Text(valueText)
                    .monospacedDigit()
                    .foregroundStyle(.secondary)
                    .frame(width: 64, alignment: .trailing)
            }
        }
    }
}
