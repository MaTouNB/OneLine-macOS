import Foundation

/// 供 Widget Timeline 同步读取收藏状态（避免在 Provider 里 await actor）。
public enum FavoriteSnapshot {
    public static func isFavorite(_ sentenceID: String) -> Bool {
        do {
            let url = try AppGroupPaths.shared.fileURL(AppConstants.FileName.favorites)
            guard FileManager.default.fileExists(atPath: url.path) else {
                return false
            }
            let data = try Data(contentsOf: url)
            let decoder = JSONDecoder()
            decoder.dateDecodingStrategy = .iso8601
            let file = try decoder.decode(FavoritesFile.self, from: data)
            return file.items.contains { $0.sentenceID == sentenceID }
        } catch {
            return false
        }
    }
}
