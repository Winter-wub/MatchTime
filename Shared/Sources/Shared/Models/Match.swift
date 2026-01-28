import Foundation

/// Top-level container for entire match state
public struct Match: Codable, Identifiable, Sendable {
    public let id: UUID
    public let sportType: SportType
    public let playerCount: PlayerCount
    public let rules: ScoringRules
    public var players: [Player]
    public var games: [Game]
    public var currentGameIndex: Int
    public var isComplete: Bool
    public var winner: Int?
    public let startedAt: Date
    public var completedAt: Date?
    public var history: [MatchAction]

    public init(
        id: UUID = UUID(),
        sportType: SportType,
        playerCount: PlayerCount,
        rules: ScoringRules,
        players: [Player],
        games: [Game] = [],
        currentGameIndex: Int = 0,
        isComplete: Bool = false,
        winner: Int? = nil,
        startedAt: Date = Date(),
        completedAt: Date? = nil,
        history: [MatchAction] = []
    ) {
        self.id = id
        self.sportType = sportType
        self.playerCount = playerCount
        self.rules = rules
        self.players = players
        self.games = games.isEmpty ? [Game()] : games
        self.currentGameIndex = currentGameIndex
        self.isComplete = isComplete
        self.winner = winner
        self.startedAt = startedAt
        self.completedAt = completedAt
        self.history = history
    }

    /// Get the current game being played
    public var currentGame: Game {
        get { games[currentGameIndex] }
        set { games[currentGameIndex] = newValue }
    }

    /// Count of games won by each side
    public var gamesWon: [Int] {
        var wins = [0, 0]
        for game in games where game.isComplete {
            if let gameWinner = game.winner {
                wins[gameWinner] += 1
            }
        }
        return wins
    }

    /// Display name combining sport and player count
    public var displayName: String {
        "\(sportType.displayName) \(playerCount.displayName)"
    }
}
