#include "GlassAudioDSP.h"

#include <algorithm>
#include <cmath>

namespace {
float clampSample(float value) {
    return std::max(-1.0f, std::min(1.0f, value));
}

float clampPan(float pan) {
    return std::max(-1.0f, std::min(1.0f, pan));
}
}

void glassaudio_apply_gain(GlassAudioStereoFrame* frames, size_t frameCount, float gain) {
    if (frames == nullptr || frameCount == 0) {
        return;
    }

    for (size_t index = 0; index < frameCount; ++index) {
        frames[index].left = clampSample(frames[index].left * gain);
        frames[index].right = clampSample(frames[index].right * gain);
    }
}

void glassaudio_apply_pan(GlassAudioStereoFrame* frames, size_t frameCount, float pan) {
    if (frames == nullptr || frameCount == 0) {
        return;
    }

    const float clampedPan = clampPan(pan);
    const float leftGain = clampedPan > 0.0f ? 1.0f - clampedPan : 1.0f;
    const float rightGain = clampedPan < 0.0f ? 1.0f + clampedPan : 1.0f;
    const float crossfeed = std::abs(clampedPan) * 0.25f;

    for (size_t index = 0; index < frameCount; ++index) {
        const float left = frames[index].left;
        const float right = frames[index].right;

        if (clampedPan > 0.0f) {
            frames[index].left = clampSample(left * leftGain);
            frames[index].right = clampSample(right + (left * crossfeed));
        } else if (clampedPan < 0.0f) {
            frames[index].left = clampSample(left + (right * crossfeed));
            frames[index].right = clampSample(right * rightGain);
        }
    }
}

void glassaudio_apply_gain_pan_limiter(GlassAudioStereoFrame* frames,
                                       size_t frameCount,
                                       float gain,
                                       float pan) {
    glassaudio_apply_pan(frames, frameCount, pan);
    glassaudio_apply_gain(frames, frameCount, gain);
}

float glassaudio_peak(const GlassAudioStereoFrame* frames, size_t frameCount) {
    if (frames == nullptr || frameCount == 0) {
        return 0.0f;
    }

    float peak = 0.0f;
    for (size_t index = 0; index < frameCount; ++index) {
        peak = std::max(peak, std::abs(frames[index].left));
        peak = std::max(peak, std::abs(frames[index].right));
    }
    return peak;
}
