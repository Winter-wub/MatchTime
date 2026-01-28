import SwiftUI
import SwiftData
import Shared

struct WatchHistoryView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(WatchMatchViewModel.self) private var viewModel
    @Query(sort: \WatchPersistedMatch.completedAt, order: .reverse) private var matches: [WatchPersistedMatch]

    var body: some View {
        List {
            if matches.isEmpty {
                Text("No matches yet")
                    .foregroundStyle(.secondary)
            } else {
                ForEach(matches) { match in
                    WatchMatchRowView(match: match)
                }
                .onDelete(perform: deleteMatches)
            }
        }
        .navigationTitle("History")
    }

    private func deleteMatches(at offsets: IndexSet) {
        for index in offsets {
            let match = matches[index]
            let matchId = match.id
            modelContext.delete(match)

            // Notify iOS about the deletion
            WatchConnectivityManager.shared.sendMatchDeleted(id: matchId)
        }
        try? modelContext.save()
    }
}

struct WatchMatchRowView: View {
    let match: WatchPersistedMatch

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Image(systemName: match.sportType.iconName)
                    .foregroundStyle(.secondary)
                Text(match.sportType.displayName)
                    .font(.caption2)
            }

            Text(match.scoreDisplay)
                .font(.headline)

            if let winnerName = match.winnerName {
                Text("\(winnerName) won")
                    .font(.caption2)
                    .foregroundStyle(.green)
            }

            if let completedAt = match.completedAt {
                Text(completedAt, style: .relative)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    NavigationStack {
        WatchHistoryView()
            .environment(WatchMatchViewModel())
    }
    .modelContainer(for: WatchPersistedMatch.self, inMemory: true)
}
