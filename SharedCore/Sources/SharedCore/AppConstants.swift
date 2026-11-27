import Foundation

public enum AppConstants {
    public static let appName = "One Line"
    public static let appNameChinese = "一句"
    public static let bundleID = "com.karl.oneline"
    public static let appGroupID = "group.com.karl.oneline"
    public static let widgetKind = "DailySentenceWidget"
    public static let urlScheme = "oneline"

    public static let bundledSentencesResource = "bundled_sentences"
    public static let contentSchemaVersion = 1
    public static let fallbackMinimumCount = 30

    /// 默认远程 manifest 地址（可在设置里覆盖）。
    /// 发布内容时把 GitHub raw / Releases 的 manifest.json URL 填到这里或用户设置中。
    public static let defaultContentManifestURL: String? = nil

    public enum DeepLink {
        public static let today = URL(string: "oneline://today")!
        /// 打开今日并自动朗读
        public static let todaySpeak = URL(string: "oneline://today?speak=1")!
        public static let favorites = URL(string: "oneline://favorites")!
        public static let settingsWidgets = URL(string: "oneline://settings/widgets")!

        public static func sentence(id: String) -> URL {
            URL(string: "oneline://sentence/\(id)")!
        }

        public static func sentenceSpeak(id: String) -> URL {
            URL(string: "oneline://sentence/\(id)?speak=1")!
        }
    }

    public enum FileName {
        public static let userPreferences = "user_preferences.json"
        public static let favorites = "favorites.json"
        public static let dailyHistory = "daily_history.json"
        public static let downloadedPack = "downloaded_pack.json"
        public static let contentManifest = "content_manifest.json"
        public static let contentUpdateState = "content_update_state.json"
        public static let widgetSnapshot = "widget_snapshot.json"
    }
}
