import SwiftUI
import SwiftData
import Shared

@MainActor @Observable
final class MatchViewModel {
    // MARK: - Match State
    var activeMatch: Match?
    var showingSetup = true
    var showingGameComplete = false
    var showingMatchComplete = false
    var lastGameWinner: Int?

    // MARK: - Setup State
    var selectedSport: SportType = .pickleball
    var selectedPlayerCount: PlayerCount = .doubles
    var selectedStartingSide: Int = 0
    var player1Name: String = ""
    var player2Name: String = ""

    // MARK: - Private
    private let engine = ScoringEngine()
    private var modelContext: ModelContext?

    // MARK: - Computed Properties

    var isMatchActive: Bool {
        activeMatch != nil && !showingSetup
    }

    var currentScore: [Int] {
        activeMatch?.currentGame.score ?? [0, 0]
    }

    var displayPlayer1Name: String {
        activeMatch?.players[0].name ?? "Side 1"
    }

    var displayPlayer2Name: String {
        activeMatch?.players[1].name ?? "Side 2"
    }

    var hasServerTracking: Bool {
        activeMatch?.rules.hasServerTracking ?? false
    }

    var servingSide: Int? {
        activeMatch?.currentGame.servingSide
    }

    var serverNumber: Int? {
        activeMatch?.currentGame.serverNumber
    }

    var gamesWon: [Int] {
        activeMatch?.gamesWon ?? [0, 0]
    }

    var currentGameNumber: Int {
        (activeMatch?.currentGameIndex ?? 0) + 1
    }

    var totalGames: Int {
        activeMatch?.rules.gamesPerMatch ?? 1
    }

    var servingPlayerName: String? {
        guard let match = activeMatch,
              match.rules.hasServerTracking,
              let servingSide = match.currentGame.servingSide else {
            return nil
        }
        return match.players[servingSide].name
    }

    /// Returns player 1 name or default for setup display
    var player1NameOrDefault: String {
        player1Name.isEmpty ? "Side 1" : player1Name
    }

    /// Returns player 2 name or default for setup display
    var player2NameOrDefault: String {
        player2Name.isEmpty ? "Side 2" : player2Name
    }

    // MARK: - Setup

    func setModelContext(_ context: ModelContext) {
        self.modelContext = context
    }

    // MARK: - Actions

    func startMatch() {
        let rules = ScoringRules.rules(for: selectedSport, playerCount: selectedPlayerCount)

        var newMatch = Match(
            sportType: selectedSport,
            playerCount: selectedPlayerCount,
            rules: rules,
            players: [
                Player(name: player1Name.isEmpty ? "Side 1" : player1Name),
                Player(name: player2Name.isEmpty ? "Side 2" : player2Name)
            ]
        )

        // Initialize server tracking for pickleball doubles
        if rules.hasServerTracking {
            engine.initializeServerTracking(in: &newMatch, startingSide: selectedStartingSide)
        }

        activeMatch = newMatch
        showingSetup = false
    }

    func scorePoint(for side: Int) {
        guard var currentMatch = activeMatch, !currentMatch.isComplete else { return }

        let result = engine.scorePoint(for: side, in: &currentMatch)
        activeMatch = currentMatch

        switch result {
        case .pointScored:
            break

        case .gameWon(let winner):
            lastGameWinner = winner
            showingGameComplete = true

        case .matchWon(let winner):
            lastGameWinner = winner
            showingMatchComplete = true
            saveMatch(currentMatch)
        }
    }

    func undoLastPoint() {
        guard var currentMatch = activeMatch else { return }

        if engine.undoLastPoint(in: &currentMatch) {
            activeMatch = currentMatch
        }
    }

    func setServer(side: Int, number: Int) {
        guard var currentMatch = activeMatch else { return }

        engine.setServer(side: side, number: number, in: &currentMatch)
        activeMatch = currentMatch
    }

    func dismissGameComplete() {
        showingGameComplete = false
    }

    func endMatch() {
        if let match = activeMatch, match.isComplete {
            saveMatch(match)
        }
        resetState()
    }

    // MARK: - Private Methods

    private func saveMatch(_ match: Match) {
        guard let context = modelContext else { return }
        let persisted = PersistedMatch(from: match)
        context.insert(persisted)
        try? context.save()

        // Send to watchOS via WatchConnectivity
        WatchConnectivityManager.shared.sendMatch(persisted.toDTO())
    }

    private func resetState() {
        activeMatch = nil
        showingSetup = true
        showingGameComplete = false
        showingMatchComplete = false
        lastGameWinner = nil
        selectedStartingSide = 0
        player1Name = ""
        player2Name = ""
    }

    // MARK: - WatchConnectivity Sync

    /// Receive a match from watchOS and save it locally
    func receiveMatchFromWatch(_ dto: PersistedMatchDTO) {
        guard let context = modelContext else { return }

        // Check if match already exists
        let id = dto.id
        let descriptor = FetchDescriptor<PersistedMatch>(
            predicate: #Predicate { $0.id == id }
        )

        if let existing = try? context.fetch(descriptor), !existing.isEmpty {
            // Match already exists, skip
            return
        }

        // Save new match
        let persisted = PersistedMatch(from: dto)
        context.insert(persisted)
        try? context.save()
    }

    /// Delete a match that was deleted on watchOS
    func deleteMatchFromWatch(id: UUID) {
        guard let context = modelContext else { return }

        let descriptor = FetchDescriptor<PersistedMatch>(
            predicate: #Predicate { $0.id == id }
        )

        if let matches = try? context.fetch(descriptor) {
            for match in matches {
                context.delete(match)
            }
            try? context.save()
        }
    }

    /// Get all matches for sync (called when watchOS requests history)
    func getAllMatchesForSync() -> [PersistedMatchDTO] {
        guard let context = modelContext else { return [] }

        let descriptor = FetchDescriptor<PersistedMatch>(
            sortBy: [SortDescriptor(\.completedAt, order: .reverse)]
        )

        guard let matches = try? context.fetch(descriptor) else { return [] }
        return matches.map { $0.toDTO() }
    }

    /// Receive history from watchOS (merge any missing matches)
    func receiveHistoryFromWatch(_ matches: [PersistedMatchDTO]) {
        for dto in matches {
            receiveMatchFromWatch(dto)
        }
    }

    /// Delete a match locally and notify watchOS
    func deleteMatch(_ match: PersistedMatch) {
        guard let context = modelContext else { return }

        let matchId = match.id
        context.delete(match)
        try? context.save()

        // Notify watchOS
        WatchConnectivityManager.shared.sendMatchDeleted(id: matchId)
    }
}
