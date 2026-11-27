import AppIntents
import AppKit
import WidgetKit
import SharedCore

// 此文件由 **OneLine（主 App）与 OneLineWidgets 两个 Target 同时编译**。
// 不要放进 SPM 静态/动态库：macOS Widget 上 Intent 在库里时经常点了只开 App、不执行。

/// 切换「当前桌面展示句」的收藏。
/// 结构对齐 `SpeakTodayIntent` / `OpenTodayIntent`：无参、无 description 块、
/// 按钮 UI 必须用同一 `WidgetGlyphLabel`（见 Widget 布局）。
/// `openAppWhenRun = false`：点收藏不打开主 App。
struct ToggleFavoriteIntent: AppIntent {
    static var title: LocalizedStringResource = "收藏"
    static var openAppWhenRun: Bool { false }
    static var isDiscoverable: Bool { false }

    init() {}

    func perform() async throws -> some IntentResult {
        let sentenceID = resolveDisplayedSentenceID()
        IntentDebugLog.log("ToggleFavorite start id=\(sentenceID)")
        guard !sentenceID.isEmpty else {
            IntentDebugLog.log("ToggleFavorite empty id")
            return .result()
        }
        do {
            let fav = try FavoriteMutations.toggle(sentenceID: sentenceID)
            IntentDebugLog.log("ToggleFavorite ok favorite=\(fav)")
            WidgetCenter.shared.reloadTimelines(ofKind: AppConstants.widgetKind)
        } catch {
            IntentDebugLog.log("ToggleFavorite error \(error.localizedDescription)")
            throw error
        }
        return .result()
    }

    private func resolveDisplayedSentenceID() -> String {
        if let cached = WidgetDisplayedSentence.currentID(), !cached.isEmpty {
            return cached
        }
        let service = (try? SentenceService()) ?? SentenceService.makeFallback()
        return service.sentence(for: Date(), filter: .default).id
    }
}

struct OpenTodayIntent: AppIntent {
    static var title: LocalizedStringResource = "打开今日"
    static var openAppWhenRun: Bool { true }
    static var isDiscoverable: Bool { false }

    init() {}

    func perform() async throws -> some IntentResult {
        LaunchRouteStore.setPending(.today)
        IntentDebugLog.log("OpenToday")
        return .result()
    }
}

struct OpenFavoritesIntent: AppIntent {
    static var title: LocalizedStringResource = "打开收藏"
    static var openAppWhenRun: Bool { true }
    static var isDiscoverable: Bool { false }

    init() {}

    func perform() async throws -> some IntentResult {
        LaunchRouteStore.setPending(.favorites)
        IntentDebugLog.log("OpenFavorites")
        return .result()
    }
}

struct SpeakTodayIntent: AppIntent {
    static var title: LocalizedStringResource = "听发音"
    static var openAppWhenRun: Bool { true }
    static var isDiscoverable: Bool { false }

    init() {}

    func perform() async throws -> some IntentResult {
        LaunchRouteStore.setPending(.speakToday)
        IntentDebugLog.log("SpeakToday")
        return .result()
    }
}

/// 复制今日句到剪贴板；不打开主 App。
/// 无参 + 与发音/收藏同款 `WidgetGlyphLabel`（doc.clipboard）。
struct CopyTodayIntent: AppIntent {
    static var title: LocalizedStringResource = "复制"
    static var openAppWhenRun: Bool { false }
    static var isDiscoverable: Bool { false }

    init() {}

    func perform() async throws -> some IntentResult {
        let sentence = resolveDisplayedSentence()
        let prefs = PreferenceSnapshot.load()
        let text: String
        if prefs.languageMode == .englishOnly {
            text = sentence.english
        } else {
            text = "\(sentence.english)\n\(sentence.chinese)"
        }
        await MainActor.run {
            let pb = NSPasteboard.general
            pb.clearContents()
            pb.setString(text, forType: .string)
        }
        IntentDebugLog.log("CopyToday ok len=\(text.count) mode=\(prefs.languageMode.rawValue)")
        return .result()
    }

    private func resolveDisplayedSentence() -> Sentence {
        let service = (try? SentenceService()) ?? SentenceService.makeFallback()
        if let id = WidgetDisplayedSentence.currentID(),
           let s = service.sentence(id: id) {
            return s
        }
        return service.sentence(for: Date(), filter: .default)
    }
}
