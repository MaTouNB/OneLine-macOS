import SwiftUI
import SharedCore

struct TodayView: View {
    @State private var sentence: Sentence = SentenceService.makeFallback().sentence()
    @State private var isFavorite = false
    @State private var loadError: String?
    @StateObject private var speech = SpeechService.shared
    /// 深层链接要求自动朗读
    var autoSpeak: Bool = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                HStack {
                    Text(dateLabel)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    Spacer()
                    Text(sentence.categoryLabel)
                        .font(.caption.weight(.medium))
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(.quaternary.opacity(0.5), in: Capsule())
                    Text(sentence.difficultyLabel)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(.quaternary.opacity(0.35), in: Capsule())
                }

                Text(sentence.english)
                    .font(.system(.title, design: .rounded, weight: .medium))
                    .textSelection(.enabled)
                    .fixedSize(horizontal: false, vertical: true)

                Text(sentence.chinese)
                    .font(.title3)
                    .foregroundStyle(.secondary)
                    .textSelection(.enabled)

                if let phrase = sentence.phrase {
                    HStack(spacing: 8) {
                        Text(phrase)
                            .font(.subheadline.weight(.medium))
                        if let meaning = sentence.phraseMeaning {
                            Text(meaning)
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(.quaternary.opacity(0.5), in: Capsule())
                }

                if let example = sentence.example {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("例句")
                            .font(.caption)
                            .foregroundStyle(.tertiary)
                        Text(example)
                            .font(.body)
                            .foregroundStyle(.secondary)
                        if let ec = sentence.exampleChinese {
                            Text(ec)
                                .font(.subheadline)
                                .foregroundStyle(.tertiary)
                        }
                    }
                }

                HStack(spacing: 12) {
                    Button {
                        speech.toggleEnglish(sentence.english)
                    } label: {
                        Label(
                            speech.isSpeaking ? "停止" : "发音",
                            systemImage: speech.isSpeaking ? "stop.fill" : "speaker.wave.2.fill"
                        )
                    }
                    .buttonStyle(.borderedProminent)

                    Button {
                        toggleFavorite()
                    } label: {
                        Label(
                            isFavorite ? "已收藏" : "收藏",
                            systemImage: isFavorite ? "heart.fill" : "heart"
                        )
                    }
                    .buttonStyle(.bordered)

                    ShareLink(item: shareText) {
                        Label("分享", systemImage: "square.and.arrow.up")
                    }
                    .buttonStyle(.bordered)
                }

                if let loadError {
                    Text(loadError)
                        .font(.caption)
                        .foregroundStyle(.orange)
                }

                Spacer(minLength: 0)
            }
            .padding(28)
            .frame(maxWidth: 640, alignment: .leading)
        }
        .navigationTitle("今日")
        .task {
            await reload()
            if autoSpeak {
                speech.speakEnglish(sentence.english)
            }
        }
        .onChange(of: autoSpeak) { _, shouldSpeak in
            if shouldSpeak {
                speech.speakEnglish(sentence.english)
            }
        }
    }

    private var dateLabel: String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "zh_CN")
        f.dateFormat = "M月d日 EEEE"
        return f.string(from: Date())
    }

    private var shareText: String {
        "\(sentence.english)\n\(sentence.chinese)"
    }

    @MainActor
    private func reload() async {
        do {
            let service = try SentenceService()
            let today = service.sentence()
            sentence = today
            isFavorite = await SharedStore.shared.isFavorite(today.id)

            let key = service.selector.dateKey(for: Date())
            try await SharedStore.shared.upsertDailyRecord(
                DailyRecord(dateKey: key, sentenceID: today.id)
            )
            loadError = nil
        } catch {
            sentence = SentenceService.makeFallback().sentence()
            loadError = "今天的句子暂时迷路了，先留一句旧的在这里。"
        }
    }

    private func toggleFavorite() {
        Task {
            do {
                isFavorite = try await SharedStore.shared.toggle(sentence.id)
                WidgetCenterBridge.reload()
            } catch {
                loadError = "收藏没有保存成功，再试一次就好。"
            }
        }
    }
}
