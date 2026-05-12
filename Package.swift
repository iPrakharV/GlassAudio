// swift-tools-version: 6.3
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "GlassAudio",
    platforms: [
        .macOS("26.0")
    ],
    products: [
        .library(
            name: "GlassAudioCore",
            targets: ["GlassAudioCore"]
        ),
        .executable(
            name: "GlassAudio",
            targets: ["GlassAudio"]
        )
    ],
    targets: [
        .target(
            name: "GlassAudioDSP",
            publicHeadersPath: "include"
        ),
        .target(
            name: "GlassAudioCore",
            dependencies: ["GlassAudioDSP"]
        ),
        .executableTarget(
            name: "GlassAudio",
            dependencies: ["GlassAudioCore"]
        ),
        .testTarget(
            name: "GlassAudioCoreTests",
            dependencies: ["GlassAudioCore"]
        ),
    ],
    swiftLanguageModes: [.v6],
    cxxLanguageStandard: .cxx20
)
