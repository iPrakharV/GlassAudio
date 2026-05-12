import GlassAudioCore
import SwiftUI

struct LevelMeter: View {
    let level: AudioLevel

    var body: some View {
        GeometryReader { proxy in
            ZStack(alignment: .leading) {
                Capsule()
                    .fill(.quaternary)

                Capsule()
                    .fill(level.isAudible ? .green : .secondary)
                    .frame(width: proxy.size.width * CGFloat(min(max(level.peak, 0), 1)))
            }
        }
        .accessibilityLabel("Audio level")
        .accessibilityValue("\(Int(level.peak * 100)) percent")
    }
}
