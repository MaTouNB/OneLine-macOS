import Foundation

/// Intent / App 共用的同步收藏写入（不依赖 actor）
public enum FavoriteMutations {
    @discardableResult
    public static func toggle(sentenceID: String) throws -> Bool {
        let paths = AppGroupPaths.shared
        let url = try paths.fileURL(AppConstants.FileName.favorites)
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        encoder.dateEncodingStrategy = .iso8601

        var file = FavoritesFile.empty
        if FileManager.default.fileExists(atPath: url.path) {
            let data = try Data(contentsOf: url)
            file = try decoder.decode(FavoritesFile.self, from: data)
        }

        let nowFavorite: Bool
        if let idx = file.items.firstIndex(where: { $0.sentenceID == sentenceID }) {
            file.items.remove(at: idx)
            nowFavorite = false
        } else {
            file.items.insert(FavoriteRecord(sentenceID: sentenceID), at: 0)
            nowFavorite = true
        }

        let data = try encoder.encode(file)
        let dir = url.deletingLastPathComponent()
        try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        let temp = dir.appendingPathComponent(UUID().uuidString + ".tmp")
        try data.write(to: temp, options: .atomic)
        if FileManager.default.fileExists(atPath: url.path) {
            _ = try FileManager.default.replaceItemAt(url, withItemAt: temp)
        } else {
            try FileManager.default.moveItem(at: temp, to: url)
        }
        return nowFavorite
    }
}

public enum IntentDebugLog {
    public static func log(_ message: String) {
        let line = "\(ISO8601DateFormatter().string(from: Date())) \(message)\n"
        guard let url = try? AppGroupPaths.shared.fileURL("intent_debug.log") else { return }
        let data = Data(line.utf8)
        if FileManager.default.fileExists(atPath: url.path),
           let handle = try? FileHandle(forWritingTo: url) {
            defer { try? handle.close() }
            _ = try? handle.seekToEnd()
            try? handle.write(contentsOf: data)
        } else {
            try? data.write(to: url)
        }
    }
}
