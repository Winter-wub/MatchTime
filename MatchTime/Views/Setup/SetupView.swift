import SwiftUI
import Shared

struct SetupView: View {
    @Environment(MatchViewModel.self) private var viewModel

    var body: some View {
        @Bindable var vm = viewModel

        Form {
            Section("Sport") {
                Picker("Sport", selection: $vm.selectedSport) {
                    ForEach(SportType.allCases) { sport in
                        Label(sport.displayName, systemImage: sport.iconName)
                            .tag(sport)
                    }
                }
                .pickerStyle(.segmented)
            }

            Section("Players") {
                Picker("Player Count", selection: $vm.selectedPlayerCount) {
                    ForEach(PlayerCount.allCases) { count in
                        Text(count.displayName)
                            .tag(count)
                    }
                }
                .pickerStyle(.segmented)
            }

            Section("Starting Side") {
                Picker("Who starts?", selection: $vm.selectedStartingSide) {
                    Text(vm.player1NameOrDefault).tag(0)
                    Text(vm.player2NameOrDefault).tag(1)
                }
                .pickerStyle(.segmented)
            }

            Section("Names (Optional)") {
                TextField("Side 1 Name", text: $vm.player1Name)
                    .textContentType(.name)
                TextField("Side 2 Name", text: $vm.player2Name)
                    .textContentType(.name)
            }

            if vm.selectedSport == .pickleball && vm.selectedPlayerCount == .doubles {
                Section {
                    HStack {
                        Image(systemName: "info.circle")
                            .foregroundStyle(.blue)
                        Text("Server tracking enabled for Pickleball Doubles")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
            }

            Section {
                Button {
                    viewModel.startMatch()
                } label: {
                    HStack {
                        Spacer()
                        Label("Start Match", systemImage: "play.fill")
                            .fontWeight(.semibold)
                        Spacer()
                    }
                }
                .buttonStyle(.borderedProminent)
                .listRowBackground(Color.clear)
            }
        }
        .navigationTitle("New Match")
    }
}

#Preview {
    NavigationStack {
        SetupView()
            .environment(MatchViewModel())
    }
}
