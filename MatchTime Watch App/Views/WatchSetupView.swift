import SwiftUI
import Shared

struct WatchSetupView: View {
    @Environment(WatchMatchViewModel.self) private var viewModel

    var body: some View {
        @Bindable var vm = viewModel

        List {
            Section("Sport") {
                ForEach(SportType.allCases) { sport in
                    Button {
                        vm.selectedSport = sport
                    } label: {
                        HStack {
                            Image(systemName: sport.iconName)
                            Text(sport.displayName)
                            Spacer()
                            if vm.selectedSport == sport {
                                Image(systemName: "checkmark")
                                    .foregroundStyle(.green)
                            }
                        }
                    }
                }
            }

            Section("Players") {
                ForEach(PlayerCount.allCases) { count in
                    Button {
                        vm.selectedPlayerCount = count
                    } label: {
                        HStack {
                            Text(count.displayName)
                            Spacer()
                            if vm.selectedPlayerCount == count {
                                Image(systemName: "checkmark")
                                    .foregroundStyle(.green)
                            }
                        }
                    }
                }
            }

            Section("Starting Side") {
                Button {
                    vm.selectedStartingSide = 0
                } label: {
                    HStack {
                        Text("Side 1")
                        Spacer()
                        if vm.selectedStartingSide == 0 {
                            Image(systemName: "checkmark")
                                .foregroundStyle(.green)
                        }
                    }
                }

                Button {
                    vm.selectedStartingSide = 1
                } label: {
                    HStack {
                        Text("Side 2")
                        Spacer()
                        if vm.selectedStartingSide == 1 {
                            Image(systemName: "checkmark")
                                .foregroundStyle(.green)
                        }
                    }
                }
            }

            Section {
                Button {
                    viewModel.startMatch()
                } label: {
                    HStack {
                        Spacer()
                        Text("Start Match")
                            .fontWeight(.semibold)
                        Spacer()
                    }
                }
                .listItemTint(.green)
            }
        }
        .navigationTitle("New Match")
    }
}

#Preview {
    NavigationStack {
        WatchSetupView()
            .environment(WatchMatchViewModel())
    }
}
