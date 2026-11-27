import Foundation

/// Widget Timeline 生成时写入「当前展示句」ID，供无参 `ToggleFavoriteIntent` 读取。
/// 避免 Intent 带 `@Parameter`（macOS 后台重绘后按钮 label 变空白）。
public enum WidgetDisplayedSentence {
    private static let fileName = "widget_displayed_sentence.json"

    private struct Payload: Codable {
        var sentenceID: String
        var dateKey: String
        var updatedAt: Date
    }

    public static func setCurrent(sentenceID: String, date: Date = Date()) {
        guard !sentenceID.isEmpty else { return }
        do {
            let paths = AppGroupPaths.shared
            let url = try paths.fileURL(fileName)
            let payload = Payload(
                sentenceID: sentenceID,
                dateKey: Self.dateKey(for: date),
                updatedAt: Date()
            )
            let encoder = JSONEncoder()
            encoder.dateEncodingStrategy = .iso8601
            let data = try encoder.encode(payload)
            let dir = url.deletingLastPathComponent()
            try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
            let temp = dir.appendingPathComponent(UUID().uuidString + ".tmp")
            try data.write(to: temp, options: .atomic)
            if FileManager.default.fileExists(atPath: url.path) {
                _ = try FileManager.default.replaceItemAt(url, withItemAt: temp)
            } else {
                try FileManager.default.moveItem(at: temp, to: url)
            }
        } catch {
            // Widget 路径：写失败不致命，Intent 会回退到本地选句
        }
    }

    public static func currentID() -> String? {
        do {
            let url = try AppGroupPaths.shared.fileURL(fileName)
            guard FileManager.default.fileExists(atPath: url.path) else { return nil }
            let data = try Data(contentsOf: url)
            let decoder = JSONDecoder()
            decoder.dateDecodingStrategy = .iso8601
            let payload = try decoder.decode(Payload.self, from: data)
            // 跨日旧缓存丢弃，避免点收藏改到昨天的句子
            guard payload.dateKey == Self.dateKey(for: Date()) else { return nil }
            return payload.sentenceID
        } catch {
            return nil
        }
    }

    private static func dateKey(for date: Date, calendar: Calendar = .current) -> String {
        let c = calendar.dateComponents([.year, .month, .day], from: date)
        let y = c.year ?? 0
        let m = c.month ?? 0
        let d = c.day ?? 0
        return String(format: "%04d-%02d-%02d", y, m, d)
    }
}
