import Foundation

/// Represents an undoable action for match history tracking
public enum MatchAction: Codable, Sendable {
    /// A point was scored
    case scorePoint(player: Int, previousGame: Game, previousGameIndex: Int)

    /// A game was won
    case gameWon(winner: Int, previousGames: [Game], previousGameIndex: Int)

    /// The match was won
    case matchWon(winner: Int)

    /// Server was manually changed (Pickleball doubles only)
    case serverChanged(previousServingSide: Int?, previousServerNumber: Int?)
}
