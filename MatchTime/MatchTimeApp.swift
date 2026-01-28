//
//  MatchTimeApp.swift
//  MatchTime
//
//  Created by Wave Prachayawut on 28/1/2569 BE.
//

import SwiftUI
import SwiftData
import Shared

@main
struct MatchTimeApp: App {
    @State private var viewModel = MatchViewModel()
    private let connectivityManager = WatchConnectivityManager.shared

    init() {
        // Activate WatchConnectivity on app launch
        connectivityManager.activate()
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(viewModel)
                .onAppear {
                    setupConnectivityCallbacks()
                }
        }
        .modelContainer(for: PersistedMatch.self)
    }

    private func setupConnectivityCallbacks() {
        // Handle incoming matches from watchOS
        connectivityManager.onMatchReceived = { dto in
            Task { @MainActor in
                viewModel.receiveMatchFromWatch(dto)
            }
        }

        // Handle match deletions from watchOS
        connectivityManager.onMatchDeleted = { id in
            Task { @MainActor in
                viewModel.deleteMatchFromWatch(id: id)
            }
        }

        // Provide history when requested by watchOS
        connectivityManager.onHistoryRequested = {
            viewModel.getAllMatchesForSync()
        }

        // Handle history response (when iOS requests from watchOS)
        connectivityManager.onHistoryReceived = { matches in
            Task { @MainActor in
                viewModel.receiveHistoryFromWatch(matches)
            }
        }
    }
}
