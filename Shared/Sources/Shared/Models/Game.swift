import Foundation

/// Represents a single game within a match
public struct Game: Codable, Identifiable, Sendable, Equatable {
    public let id: UUID

    /// Score for each side: [side0Score, side1Score]
    public var score: [Int]

    /// Which side is currently serving (0 or 1). Used for pickleball doubles.
    public var servingSide: Int?

    /// Server number (1 or 2) for doubles second server rule
    public var serverNumber: Int?

    /// Whether the game is complete
    public var isComplete: Bool

    /// Winner of the game (0 or 1), nil if not complete
    public var winner: Int?

    public init(
        id: UUID = UUID(),
        score: [Int] = [0, 0],
        servingSide: Int? = nil,
        serverNumber: Int? = nil,
        isComplete: Bool = false,
        winner: Int? = nil
    ) {
        self.id = id
        self.score = score
        self.servingSide = servingSide
        self.serverNumber = serverNumber
        self.isComplete = isComplete
        self.winner = winner
    }

    /// Get formatted score string
    /// - For regular games: "21-19"
    /// - For pickleball doubles with server tracking: "0-0-2" (serving side's score first)
    public func formattedScore(hasServerTracking: Bool) -> String {
        if hasServerTracking, let serving = servingSide, let serverNum = serverNumber {
            // In pickleball doubles, score is announced from server's perspective
            if serving == 0 {
                return "\(score[0])-\(score[1])-\(serverNum)"
            } else {
                return "\(score[1])-\(score[0])-\(serverNum)"
            }
        }
        return "\(score[0])-\(score[1])"
    }
}
