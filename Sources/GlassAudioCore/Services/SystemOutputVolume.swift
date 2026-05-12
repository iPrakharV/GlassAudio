import CoreAudio
import Foundation

public protocol OutputVolumeControlling: Sendable {
    func currentDeviceName() throws -> String
    func currentVolume() throws -> Double
    func setVolume(_ volume: Double) throws
}

public enum SystemOutputVolumeError: LocalizedError, Sendable {
    case noDefaultOutputDevice
    case volumeUnavailable
    case coreAudio(OSStatus)

    public var errorDescription: String? {
        switch self {
        case .noDefaultOutputDevice:
            return "No default output device is available."
        case .volumeUnavailable:
            return "The default output device does not expose a writable master volume."
        case .coreAudio(let status):
            return "Core Audio returned status \(status)."
        }
    }
}

public struct SystemOutputVolume: OutputVolumeControlling {
    public init() {}

    public func currentDeviceName() throws -> String {
        let deviceID = try defaultOutputDeviceID()
        var address = AudioObjectPropertyAddress(
            mSelector: kAudioObjectPropertyName,
            mScope: kAudioObjectPropertyScopeGlobal,
            mElement: kAudioObjectPropertyElementMain
        )

        guard AudioObjectHasProperty(deviceID, &address) else {
            return "Mac Output"
        }

        var name: Unmanaged<CFString>?
        var size = UInt32(MemoryLayout<Unmanaged<CFString>?>.size)
        let status = AudioObjectGetPropertyData(deviceID, &address, 0, nil, &size, &name)
        guard status == noErr else {
            throw SystemOutputVolumeError.coreAudio(status)
        }

        return name?.takeRetainedValue() as String? ?? "Mac Output"
    }

    public func currentVolume() throws -> Double {
        let deviceID = try defaultOutputDeviceID()
        let master = volumeAddress(element: kAudioObjectPropertyElementMain)

        if hasProperty(master, on: deviceID) {
            return try readVolume(master, on: deviceID)
        }

        let channelVolumes = try [1, 2]
            .map { volumeAddress(element: AudioObjectPropertyElement($0)) }
            .filter { hasProperty($0, on: deviceID) }
            .map { try readVolume($0, on: deviceID) }

        guard !channelVolumes.isEmpty else {
            throw SystemOutputVolumeError.volumeUnavailable
        }

        return channelVolumes.reduce(0, +) / Double(channelVolumes.count)
    }

    public func setVolume(_ volume: Double) throws {
        let deviceID = try defaultOutputDeviceID()
        let master = volumeAddress(element: kAudioObjectPropertyElementMain)
        let scalar = Float32(min(max(volume, 0), 1))

        if hasProperty(master, on: deviceID), isSettable(master, on: deviceID) {
            try writeVolume(scalar, to: master, on: deviceID)
            return
        }

        let channelAddresses = [1, 2]
            .map { volumeAddress(element: AudioObjectPropertyElement($0)) }
            .filter { hasProperty($0, on: deviceID) && isSettable($0, on: deviceID) }

        guard !channelAddresses.isEmpty else {
            throw SystemOutputVolumeError.volumeUnavailable
        }

        for address in channelAddresses {
            try writeVolume(scalar, to: address, on: deviceID)
        }
    }

    private func readVolume(_ address: AudioObjectPropertyAddress, on deviceID: AudioObjectID) throws -> Double {
        var mutableAddress = address
        var volume = Float32(0)
        var size = UInt32(MemoryLayout<Float32>.size)
        let status = AudioObjectGetPropertyData(deviceID, &mutableAddress, 0, nil, &size, &volume)
        guard status == noErr else {
            throw SystemOutputVolumeError.coreAudio(status)
        }

        return Double(volume)
    }

    private func writeVolume(_ volume: Float32, to address: AudioObjectPropertyAddress, on deviceID: AudioObjectID) throws {
        var mutableAddress = address
        var scalar = volume
        let size = UInt32(MemoryLayout<Float32>.size)
        let status = AudioObjectSetPropertyData(deviceID, &mutableAddress, 0, nil, size, &scalar)
        guard status == noErr else {
            throw SystemOutputVolumeError.coreAudio(status)
        }
    }

    private func defaultOutputDeviceID() throws -> AudioObjectID {
        var deviceID = AudioObjectID(kAudioObjectUnknown)
        var size = UInt32(MemoryLayout<AudioObjectID>.size)
        var address = AudioObjectPropertyAddress(
            mSelector: kAudioHardwarePropertyDefaultOutputDevice,
            mScope: kAudioObjectPropertyScopeGlobal,
            mElement: kAudioObjectPropertyElementMain
        )

        let status = AudioObjectGetPropertyData(AudioObjectID(kAudioObjectSystemObject), &address, 0, nil, &size, &deviceID)
        guard status == noErr else {
            throw SystemOutputVolumeError.coreAudio(status)
        }
        guard deviceID != kAudioObjectUnknown else {
            throw SystemOutputVolumeError.noDefaultOutputDevice
        }
        return deviceID
    }

    private func volumeAddress(element: AudioObjectPropertyElement) -> AudioObjectPropertyAddress {
        AudioObjectPropertyAddress(
            mSelector: kAudioDevicePropertyVolumeScalar,
            mScope: kAudioDevicePropertyScopeOutput,
            mElement: element
        )
    }

    private func hasProperty(_ address: AudioObjectPropertyAddress, on deviceID: AudioObjectID) -> Bool {
        var mutableAddress = address
        return AudioObjectHasProperty(deviceID, &mutableAddress)
    }

    private func isSettable(_ address: AudioObjectPropertyAddress, on deviceID: AudioObjectID) -> Bool {
        var mutableAddress = address
        var settable = DarwinBoolean(false)
        let status = AudioObjectIsPropertySettable(deviceID, &mutableAddress, &settable)
        return status == noErr && settable.boolValue
    }
}
