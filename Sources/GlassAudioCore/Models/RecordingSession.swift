import Foundation

public struct RecordingSession: Identifiable, Codable, Hashable, Sendable {
    public enum Mode: String, Codable, Hashable, Sendable, CaseIterable {
        case system
        case selectedApplications
        case allExceptSelected
    }

    public enum State: String, Codable, Hashable, Sendable {
        case idle
        case recording
        case paused
        case finished
        case failed
    }

    public var id: UUID
    public var mode: Mode
    public var selectedSourceIDs: Set<UUID>
    public var state: State
    public var startedAt: Date?
    public var endedAt: Date?
    public var destinationURL: URL?

    public init(
        id: UUID = UUID(),
        mode: Mode = .system,
        selectedSourceIDs: Set<UUID> = [],
        state: State = .idle,
        startedAt: Date? = nil,
        endedAt: Date? = nil,
        destinationURL: URL? = nil
    ) {
        self.id = id
        self.mode = mode
        self.selectedSourceIDs = selectedSourceIDs
        self.state = state
        self.startedAt = startedAt
        self.endedAt = endedAt
        self.destinationURL = destinationURL
    }
}
