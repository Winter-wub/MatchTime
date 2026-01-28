import SwiftUI

struct ScoreCardView: View {
    @Environment(MatchViewModel.self) private var viewModel

    let sideIndex: Int

    private var isServing: Bool {
        viewModel.servingSide == sideIndex
    }

    private var playerName: String {
        sideIndex == 0 ? viewModel.displayPlayer1Name : viewModel.displayPlayer2Name
    }

    private var score: Int {
        viewModel.currentScore[sideIndex]
    }

    private var cardColor: Color {
        sideIndex == 0 ? .blue : .red
    }

    var body: some View {
        Button {
            viewModel.scorePoint(for: sideIndex)
        } label: {
            VStack(spacing: 12) {
                // Player name
                Text(playerName)
                    .font(.headline)
                    .foregroundStyle(.primary)

                // Score
                Text("\(score)")
                    .font(.system(size: 72, weight: .bold, design: .rounded))
                    .foregroundStyle(.primary)

                // Server indicator
                if viewModel.hasServerTracking {
                    if isServing, let serverNum = viewModel.serverNumber {
                        HStack(spacing: 4) {
                            Image(systemName: "circle.fill")
                                .font(.system(size: 8))
                            Text("Server \(serverNum)")
                        }
                        .font(.caption)
                        .foregroundStyle(.yellow)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Color.black.opacity(0.3))
                        .clipShape(Capsule())
                    } else {
                        Text(" ")
                            .font(.caption)
                            .padding(.vertical, 4)
                    }
                }

                Text("Tap to score")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 32)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(cardColor.opacity(0.15))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(cardColor, lineWidth: 2)
            )
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    HStack {
        ScoreCardView(sideIndex: 0)
        ScoreCardView(sideIndex: 1)
    }
    .padding()
    .environment(MatchViewModel())
}
