//
//  ContentView.swift
//  MatchTime
//
//  Created by Wave Prachayawut on 28/1/2569 BE.
//

import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(MatchViewModel.self) private var viewModel
    @Environment(\.modelContext) private var modelContext

    var body: some View {
        TabView {
            NavigationStack {
                if viewModel.showingSetup {
                    SetupView()
                } else {
                    ActiveMatchView()
                }
            }
            .tabItem {
                Label("Match", systemImage: "sportscourt")
            }

            NavigationStack {
                MatchHistoryView()
            }
            .tabItem {
                Label("History", systemImage: "clock")
            }
        }
        .onAppear {
            viewModel.setModelContext(modelContext)
        }
    }
}

#Preview {
    ContentView()
        .environment(MatchViewModel())
        .modelContainer(for: PersistedMatch.self, inMemory: true)
}
