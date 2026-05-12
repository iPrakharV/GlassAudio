import Foundation

public struct ProcessIdentity: Codable, Hashable, Sendable {
    public var processID: Int32
    public var bundleID: String?
    public var executableName: String

    public init(processID: Int32, bundleID: String?, executableName: String) {
        self.processID = processID
        self.bundleID = bundleID
        self.executableName = executableName
    }

    public func matches(source: AudioSource) -> Bool {
        if let sourceBundleID = source.bundleID, let bundleID {
            return sourceBundleID.caseInsensitiveCompare(bundleID) == .orderedSame
        }

        if let sourcePID = source.processID {
            return sourcePID == processID
        }

        return source.displayName.caseInsensitiveCompare(executableName) == .orderedSame
    }
}
