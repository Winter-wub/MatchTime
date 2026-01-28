import SwiftUI
import SwiftData
import Shared

struct WatchContentView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(WatchMatchViewModel.self) private var viewModel

    var body: some View {
        NavigationStack {
            if viewModel.isMatchActive {
                WatchScoreView()
            } else {
                WatchSetupView()
                    .toolbar {
                        ToolbarItem(placement: .topBarTrailing) {
                            NavigationLink {
                                WatchHistoryView()
                            } label: {
                                Image(systemName: "clock.arrow.circlepath")
                            }
                        }
                    }
            }
        }
        .onAppear {
            viewModel.setModelContext(modelContext)
        }
    }
}
