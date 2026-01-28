import SwiftData
import Foundation
import Shared

/// SwiftData model for persisting completed matches on watchOS
@Model
final class WatchPersistedMatch {
    @Attribute(.unique) var id: UUID
    var sportTypeRaw: String
    var playerCountRaw: String
    var player1Name: String
    var player2Name: String
    var player1GamesWon: Int
    var player2GamesWon: Int
    var winner: Int?
    var startedAt: Date
    var completedAt: Date?
    var matchData: Data

    init(from match: Match) {
        self.id = match.id
        self.sportTypeRaw = match.sportType.rawValue
        self.playerCountRaw = match.playerCount.rawValue
        self.player1Name = match.players[0].name
        self.player2Name = match.players[1].name
        let gamesWon = match.gamesWon
        self.player1GamesWon = gamesWon[0]
        self.player2GamesWon = gamesWon[1]
        self.winner = match.winner
        self.startedAt = match.startedAt
        self.completedAt = match.completedAt
        self.matchData = (try? JSONEncoder().encode(match)) ?? Data()
    }

    var sportType: SportType {
        SportType(rawValue: sportTypeRaw) ?? .badminton
    }

    var playerCount: PlayerCount {
        PlayerCount(rawValue: playerCountRaw) ?? .singles
    }

    func toMatch() -> Match? {
        try? JSONDecoder().decode(Match.self, from: matchData)
    }

    var winnerName: String? {
        guard let winner else { return nil }
        return winner == 0 ? player1Name : player2Name
    }

    var scoreDisplay: String {
        "\(player1GamesWon) - \(player2GamesWon)"
    }

    var displayName: String {
        "\(sportType.displayName) \(playerCount.displayName)"
    }

    // MARK: - DTO Conversion

    /// Convert to DTO for WatchConnectivity transfer
    func toDTO() -> PersistedMatchDTO {
        PersistedMatchDTO(
            id: id,
            sportTypeRaw: sportTypeRaw,
            playerCountRaw: playerCountRaw,
            player1Name: player1Name,
            player2Name: player2Name,
            player1GamesWon: player1GamesWon,
            player2GamesWon: player2GamesWon,
            winner: winner,
            startedAt: startedAt,
            completedAt: completedAt,
            matchData: matchData
        )
    }

    /// Initialize from DTO received via WatchConnectivity
    convenience init(from dto: PersistedMatchDTO) {
        self.init(
            id: dto.id,
            sportTypeRaw: dto.sportTypeRaw,
            playerCountRaw: dto.playerCountRaw,
            player1Name: dto.player1Name,
            player2Name: dto.player2Name,
            player1GamesWon: dto.player1GamesWon,
            player2GamesWon: dto.player2GamesWon,
            winner: dto.winner,
            startedAt: dto.startedAt,
            completedAt: dto.completedAt,
            matchData: dto.matchData
        )
    }

    /// Private memberwise init for DTO conversion
    private init(
        id: UUID,
        sportTypeRaw: String,
        playerCountRaw: String,
        player1Name: String,
        player2Name: String,
        player1GamesWon: Int,
        player2GamesWon: Int,
        winner: Int?,
        startedAt: Date,
        completedAt: Date?,
        matchData: Data
    ) {
        self.id = id
        self.sportTypeRaw = sportTypeRaw
        self.playerCountRaw = playerCountRaw
        self.player1Name = player1Name
        self.player2Name = player2Name
        self.player1GamesWon = player1GamesWon
        self.player2GamesWon = player2GamesWon
        self.winner = winner
        self.startedAt = startedAt
        self.completedAt = completedAt
        self.matchData = matchData
    }
}
