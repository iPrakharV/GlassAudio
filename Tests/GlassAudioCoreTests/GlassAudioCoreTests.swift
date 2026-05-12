import Foundation
import GlassAudioCore
import Testing

@Test func volumeMathClampsBoostAndPan() {
    #expect(VolumeMath.clampVolume(-1) == 0)
    #expect(VolumeMath.clampVolume(3) == 2)
    #expect(VolumeMath.clampPan(-2) == -1)
    #expect(VolumeMath.clampPan(2) == 1)
}

@Test func mixerAppliesLimiter() {
    let frames = [
        StereoFrame(left: 0.75, right: -0.75),
        StereoFrame(left: 0.25, right: -0.25)
    ]

    let processed = MixerDSP.process(frames: frames, gain: 2, pan: 0)

    #expect(processed[0].left == 1)
    #expect(processed[0].right == -1)
    #expect(processed[1].left == 0.5)
    #expect(processed[1].right == -0.5)
}

@Test func duckingRuleTriggersForActiveMeetingSource() {
    let rule = DuckingRule(triggerBundleIDs: ["us.zoom.xos"], targetGain: 0.2, threshold: 0.05)
    let sources = [
        AudioSource(kind: .application, bundleID: "com.apple.Music", displayName: "Music", level: AudioLevel(peak: 0.4, rms: 0.2)),
        AudioSource(kind: .application, bundleID: "us.zoom.xos", displayName: "Zoom", level: AudioLevel(peak: 0.1, rms: 0.08))
    ]

    let decision = DuckingProcessor.decision(for: sources, rule: rule)

    #expect(decision.shouldDuck)
    #expect(decision.gain == 0.2)
}

@Test func mixProfileRoundTripsThroughJSON() throws {
    let profile = MixProfile.recording
    let data = try JSONEncoder().encode(profile)
    let decoded = try JSONDecoder().decode(MixProfile.self, from: data)

    #expect(decoded.name == profile.name)
    #expect(decoded.duckingRule.isEnabled == false)
}

@Test func processIdentityMatchesBundleBeforePID() {
    let source = AudioSource(
        kind: .application,
        processID: 42,
        bundleID: "com.example.App",
        displayName: "Example"
    )
    let identity = ProcessIdentity(processID: 100, bundleID: "com.example.App", executableName: "Other")

    #expect(identity.matches(source: source))
}

@Test func audioRingBufferWrapsWithoutAllocatingPastCapacity() {
    var ring = AudioRingBuffer(capacity: 4)

    #expect(ring.write([1, 2, 3]) == 3)
    #expect(ring.read(count: 2) == [1, 2])
    #expect(ring.write([4, 5, 6]) == 3)
    #expect(ring.read(count: 4) == [3, 4, 5, 6])
    #expect(ring.readableSamples == 0)
}

@MainActor
@Test func storeRefreshesOutputVolumeMetadata() async {
    let output = FakeOutputVolume(deviceName: "Studio Display", volume: 0.42)
    let store = GlassAudioStore(engine: ProcessTapAudioEngine(sources: []), outputVolume: output)

    await store.start()

    #expect(store.systemOutputDeviceName == "Studio Display")
    #expect(store.systemOutputVolume == 0.42)
    #expect(store.isSystemOutputVolumeAvailable)
    #expect(store.systemOutputVolumeError == nil)
}

@MainActor
@Test func storeDisablesOutputVolumeWhenCoreAudioFails() async {
    let output = FakeOutputVolume(
        deviceName: "Unavailable Output",
        volume: 0.5,
        readError: SystemOutputVolumeError.volumeUnavailable
    )
    let store = GlassAudioStore(engine: ProcessTapAudioEngine(sources: []), outputVolume: output)

    await store.start()

    #expect(!store.isSystemOutputVolumeAvailable)
    #expect(store.systemOutputVolumeError == "The default output device does not expose a writable master volume.")
}

@MainActor
@Test func storeWritesOutputVolumeThroughController() async {
    let output = FakeOutputVolume(deviceName: "MacBook Speakers", volume: 0.25)
    let store = GlassAudioStore(engine: ProcessTapAudioEngine(sources: []), outputVolume: output)

    await store.start()
    store.setSystemOutputVolume(0.8)

    #expect(output.writtenVolumes == [0.8])
    #expect(store.systemOutputVolume == 0.8)
    #expect(store.isSystemOutputVolumeAvailable)
}

final class FakeOutputVolume: @unchecked Sendable, OutputVolumeControlling {
    let deviceName: String
    var volume: Double
    var writtenVolumes: [Double] = []
    var readError: (any Error)?
    var writeError: (any Error)?

    init(
        deviceName: String,
        volume: Double,
        readError: (any Error)? = nil,
        writeError: (any Error)? = nil
    ) {
        self.deviceName = deviceName
        self.volume = volume
        self.readError = readError
        self.writeError = writeError
    }

    func currentDeviceName() throws -> String {
        deviceName
    }

    func currentVolume() throws -> Double {
        if let readError {
            throw readError
        }
        return volume
    }

    func setVolume(_ volume: Double) throws {
        if let writeError {
            throw writeError
        }
        self.volume = volume
        writtenVolumes.append(volume)
    }
}
