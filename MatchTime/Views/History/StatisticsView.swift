import SwiftUI

struct StatisticsView: View {
    let matches: [PersistedMatch]

    private var totalMatches: Int {
        matches.count
    }

    private var completedMatches: Int {
        matches.filter { $0.winner != nil }.count
    }

    var body: some View {
        HStack(spacing: 0) {
            StatBox(title: "Total", value: "\(totalMatches)", color: .blue)
            Divider()
            StatBox(title: "Completed", value: "\(completedMatches)", color: .green)
        }
        .frame(height: 80)
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

struct StatBox: View {
    let title: String
    let value: String
    let color: Color

    var body: some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.title)
                .fontWeight(.bold)
                .foregroundStyle(color)
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
    }
}

#Preview {
    StatisticsView(matches: [])
        .padding()
}
