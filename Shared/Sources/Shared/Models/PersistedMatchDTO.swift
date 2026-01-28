import Foundation

/// Data Transfer Object for syncing matches between iOS and watchOS via WatchConnectivity
public struct PersistedMatchDTO: Codable, Sendable {
    public let id: UUID
    public let sportTypeRaw: String
    public let playerCountRaw: String
    public let player1Name: String
    public let player2Name: String
    public let player1GamesWon: Int
    public let player2GamesWon: Int
    public let winner: Int?
    public let startedAt: Date
    public let completedAt: Date?
    public let matchData: Data

    public init(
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

    /// Convert to dictionary for WatchConnectivity transfer
    public func toDictionary() -> [String: Any] {
        var dict: [String: Any] = [
            "id": id.uuidString,
            "sportTypeRaw": sportTypeRaw,
            "playerCountRaw": playerCountRaw,
            "player1Name": player1Name,
            "player2Name": player2Name,
            "player1GamesWon": player1GamesWon,
            "player2GamesWon": player2GamesWon,
            "startedAt": startedAt.timeIntervalSince1970,
            "matchData": matchData.base64EncodedString()
        ]

        if let winner {
            dict["winner"] = winner
        }
        if let completedAt {
            dict["completedAt"] = completedAt.timeIntervalSince1970
        }

        return dict
    }

    /// Initialize from dictionary received via WatchConnectivity
    public init?(from dictionary: [String: Any]) {
        guard
            let idString = dictionary["id"] as? String,
            let id = UUID(uuidString: idString),
            let sportTypeRaw = dictionary["sportTypeRaw"] as? String,
            let playerCountRaw = dictionary["playerCountRaw"] as? String,
            let player1Name = dictionary["player1Name"] as? String,
            let player2Name = dictionary["player2Name"] as? String,
            let player1GamesWon = dictionary["player1GamesWon"] as? Int,
            let player2GamesWon = dictionary["player2GamesWon"] as? Int,
            let startedAtInterval = dictionary["startedAt"] as? TimeInterval,
            let matchDataString = dictionary["matchData"] as? String,
            let matchData = Data(base64Encoded: matchDataString)
        else {
            return nil
        }

        self.id = id
        self.sportTypeRaw = sportTypeRaw
        self.playerCountRaw = playerCountRaw
        self.player1Name = player1Name
        self.player2Name = player2Name
        self.player1GamesWon = player1GamesWon
        self.player2GamesWon = player2GamesWon
        self.winner = dictionary["winner"] as? Int
        self.startedAt = Date(timeIntervalSince1970: startedAtInterval)
        self.matchData = matchData

        if let completedAtInterval = dictionary["completedAt"] as? TimeInterval {
            self.completedAt = Date(timeIntervalSince1970: completedAtInterval)
        } else {
            self.completedAt = nil
        }
    }

    // MARK: - Computed Properties

    public var sportType: SportType {
        SportType(rawValue: sportTypeRaw) ?? .badminton
    }

    public var playerCount: PlayerCount {
        PlayerCount(rawValue: playerCountRaw) ?? .singles
    }

    public var winnerName: String? {
        guard let winner else { return nil }
        return winner == 0 ? player1Name : player2Name
    }

    public var scoreDisplay: String {
        "\(player1GamesWon) - \(player2GamesWon)"
    }

    public var displayName: String {
        "\(sportType.displayName) \(playerCount.displayName)"
    }
}
