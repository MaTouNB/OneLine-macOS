import SwiftUI
import SharedCore

struct FavoritesView: View {
    @State private var items: [(FavoriteRecord, Sentence)] = []
    @State private var query = ""

    var filtered: [(FavoriteRecord, Sentence)] {
        guard !query.isEmpty else { return items }
        let q = query.lowercased()
        return items.filter {
            $0.1.english.lowercased().contains(q)
                || $0.1.chinese.contains(query)
                || ($0.1.phrase?.lowercased().contains(q) ?? false)
        }
    }

    var body: some View {
        Group {
            if items.isEmpty {
                ContentUnavailableView(
                    "收藏会慢慢长出来，不急",
                    systemImage: "heart",
                    description: Text("在今日页或中号小组件里点一下心形即可。")
                )
            } else {
                List {
                    ForEach(filtered, id: \.0.sentenceID) { pair in
                        VStack(alignment: .leading, spacing: 6) {
                            Text(pair.1.english)
                                .font(.body.weight(.medium))
                            Text(pair.1.chinese)
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                        .padding(.vertical, 4)
                    }
                }
            }
        }
        .navigationTitle("收藏")
        .searchable(text: $query, prompt: "搜索英文、中文或短语")
        .task { await load() }
    }

    @MainActor
    private func load() async {
        do {
            let favs = try await SharedStore.shared.allFavorites()
            let repo = try BundledSentenceRepository.loadDefault()
            var result: [(FavoriteRecord, Sentence)] = []
            for f in favs {
                if let s = try repo.sentence(id: f.sentenceID) {
                    result.append((f, s))
                }
            }
            items = result
        } catch {
            items = []
        }
    }
}
