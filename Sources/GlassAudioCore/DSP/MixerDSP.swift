import Foundation
import GlassAudioDSP

public struct StereoFrame: Equatable, Sendable {
    public var left: Float
    public var right: Float

    public init(left: Float, right: Float) {
        self.left = left
        self.right = right
    }
}

public enum MixerDSP {
    public static func process(frames: [StereoFrame], gain: Double, pan: Double) -> [StereoFrame] {
        var cFrames = frames.map { GlassAudioStereoFrame(left: $0.left, right: $0.right) }
        cFrames.withUnsafeMutableBufferPointer { buffer in
            glassaudio_apply_gain_pan_limiter(
                buffer.baseAddress,
                buffer.count,
                Float(VolumeMath.clampVolume(gain)),
                Float(VolumeMath.clampPan(pan))
            )
        }
        return cFrames.map { StereoFrame(left: $0.left, right: $0.right) }
    }

    public static func peak(frames: [StereoFrame]) -> Float {
        var cFrames = frames.map { GlassAudioStereoFrame(left: $0.left, right: $0.right) }
        return cFrames.withUnsafeMutableBufferPointer { buffer in
            glassaudio_peak(buffer.baseAddress, buffer.count)
        }
    }
}
