# GlassAudio

[![CI](https://github.com/iPrakharV/GlassAudio/actions/workflows/ci.yml/badge.svg)](https://github.com/iPrakharV/GlassAudio/actions/workflows/ci.yml)

GlassAudio is an Apple Silicon-only macOS 26 menu bar utility for precise, modern audio control. The project is built around a native SwiftUI menu bar surface, a small Core Audio control layer, and a clean separation between UI state and future real-time audio routing.

The current build is intentionally honest: master output volume is live, while per-app mixing remains behind a backend boundary until the virtual mixer path is implemented.

## What Is Implemented

- SwiftUI + AppKit menu bar utility with no Dock icon by default.
- Liquid Glass-oriented controls using native SwiftUI glass surfaces.
- Core domain models: `AudioSource`, `MixProfile`, `DuckingRule`, `RecordingSession`, and `CaptureDeviceState`.
- C++ DSP core exposed through a C ABI for gain, pan, and limiter operations.
- Real master output volume control through Core Audio.
- Process-tap backend boundary through `AudioEngine`, currently backed by a deterministic preview implementation for per-app sources.
- Built-in recording and external capture device state flows.
- App Intents for volume, mute, profile switching, recording, and ducking.
- Unit tests for DSP, ducking, persistence, process identity, and ring-buffer behavior.

## Build And Run

```bash
./script/build_and_run.sh
```

The script builds the SwiftPM executable, stages `dist/GlassAudio.app`, and launches it as a foreground macOS app bundle.

## Clean-Room Boundary

GlassAudio is an original implementation. Do not copy third-party source, assets, bundle identifiers, UI structure, build scripts, or driver internals into this repository.

## Current Limits

The menu bar utility can control the Mac's default output volume. Real per-app volume control, process tap capture, and the HAL virtual input bundle still need entitlement-backed implementation and hardware testing.

## Roadmap

- Replace preview source rows with live process tap discovery.
- Implement the virtual mixer path required for real per-app volume control.
- Build the optional `GlassAudio Capture` input device for external recorders.
- Add signed and notarized public release artifacts.

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md) for local checks and engineering rules.
