# Audio Architecture

GlassAudio has three layers:

1. UI and automation: SwiftUI, AppKit, and App Intents.
2. Control plane: Swift models, process identity matching, recording sessions, profile state, and install state.
3. Real-time plane: C++ DSP and a single-producer/single-consumer PCM buffer contract.

The primary backend is `ProcessTapAudioEngine`, which owns the app-facing process tap boundary. The public `AudioEngine` protocol keeps the UI independent from Core Audio details and lets tests run without device permissions.

The external device path should remain optional. The app mixer writes Float32 PCM frames into a shared ring buffer. A HAL Audio Server Driver Plug-in reads from that buffer and returns silence when the app is unavailable or underruns.
