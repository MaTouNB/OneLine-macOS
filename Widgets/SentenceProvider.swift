import WidgetKit
import SwiftUI
import AppIntents
import SharedCore

struct SentenceEntry: TimelineEntry {
    let date: Date
    let sentence: Sentence
    let isFavorite: Bool
    /// 设置「纯英文」→ false
    let showChinese: Bool
    /// 设置「显示短语」
    let showPhrase: Bool
}

struct SentenceProvider: TimelineProvider {
    func placeholder(in context: Context) -> SentenceEntry {
        SentenceEntry(
            date: Date(),
            sentence: SentenceService.makeFallback().sentence(),
            isFavorite: false,
            showChinese: true,
            showPhrase: true
        )
    }

    func getSnapshot(in context: Context, completion: @escaping (SentenceEntry) -> Void) {
        completion(makeEntry(for: Date(), family: context.family))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<SentenceEntry>) -> Void) {
        let calendar = Calendar.current
        let start = calendar.startOfDay(for: Date())
        let family = context.family
        let entries: [SentenceEntry] = (0..<14).compactMap { offset in
            guard let date = calendar.date(byAdding: .day, value: offset, to: start) else {
                return nil
            }
            return makeEntry(for: date, family: family)
        }
        let reloadDate = calendar.date(byAdding: .day, value: 1, to: start) ?? start.addingTimeInterval(86_400)
        completion(Timeline(entries: entries, policy: .after(reloadDate)))
    }

    private func makeEntry(for date: Date, family: WidgetFamily) -> SentenceEntry {
        let service = (try? SentenceService()) ?? SentenceService.makeFallback()
        var filter = SentenceFilter.default
        if family == .systemSmall {
            filter.smallOnly = true
            filter.configurationKey = "small"
        }
        let sentence = service.sentence(for: date, filter: filter)
        let favorite = FavoriteSnapshot.isFavorite(sentence.id)
        let prefs = PreferenceSnapshot.load()
        if family != .systemSmall, Calendar.current.isDateInToday(date) {
            WidgetDisplayedSentence.setCurrent(sentenceID: sentence.id, date: date)
        }
        return SentenceEntry(
            date: date,
            sentence: sentence,
            isFavorite: favorite,
            showChinese: PreferenceSnapshot.showsChinese(prefs),
            showPhrase: prefs.showPhrase
        )
    }
}

struct DailySentenceWidget: Widget {
    let kind = AppConstants.widgetKind

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: SentenceProvider()) { entry in
            SentenceWidgetView(entry: entry)
                .containerBackground(for: .widget) {
                    // 略暖的纸感，贴近摘句卡（仍吃系统浅/深色）
                    Color.primary.opacity(0.03)
                }
        }
        .configurationDisplayName("One Line")
        .description("每天一句安静的英语。")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
    }
}

struct SentenceWidgetView: View {
    @Environment(\.widgetFamily) private var family
    var entry: SentenceEntry

    var body: some View {
        switch family {
        case .systemSmall:
            SmallWidgetView(entry: entry)
        case .systemMedium:
            MediumWidgetView(entry: entry)
        default:
            LargeWidgetView(entry: entry)
        }
    }
}

// MARK: - Small · 摘句海报
// 仅 serif 英文 + 可选中文脚注；整卡打开。无按钮。

struct SmallWidgetView: View {
    var entry: SentenceEntry

