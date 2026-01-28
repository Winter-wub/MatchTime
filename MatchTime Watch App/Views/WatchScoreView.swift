import SwiftUI
import Shared

struct WatchScoreView: View {
    @Environment(WatchMatchViewModel.self) private var viewModel

    var body: some View {
        GeometryReader { geometry in
            VStack(spacing: 0) {
                // Side 1 tap area (top half)
                Button {
                    viewModel.scorePoint(for: 0)
                } label: {
                    VStack(spacing: 2) {
                        Text(viewModel.player1Name)
                            .font(.caption2)
                            .foregroundStyle(.secondary)

                        Text("\(viewModel.currentScore[0])")
                            .font(.system(size: 44, weight: .bold, design: .rounded))
                            .foregroundStyle(.primary)

                        // Show serving indicator (non-interactive)
                        if viewModel.servingSide == 0 {
                            Image(systemName: "circle.fill")
                                .font(.system(size: 6))
                                .foregroundStyle(.yellow)
                        }
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(Color.blue.opacity(0.15))
                }
                .buttonStyle(.plain)

                // Center divider with server controls and game info
                HStack(spacing: 4) {
                    if viewModel.hasServerTracking {
                        // Server number button only
                        Button {
                            viewModel.cycleServerNumber()
                        } label: {
                            Text("S\(viewModel.serverNumber ?? 1)")
                                .font(.caption2)
                                .foregroundStyle(.yellow)
                                .padding(.horizontal, 6)
                                .background(.yellow.opacity(0.3), in: Capsule())
                        }
                        .buttonStyle(.plain)
                    } else if viewModel.totalGames > 1 {
                        Text("G\(viewModel.currentGameNumber)")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }

                    Spacer()

                    if viewModel.totalGames > 1 {
                        Text("\(viewModel.gamesWon[0])-\(viewModel.gamesWon[1])")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                }
                .padding(.horizontal, 8)
                .frame(height: 20)
                .background(Color.gray.opacity(0.2))

                // Side 2 tap area (bottom half)
                Button {
                    viewModel.scorePoint(for: 1)
                } label: {
                    VStack(spacing: 2) {
                        // Show serving indicator (non-interactive)
                        if viewModel.servingSide == 1 {
                            Image(systemName: "circle.fill")
                                .font(.system(size: 6))
                                .foregroundStyle(.yellow)
                        }

                        Text("\(viewModel.currentScore[1])")
                            .font(.system(size: 44, weight: .bold, design: .rounded))
                            .foregroundStyle(.primary)

                        Text(viewModel.player2Name)
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(Color.red.opacity(0.15))
                }
                .buttonStyle(.plain)
            }
        }
        .ignoresSafeArea()
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Button {
                    viewModel.undoLastPoint()
                } label: {
                    Image(systemName: "arrow.uturn.backward")
                }
            }

            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    viewModel.endMatch()
                } label: {
                    Image(systemName: "xmark")
                }
            }
        }
        .sheet(isPresented: .init(
            get: { viewModel.showingGameComplete },
            set: { if !$0 { viewModel.dismissGameComplete() } }
        )) {
            WatchGameCompleteView(isMatchComplete: false)
        }
        .sheet(isPresented: .init(
            get: { viewModel.showingMatchComplete },
            set: { if !$0 { viewModel.dismissMatchComplete() } }
        )) {
            WatchGameCompleteView(isMatchComplete: true)
        }
    }

}

#Preview {
    NavigationStack {
        WatchScoreView()
            .environment(WatchMatchViewModel())
    }
}
