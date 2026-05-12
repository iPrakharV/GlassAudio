# Audio Architecture

GlassAudio has three layers:

1. UI: SwiftUI and AppKit menu bar surfaces.
2. Control plane: Swift models, process identity matching, recording sessions, profile state, and install state.
3. Real-time plane: C++ DSP and a single-producer/single-consumer PCM buffer contract.

The current backend is `MenuBarAudioEngine`, which owns the app-facing lifecycle for the live menu bar control. Future process-tap and mixer backends should stay behind narrow protocols so the UI remains independent from Core Audio details and tests can run without device permissions.

The external device path should remain optional. The app mixer writes Float32 PCM frames into a shared ring buffer. A HAL Audio Server Driver Plug-in reads from that buffer and returns silence when the app is unavailable or underruns.
