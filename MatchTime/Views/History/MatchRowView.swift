import SwiftUI
import Shared

struct MatchRowView: View {
    let match: PersistedMatch

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            // Header: Sport type and date
            HStack {
                Label(match.displayName, systemImage: match.sportType.iconName)
                    .font(.caption)
                    .foregroundStyle(.white)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color.accentColor)
                    .clipShape(Capsule())

                Spacer()

                if let date = match.completedAt {
                    Text(date, style: .date)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }

            // Players
            HStack {
                Text(match.player1Name)
                    .fontWeight(match.winner == 0 ? .bold : .regular)
                    .foregroundStyle(match.winner == 0 ? .primary : .secondary)

                Text("vs")
                    .foregroundStyle(.tertiary)

                Text(match.player2Name)
                    .fontWeight(match.winner == 1 ? .bold : .regular)
                    .foregroundStyle(match.winner == 1 ? .primary : .secondary)

                Spacer()
            }

            // Score
            HStack {
                Text(match.scoreDisplay)
                    .font(.title2)
                    .fontWeight(.semibold)

                if let winnerName = match.winnerName {
                    Spacer()
                    HStack(spacing: 4) {
                        Image(systemName: "trophy.fill")
                            .foregroundStyle(.yellow)
                        Text(winnerName)
                    }
                    .font(.caption)
                    .foregroundStyle(.secondary)
                }
            }
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    List {
        MatchRowView(match: PersistedMatch(from: Match(
            sportType: .badminton,
            playerCount: .singles,
            rules: ScoringRules.rules(for: .badminton, playerCount: .singles),
            players: [Player(name: "Alice"), Player(name: "Bob")],
            isComplete: true,
            winner: 0,
            completedAt: Date()
        )))
    }
}
