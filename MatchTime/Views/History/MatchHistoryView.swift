import SwiftUI
import SwiftData
import Shared

struct MatchHistoryView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \PersistedMatch.completedAt, order: .reverse) private var allMatches: [PersistedMatch]

    @State private var selectedSport: SportType?

    private var filteredMatches: [PersistedMatch] {
        if let sport = selectedSport {
            return allMatches.filter { $0.sportType == sport }
        }
        return allMatches
    }

    var body: some View {
        List {
            // Statistics section
            if !allMatches.isEmpty {
                Section {
                    StatisticsView(matches: filteredMatches)
                        .listRowInsets(EdgeInsets())
                        .listRowBackground(Color.clear)
                }
            }

            // Filter picker
            Section {
                Picker("Filter by Sport", selection: $selectedSport) {
                    Text("All Sports").tag(SportType?.none)
                    ForEach(SportType.allCases) { sport in
                        Label(sport.displayName, systemImage: sport.iconName)
                            .tag(SportType?.some(sport))
                    }
                }
            }

            // Match list
            Section("Matches") {
                if filteredMatches.isEmpty {
                    ContentUnavailableView {
                        Label("No Matches", systemImage: "sportscourt")
                    } description: {
                        Text("Completed matches will appear here")
                    }
                } else {
                    ForEach(filteredMatches) { match in
                        MatchRowView(match: match)
                    }
                    .onDelete(perform: deleteMatches)
                }
            }
        }
        .navigationTitle("History")
        .toolbar {
            if !filteredMatches.isEmpty {
                EditButton()
            }
        }
    }

    private func deleteMatches(at offsets: IndexSet) {
        for index in offsets {
            let match = filteredMatches[index]
            let matchId = match.id
            modelContext.delete(match)

            // Notify watchOS about the deletion
            WatchConnectivityManager.shared.sendMatchDeleted(id: matchId)
        }
        try? modelContext.save()
    }
}

#Preview {
    NavigationStack {
        MatchHistoryView()
    }
    .modelContainer(for: PersistedMatch.self, inMemory: true)
}
