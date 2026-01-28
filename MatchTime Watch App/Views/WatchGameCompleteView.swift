import SwiftUI
import Shared

struct WatchGameCompleteView: View {
    @Environment(WatchMatchViewModel.self) private var viewModel
    @Environment(\.dismiss) private var dismiss

    let isMatchComplete: Bool

    var body: some View {
        VStack(spacing: 12) {
            if isMatchComplete {
                Image(systemName: "trophy.fill")
                    .font(.system(size: 36))
                    .foregroundStyle(.yellow)

                Text("Match Complete!")
                    .font(.headline)

                if let winner = viewModel.lastGameWinner {
                    Text("\(winner == 0 ? viewModel.player1Name : viewModel.player2Name) Wins!")
                        .font(.title3)
                        .fontWeight(.bold)
                }

                Button("New Match") {
                    dismiss()
                }
                .buttonStyle(.borderedProminent)
                .tint(.green)

            } else {
                Image(systemName: "flag.checkered")
                    .font(.system(size: 36))
                    .foregroundStyle(.green)

                Text("Game!")
                    .font(.headline)

                if let winner = viewModel.lastGameWinner {
                    Text("\(winner == 0 ? viewModel.player1Name : viewModel.player2Name)")
                        .font(.title3)

                    Text("Games: \(viewModel.gamesWon[0]) - \(viewModel.gamesWon[1])")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Button("Continue") {
                    dismiss()
                }
                .buttonStyle(.borderedProminent)
            }
        }
        .padding()
    }
}

#Preview("Game Complete") {
    WatchGameCompleteView(isMatchComplete: false)
        .environment(WatchMatchViewModel())
}

#Preview("Match Complete") {
    WatchGameCompleteView(isMatchComplete: true)
        .environment(WatchMatchViewModel())
}
