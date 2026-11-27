import Foundation

/// 供 Widget Timeline 同步读取偏好（避免 Provider 里 await actor）。
public enum PreferenceSnapshot {
    public static func load() -> UserPreferences {
        do {
            let url = try AppGroupPaths.shared.fileURL(AppConstants.FileName.userPreferences)
            guard FileManager.default.fileExists(atPath: url.path) else {
                return .default
            }
            let data = try Data(contentsOf: url)
            let decoder = JSONDecoder()
            decoder.dateDecodingStrategy = .iso8601
            return try decoder.decode(UserPreferences.self, from: data)
        } catch {
            return .default
        }
    }

    /// 是否在 Widget / 展示层显示中文（含中文释义、例句中文）。
    public static func showsChinese(_ preferences: UserPreferences = load()) -> Bool {
        preferences.languageMode != .englishOnly
    }
}