    var body: some View {
        Button(intent: OpenTodayIntent()) {
            ZStack(alignment: .topLeading) {
                EditorialQuoteMark()

                VStack(alignment: .leading, spacing: 0) {
                    Spacer(minLength: 8)

                    Text(entry.sentence.english)
                        .font(EditorialType.english(.small))
                        .foregroundStyle(.primary)
                        .lineSpacing(3)
                        .lineLimit(5)
                        .minimumScaleFactor(0.8)
                        .multilineTextAlignment(.leading)
                        .frame(maxWidth: .infinity, alignment: .leading)

                    Spacer(minLength: 10)

                    if entry.showChinese {
                        Text(entry.sentence.chinese)
                            .font(EditorialType.chineseFootnote(.small))
                            .foregroundStyle(.secondary.opacity(0.75))
                            .lineLimit(2)
                            .minimumScaleFactor(0.88)
                    }
                }
            }
            .padding(.horizontal, 4)
            .padding(.vertical, 6)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Medium · 主战场（Editorial）
// 大 serif 英文、大留白、中文脚注、短语更淡；仅 心 + 复制。
// 发音 / 打开：点进主 App（整卡不包 Button，避免与操作冲突）。

struct MediumWidgetView: View {
    var entry: SentenceEntry

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ZStack(alignment: .topLeading) {
                EditorialQuoteMark()

                VStack(alignment: .leading, spacing: 0) {
                    Spacer(minLength: 6)

                    Text(entry.sentence.english)
                        .font(EditorialType.english(.medium))
                        .foregroundStyle(.primary)
                        .lineSpacing(4)
                        .lineLimit(entry.showChinese ? 3 : 4)
                        .minimumScaleFactor(0.8)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity, alignment: .leading)

                    if entry.showChinese {
                        Spacer(minLength: 14)
                        Text(entry.sentence.chinese)
                            .font(EditorialType.chineseFootnote(.medium))
                            .foregroundStyle(.secondary.opacity(0.72))
                            .lineSpacing(2)
                            .lineLimit(2)
                            .minimumScaleFactor(0.9)
                    }

                    if entry.showPhrase, let phrase = entry.sentence.phrase {
                        Spacer(minLength: 10)
                        EditorialPhrase(
                            phrase: phrase,
                            meaning: entry.showChinese ? entry.sentence.phraseMeaning : nil
                        )
                    }

                    Spacer(minLength: 8)
                }
                .allowsHitTesting(false)
            }

            EditorialActionBar(isFavorite: entry.isFavorite)
        }
        .padding(.horizontal, 6)
        .padding(.top, 4)
        .padding(.bottom, 2)
    }
}

// MARK: - Large · 完整摘句页
// 英文 + 中文脚注 + 短语/例句注释；仅 心 + 复制。

struct LargeWidgetView: View {
    var entry: SentenceEntry

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ZStack(alignment: .topLeading) {
                EditorialQuoteMark()
                    .scaleEffect(1.15, anchor: .topLeading)

                VStack(alignment: .leading, spacing: 0) {
                    Spacer(minLength: 10)

                    Text(entry.sentence.english)
                        .font(EditorialType.english(.large))
                        .foregroundStyle(.primary)
                        .lineSpacing(5)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity, alignment: .leading)

                    if entry.showChinese {
                        Spacer(minLength: 16)
                        Text(entry.sentence.chinese)
                            .font(EditorialType.chineseFootnote(.large))
                            .foregroundStyle(.secondary.opacity(0.72))
                            .lineSpacing(3)
                            .fixedSize(horizontal: false, vertical: true)
                    }

                    if entry.showPhrase, let phrase = entry.sentence.phrase {
                        Spacer(minLength: 16)
                        EditorialPhrase(
                            phrase: phrase,
                            meaning: entry.showChinese ? entry.sentence.phraseMeaning : nil
                        )
                    }

                    if let example = entry.sentence.example {
                        Spacer(minLength: 12)
                        EditorialExample(
                            english: example,
                            chinese: entry.showChinese ? entry.sentence.exampleChinese : nil
                        )
                    }

                    Spacer(minLength: 12)
                }
                .allowsHitTesting(false)
            }

            EditorialActionBar(isFavorite: entry.isFavorite)
        }
        .padding(.horizontal, 8)
        .padding(.top, 6)
        .padding(.bottom, 4)
    }
}

#if DEBUG
#Preview(as: .systemMedium) {
    DailySentenceWidget()
} timeline: {
    SentenceEntry(
        date: .now,
        sentence: SentenceService.makeFallback().sentence(),
        isFavorite: false,
        showChinese: true,
        showPhrase: true
    )
    SentenceEntry(
        date: .now,
        sentence: SentenceService.makeFallback().sentence(),
        isFavorite: true,
        showChinese: false,
        showPhrase: true
    )
}
#endif
