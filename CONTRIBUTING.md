# Contributing

GlassAudio is early-stage system software. Keep changes small, reviewable, and clear about whether they affect UI state, Core Audio control, or real-time audio code.

## Local Checks

Run these before opening a pull request:

```bash
swift build
swift test
./script/build_and_run.sh --verify
```

## Engineering Rules

- Keep the menu bar utility honest about what is live versus planned.
- Keep SwiftUI UI, app state, Core Audio control, and real-time DSP in separate layers.
- Do not copy third-party code, comments, assets, driver layouts, or bundle identifiers.
- Prefer tests for volume math, DSP, source matching, persistence, and audio buffer behavior.

## Pull Requests

Use focused PRs with a short summary, validation notes, and screenshots or screen recordings for visible UI changes.
