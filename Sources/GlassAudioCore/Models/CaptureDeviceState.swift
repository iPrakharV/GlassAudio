import Foundation

public struct CaptureDeviceState: Codable, Hashable, Sendable {
    public enum InstallState: String, Codable, Hashable, Sendable {
        case notInstalled
        case installed
        case needsRestart
        case unavailable
    }

    public var installState: InstallState
    public var isActive: Bool
    public var deviceName: String
    public var lastError: String?

    public init(
        installState: InstallState = .notInstalled,
        isActive: Bool = false,
        deviceName: String = "GlassAudio Capture",
        lastError: String? = nil
    ) {
        self.installState = installState
        self.isActive = isActive
        self.deviceName = deviceName
        self.lastError = lastError
    }
}
