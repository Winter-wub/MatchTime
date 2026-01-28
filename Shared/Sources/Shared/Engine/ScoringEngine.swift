import Foundation

/// Result of scoring a point
public enum ScoringResult: Sendable, Equatable {
    case pointScored
    case gameWon(winner: Int)
    case matchWon(winner: Int)
}

/// Single source of truth for all game scoring logic
public struct ScoringEngine: Sendable {

    public init() {}

    // MARK: - Public Methods

    /// Score a point for a side
    /// - Parameters:
    ///   - side: The side that scored (0 or 1)
    ///   - match: The match to update (mutated in place)
    /// - Returns: The result of scoring the point
    public func scorePoint(for side: Int, in match: inout Match) -> ScoringResult {
        guard !match.isComplete else { return .pointScored }

        // Save state for undo
        let previousGame = match.currentGame
        let previousGameIndex = match.currentGameIndex

        // Increment score
        match.currentGame.score[side] += 1

        // Update server (pickleball doubles only)
        if match.rules.hasServerTracking {
            updateServer(scoringSide: side, in: &match)
        }

        // Check for game win
        if let gameWinner = checkGameWin(game: match.currentGame, rules: match.rules) {
            match.currentGame.isComplete = true
            match.currentGame.winner = gameWinner

            // Record game won action
            match.history.append(.gameWon(
                winner: gameWinner,
                previousGames: match.games,
                previousGameIndex: previousGameIndex
            ))

            // Check for match win
            if let matchWinner = checkMatchWin(match: match) {
                match.isComplete = true
                match.winner = matchWinner
                match.completedAt = Date()
                match.history.append(.matchWon(winner: matchWinner))
                return .matchWon(winner: matchWinner)
            }

            // Start new game
            var newGame = Game()
            if match.rules.hasServerTracking {
                // Alternate starting server each game
                let lastServingSide = previousGame.servingSide ?? 0
                newGame.servingSide = (lastServingSide + 1) % 2
                newGame.serverNumber = 1
            }
            match.games.append(newGame)
            match.currentGameIndex += 1

            return .gameWon(winner: gameWinner)
        }

        // Just a point scored
        match.history.append(.scorePoint(
            player: side,
            previousGame: previousGame,
            previousGameIndex: previousGameIndex
        ))

        return .pointScored
    }

    /// Check if a game has been won
    /// - Parameters:
    ///   - game: The game to check
    ///   - rules: The scoring rules
    /// - Returns: The winning side (0 or 1), or nil if no winner yet
    public func checkGameWin(game: Game, rules: ScoringRules) -> Int? {
        let score0 = game.score[0]
        let score1 = game.score[1]

        // Check if reached max points (automatic win)
        if score0 >= rules.maxPoints { return 0 }
        if score1 >= rules.maxPoints { return 1 }

        // Check if reached points to win with required margin
        if score0 >= rules.pointsToWin && score0 - score1 >= rules.winByMargin {
            return 0
        }
        if score1 >= rules.pointsToWin && score1 - score0 >= rules.winByMargin {
            return 1
        }

        return nil
    }

    /// Check if the match has been won
    /// - Parameter match: The match to check
    /// - Returns: The winning side (0 or 1), or nil if no winner yet
    public func checkMatchWin(match: Match) -> Int? {
        let wins = match.gamesWon
        let gamesNeeded = match.rules.gamesToWinMatch

        if wins[0] >= gamesNeeded { return 0 }
        if wins[1] >= gamesNeeded { return 1 }

        return nil
    }

    /// Undo the last action
    /// - Parameter match: The match to update (mutated in place)
    /// - Returns: true if undo was successful, false if nothing to undo
    public func undoLastPoint(in match: inout Match) -> Bool {
        guard let lastAction = match.history.popLast() else { return false }

        switch lastAction {
        case .scorePoint(_, let previousGame, let previousGameIndex):
            match.games[previousGameIndex] = previousGame
            match.currentGameIndex = previousGameIndex

        case .gameWon(_, let previousGames, let previousGameIndex):
            match.games = previousGames
            match.currentGameIndex = previousGameIndex

        case .matchWon:
            match.isComplete = false
            match.winner = nil
            match.completedAt = nil
            // Pop the gameWon action too and restore that state
            return undoLastPoint(in: &match)

        case .serverChanged(let previousServingSide, let previousServerNumber):
            match.currentGame.servingSide = previousServingSide
            match.currentGame.serverNumber = previousServerNumber
        }

        return true
    }

    /// Initialize server tracking for a new match (pickleball doubles)
    /// - Parameters:
    ///   - match: The match to update
    ///   - startingSide: The side that serves first (0 or 1, default 0)
    public func initializeServerTracking(in match: inout Match, startingSide: Int = 0) {
        guard match.rules.hasServerTracking else { return }

        // Game starts with specified side serving, server number 2
        // (Server 2 so first side-out switches to other team quickly)
        match.currentGame.servingSide = startingSide
        match.currentGame.serverNumber = 2
    }

    /// Manually set the server (pickleball doubles only)
    /// - Parameters:
    ///   - side: The side that should be serving (0 or 1)
    ///   - number: The server number (1 or 2)
    ///   - match: The match to update
    public func setServer(side: Int, number: Int, in match: inout Match) {
        guard match.rules.hasServerTracking else { return }

        // Save previous state for undo
        let previousServingSide = match.currentGame.servingSide
        let previousServerNumber = match.currentGame.serverNumber

        // Update server
        match.currentGame.servingSide = side
        match.currentGame.serverNumber = number

        // Record action for undo
        match.history.append(.serverChanged(
            previousServingSide: previousServingSide,
            previousServerNumber: previousServerNumber
        ))
    }

    // MARK: - Private Methods

    /// Update server tracking after a point is scored
    private func updateServer(scoringSide: Int, in match: inout Match) {
        guard let servingSide = match.currentGame.servingSide,
              let serverNumber = match.currentGame.serverNumber else { return }

        if scoringSide == servingSide {
            // Serving side scored - they keep serve
            return
        } else {
            // Receiving side scored - side out
            if serverNumber == 1 {
                // First server loses, second server gets it
                match.currentGame.serverNumber = 2
            } else {
                // Second server loses, other side gets serve
                match.currentGame.servingSide = (servingSide + 1) % 2
                match.currentGame.serverNumber = 1
            }
        }
    }
}
