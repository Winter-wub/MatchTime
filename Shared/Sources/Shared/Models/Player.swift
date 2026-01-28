import Foundation

/// Represents a player or team
public struct Player: Codable, Identifiable, Sendable, Equatable {
    public let id: UUID
    public var name: String

    public init(id: UUID = UUID(), name: String) {
        self.id = id
        self.name = name
    }
}
