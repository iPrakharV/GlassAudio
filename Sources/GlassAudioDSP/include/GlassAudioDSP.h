#ifndef GLASSAUDIO_DSP_H
#define GLASSAUDIO_DSP_H

#include <stddef.h>

#ifdef __cplusplus
extern "C" {
#endif

typedef struct GlassAudioStereoFrame {
    float left;
    float right;
} GlassAudioStereoFrame;

void glassaudio_apply_gain(GlassAudioStereoFrame* frames, size_t frameCount, float gain);
void glassaudio_apply_pan(GlassAudioStereoFrame* frames, size_t frameCount, float pan);
void glassaudio_apply_gain_pan_limiter(GlassAudioStereoFrame* frames,
                                       size_t frameCount,
                                       float gain,
                                       float pan);
float glassaudio_peak(const GlassAudioStereoFrame* frames, size_t frameCount);

#ifdef __cplusplus
}
#endif

#endif
