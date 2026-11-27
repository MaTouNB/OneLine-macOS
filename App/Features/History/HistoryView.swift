import SwiftUI
import SharedCore

struct HistoryView: View {
    @State private var records: [DailyRecord] = []
    @State private var sentences: [String: Sentence] = [:]

    var body: some View {
        Group {
            if records.isEmpty {
                ContentUnavailableView(
                    "历史会慢慢长出来",
                    systemImage: "calendar",
                    description: Text("每天自动记下今日句子，不急。")
                )
            } else {
                List(records) { record in
                    VStack(alignment: .leading, spacing: 6) {
                        Text(record.dateKey)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        if let s = sentences[record.effectiveSentenceID] {
                            Text(s.english)
                                .font(.body.weight(.medium))
                            Text(s.chinese)
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        } else {
                            Text(record.effectiveSentenceID)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .padding(.vertical, 4)
                }
            }
        }
        .navigationTitle("历史")
        .task { await load() }
    }

    @MainActor
    private func load() async {
        do {
            let file = try await SharedStore.shared.loadHistory()
            records = Array(file.records.prefix(30))
            let repo = try BundledSentenceRepository.loadDefault()
            var map: [String: Sentence] = [:]
            for r in records {
                if let s = try repo.sentence(id: r.effectiveSentenceID) {
                    map[r.effectiveSentenceID] = s
                }
            }
            sentences = map
        } catch {
            records = []
        }
    }
}
