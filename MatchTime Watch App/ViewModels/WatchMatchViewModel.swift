import SwiftUI
import SwiftData
import WatchKit
import Shared

@MainActor @Observable
final class WatchMatchViewModel {
    // MARK: - Match State
    var match: Match?
    var showingGameComplete = false
    var showingMatchComplete = false
    var lastGameWinner: Int?

    // MARK: - Setup State
    var selectedSport: SportType = .pickleball
    var selectedPlayerCount: PlayerCount = .doubles
    var selectedStartingSide: Int = 0

    // MARK: - Private
    private let engine = ScoringEngine()
    private let haptics = WKInterfaceDevice.current()
    private var modelContext: ModelContext?

    // MARK: - Setup

    func setModelContext(_ context: ModelContext) {
        self.modelContext = context
    }

    // MARK: - Computed Properties

    var isMatchActive: Bool {
        match != nil
    }

    var currentScore: [Int] {
        match?.currentGame.score ?? [0, 0]
    }

    var player1Name: String {
        match?.players[0].name ?? "Side 1"
    }

    var player2Name: String {
        match?.players[1].name ?? "Side 2"
    }

    var hasServerTracking: Bool {
        match?.rules.hasServerTracking ?? false
    }

    var servingSide: Int? {
        match?.currentGame.servingSide
    }

    var serverNumber: Int? {
        match?.currentGame.serverNumber
    }

    var gamesWon: [Int] {
        match?.gamesWon ?? [0, 0]
    }

    var currentGameNumber: Int {
        (match?.currentGameIndex ?? 0) + 1
    }

    var totalGames: Int {
        match?.rules.gamesPerMatch ?? 1
    }

    // MARK: - Actions

    func startMatch() {
        let rules = ScoringRules.rules(for: selectedSport, playerCount: selectedPlayerCount)

        var newMatch = Match(
            sportType: selectedSport,
            playerCount: selectedPlayerCount,
            rules: rules,
            players: [
                Player(name: "Side 1"),
                Player(name: "Side 2")
            ]
        )

        // Initialize server tracking for pickleball doubles
        if rules.hasServerTracking {
            engine.initializeServerTracking(in: &newMatch, startingSide: selectedStartingSide)
        }

        match = newMatch
        haptics.play(.click)
    }

    func scorePoint(for side: Int) {
        guard var currentMatch = match, !currentMatch.isComplete else { return }

        let result = engine.scorePoint(for: side, in: &currentMatch)
        match = currentMatch

        switch result {
        case .pointScored:
            haptics.play(.click)

        case .gameWon(let winner):
            haptics.play(.success)
            lastGameWinner = winner
            showingGameComplete = true

        case .matchWon(let winner):
            haptics.play(.success)
            lastGameWinner = winner
            showingMatchComplete = true
        }
    }

    func undoLastPoint() {
        guard var currentMatch = match else { return }

        if engine.undoLastPoint(in: &currentMatch) {
            match = currentMatch
            haptics.play(.click)
        }
    }

    func setServer(side: Int, number: Int) {
        guard var currentMatch = match else { return }

        engine.setServer(side: side, number: number, in: &currentMatch)
        match = currentMatch
        haptics.play(.click)
    }

    /// Cycle server number (1 -> 2 -> 1)
    func cycleServerNumber() {
        guard let currentNumber = serverNumber else { return }
        let newNumber = currentNumber == 1 ? 2 : 1
        setServer(side: servingSide ?? 0, number: newNumber)
    }

    /// Switch serving side
    func switchServingSide() {
        guard let currentSide = servingSide else { return }
        let newSide = (currentSide + 1) % 2
        setServer(side: newSide, number: serverNumber ?? 1)
    }

    func endMatch() {
        // Save completed match before clearing
        if let completedMatch = match, completedMatch.isComplete {
            saveMatch(completedMatch)
        }

        match = nil
        showingGameComplete = false
        showingMatchComplete = false
        lastGameWinner = nil
        selectedStartingSide = 0
    }

    func dismissGameComplete() {
        showingGameComplete = false
    }

    func dismissMatchComplete() {
        showingMatchComplete = false
        endMatch()
    }

    // MARK: - Private Methods

    private func saveMatch(_ match: Match) {
        guard let context = modelContext else { return }
        let persisted = WatchPersistedMatch(from: match)
        context.insert(persisted)
        try? context.save()

        // Send to iOS via WatchConnectivity
        WatchConnectivityManager.shared.sendMatch(persisted.toDTO())
    }

    // MARK: - WatchConnectivity Sync

    /// Receive a match from iOS and save it locally
    func receiveMatchFromiOS(_ dto: PersistedMatchDTO) {
        guard let context = modelContext else { return }

        // Check if match already exists
        let id = dto.id
        let descriptor = FetchDescriptor<WatchPersistedMatch>(
            predicate: #Predicate { $0.id == id }
        )

        if let existing = try? context.fetch(descriptor), !existing.isEmpty {
            // Match already exists, skip
            return
        }

        // Save new match
        let persisted = WatchPersistedMatch(from: dto)
        context.insert(persisted)
        try? context.save()
    }

    /// Delete a match that was deleted on iOS
    func deleteMatchFromiOS(id: UUID) {
        guard let context = modelContext else { return }

        let descriptor = FetchDescriptor<WatchPersistedMatch>(
            predicate: #Predicate { $0.id == id }
        )

        if let matches = try? context.fetch(descriptor) {
            for match in matches {
                context.delete(match)
            }
            try? context.save()
        }
    }

    /// Get all matches for sync (called when iOS requests history)
    func getAllMatchesForSync() -> [PersistedMatchDTO] {
        guard let context = modelContext else { return [] }

        let descriptor = FetchDescriptor<WatchPersistedMatch>(
            sortBy: [SortDescriptor(\.completedAt, order: .reverse)]
        )

        guard let matches = try? context.fetch(descriptor) else { return [] }
        return matches.map { $0.toDTO() }
    }

    /// Receive history from iOS (merge any missing matches)
    func receiveHistoryFromiOS(_ matches: [PersistedMatchDTO]) {
        for dto in matches {
            receiveMatchFromiOS(dto)
        }
    }

    /// Delete a match locally and notify iOS
    func deleteMatch(_ match: WatchPersistedMatch) {
        guard let context = modelContext else { return }

        let matchId = match.id
        context.delete(match)
        try? context.save()

        // Notify iOS
        WatchConnectivityManager.shared.sendMatchDeleted(id: matchId)
    }
}
