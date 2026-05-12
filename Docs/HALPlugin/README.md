# GlassAudio Capture HAL Plug-in

The optional virtual input device is intentionally separated from the SwiftUI app.

## Contract

- Device name: `GlassAudio Capture`
- Bundle prefix: `com.ourcompany.GlassAudio`
- Stream format: Float32 PCM, stereo, host-selected sample rate
- Read behavior: copy frames from the app-owned shared ring buffer
- Failure behavior: output silence on underrun, app exit, or permission failure
- Install behavior: explicit user action only
- Uninstall behavior: explicit user action that removes the driver and documents any Core Audio restart requirement

## Implementation Notes

Build this as a clean-room Audio Server Driver Plug-in based on Apple documentation, first-party samples, and original tests. Do not derive object IDs, custom properties, comments, or plug-in structure from third-party code.
