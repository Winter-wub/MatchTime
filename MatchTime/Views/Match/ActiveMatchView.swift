import SwiftUI
import Shared

struct ActiveMatchView: View {
    @Environment(MatchViewModel.self) private var viewModel

    var body: some View {
        VStack(spacing: 24) {
            // Sport and game info header
            if let match = viewModel.activeMatch {
                VStack(spacing: 4) {
                    Label(match.displayName, systemImage: match.sportType.iconName)
                        .font(.headline)

                    if match.rules.gamesPerMatch > 1 {
                        Text("Game \(viewModel.currentGameNumber) of \(viewModel.totalGames)")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                }
            }

            // Score cards
            HStack(spacing: 16) {
                ScoreCardView(sideIndex: 0)
                ScoreCardView(sideIndex: 1)
            }
            .padding(.horizontal)

            // Games won (for best of 3)
            if viewModel.totalGames > 1 {
                HStack(spacing: 16) {
                    Text("Games")
                        .foregroundStyle(.secondary)
                    Text("\(viewModel.gamesWon[0]) - \(viewModel.gamesWon[1])")
                        .fontWeight(.semibold)
                }
                .font(.title3)
            }

            // Server control (Pickleball doubles only)
            if viewModel.hasServerTracking {
                serverControlMenu
            }

            Spacer()

            // Undo button
            Button {
                viewModel.undoLastPoint()
            } label: {
                Label("Undo Last Point", systemImage: "arrow.uturn.backward")
            }
            .buttonStyle(.bordered)
            .padding(.bottom)
        }
        .padding()
        .navigationTitle("Match")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("End") {
                    viewModel.endMatch()
                }
            }
        }
        .alert("Game Complete!", isPresented: .init(
            get: { viewModel.showingGameComplete },
            set: { if !$0 { viewModel.dismissGameComplete() } }
        )) {
            Button("Continue") {
                viewModel.dismissGameComplete()
            }
        } message: {
            if let winner = viewModel.lastGameWinner {
                let name = winner == 0 ? viewModel.displayPlayer1Name : viewModel.displayPlayer2Name
                Text("\(name) wins the game!\n\nGames: \(viewModel.gamesWon[0]) - \(viewModel.gamesWon[1])")
            }
        }
        .alert("Match Complete!", isPresented: .init(
            get: { viewModel.showingMatchComplete },
            set: { _ in }
        )) {
            Button("Done") {
                viewModel.endMatch()
            }
        } message: {
            if let winner = viewModel.lastGameWinner {
                let name = winner == 0 ? viewModel.displayPlayer1Name : viewModel.displayPlayer2Name
                Text("\(name) wins the match!\n\nFinal Score: \(viewModel.gamesWon[0]) - \(viewModel.gamesWon[1])")
            }
        }
    }
}

extension ActiveMatchView {
    @ViewBuilder
    private var serverControlMenu: some View {
        HStack(spacing: 12) {
            Text("Server")
                .font(.caption)
                .foregroundStyle(.secondary)

            Picker("Server", selection: Binding(
                get: { viewModel.serverNumber ?? 1 },
                set: { viewModel.setServer(side: viewModel.servingSide ?? 0, number: $0) }
            )) {
                Text("S1").tag(1)
                Text("S2").tag(2)
            }
            .pickerStyle(.segmented)
            .frame(width: 100)
        }
        .padding()
        .background(.yellow.opacity(0.1), in: RoundedRectangle(cornerRadius: 12))
    }
}

#Preview {
    NavigationStack {
        ActiveMatchView()
            .environment(MatchViewModel())
    }
}
