//
//  MatchTimeApp.swift
//  MatchTime Watch App
//
//  Created by Wave Prachayawut on 28/1/2569 BE.
//

import SwiftUI
import SwiftData
import Shared

@main
struct MatchTime_Watch_AppApp: App {
    @State private var viewModel = WatchMatchViewModel()
    private let connectivityManager = WatchConnectivityManager.shared

    init() {
        // Activate WatchConnectivity on app launch
        connectivityManager.activate()
    }

    var body: some Scene {
        WindowGroup {
            WatchContentView()
                .environment(viewModel)
                .onAppear {
                    setupConnectivityCallbacks()
                }
        }
        .modelContainer(for: WatchPersistedMatch.self)
    }

    private func setupConnectivityCallbacks() {
        // Handle incoming matches from iOS
        connectivityManager.onMatchReceived = { dto in
            Task { @MainActor in
                viewModel.receiveMatchFromiOS(dto)
            }
        }

        // Handle match deletions from iOS
        connectivityManager.onMatchDeleted = { id in
            Task { @MainActor in
                viewModel.deleteMatchFromiOS(id: id)
            }
        }

        // Provide history when requested by iOS
        connectivityManager.onHistoryRequested = {
            viewModel.getAllMatchesForSync()
        }

        // Handle history response (when watchOS requests from iOS)
        connectivityManager.onHistoryReceived = { matches in
            Task { @MainActor in
                viewModel.receiveHistoryFromiOS(matches)
            }
        }
    }
}
