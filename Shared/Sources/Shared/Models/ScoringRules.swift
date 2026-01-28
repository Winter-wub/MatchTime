import Foundation

/// Sport-specific scoring rules
public struct ScoringRules: Codable, Sendable, Equatable {
    /// Points needed to win a game
    public let pointsToWin: Int

    /// Minimum margin required to win (usually 2)
    public let winByMargin: Int

    /// Maximum points cap (e.g., 30 for badminton, 15 for pickleball)
    public let maxPoints: Int

    /// Number of games in a match (e.g., 3 for best-of-3)
    public let gamesPerMatch: Int

    /// Whether server tracking is enabled (pickleball doubles only)
    public let hasServerTracking: Bool

    public init(
        pointsToWin: Int,
        winByMargin: Int,
        maxPoints: Int,
        gamesPerMatch: Int,
        hasServerTracking: Bool
    ) {
        self.pointsToWin = pointsToWin
        self.winByMargin = winByMargin
        self.maxPoints = maxPoints
        self.gamesPerMatch = gamesPerMatch
        self.hasServerTracking = hasServerTracking
    }

    /// Get scoring rules for a specific sport and player count
    public static func rules(for sport: SportType, playerCount: PlayerCount) -> ScoringRules {
        switch sport {
        case .badminton:
            // Badminton: 21 points, win by 2, max 30, best of 3 games
            return ScoringRules(
                pointsToWin: 21,
                winByMargin: 2,
                maxPoints: 30,
                gamesPerMatch: 3,
                hasServerTracking: false
            )

        case .pickleball:
            // Pickleball: 11 points, win by 2, max 15, 1 game
            // Server tracking only for doubles
            return ScoringRules(
                pointsToWin: 11,
                winByMargin: 2,
                maxPoints: 15,
                gamesPerMatch: 1,
                hasServerTracking: playerCount.isDoubles
            )
        }
    }

    /// Number of games needed to win the match
    public var gamesToWinMatch: Int {
        (gamesPerMatch / 2) + 1
    }
}
