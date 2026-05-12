# Security Policy

GlassAudio interacts with system audio, optional capture permissions, and future helper or driver components. Treat permission prompts, install flows, and audio-device state changes as security-sensitive.

## Supported Versions

The project is pre-release. Security fixes target the `main` branch until tagged releases exist.

## Reporting

Please open a private security advisory on GitHub for vulnerabilities or permission bypass concerns. Avoid posting sensitive proof-of-concept details in public issues.

## Scope

Security-sensitive areas include:

- system audio capture permission handling
- virtual input device installation and removal
- helper process boundaries
- shared memory or ring-buffer transport
- automation permissions for media apps
