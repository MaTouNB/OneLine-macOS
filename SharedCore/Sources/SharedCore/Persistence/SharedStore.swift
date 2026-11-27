import Foundation

public protocol PreferenceStore: Sendable {
    func load() async throws -> UserPreferences
    func save(_ preferences: UserPreferences) async throws
}

public protocol FavoriteStore: Sendable {
    func isFavorite(_ sentenceID: String) async -> Bool
    func toggle(_ sentenceID: String) async throws -> Bool
    func allFavorites() async throws -> [FavoriteRecord]
}

/// Serializes all shared App Group writes.
public actor SharedStore: PreferenceStore, FavoriteStore {
    public static let shared = SharedStore()

    private let paths: AppGroupPaths
    private let encoder: JSONEncoder
    private let decoder: JSONDecoder

    public init(paths: AppGroupPaths = .shared) {
        self.paths = paths
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        encoder.dateEncodingStrategy = .iso8601
        self.encoder = encoder
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        self.decoder = decoder
    }

    // MARK: - Preferences

    public func load() async throws -> UserPreferences {
        let url = try paths.fileURL(AppConstants.FileName.userPreferences)
        guard FileManager.default.fileExists(atPath: url.path) else {
            return .default
        }
        let data = try Data(contentsOf: url)
        return try decoder.decode(UserPreferences.self, from: data)
    }

    public func save(_ preferences: UserPreferences) async throws {
        let url = try paths.fileURL(AppConstants.FileName.userPreferences)
        try atomicWrite(encode(preferences), to: url)
    }

    // MARK: - Favorites

    public func isFavorite(_ sentenceID: String) async -> Bool {
        (try? await loadFavoritesFile().items.contains { $0.sentenceID == sentenceID }) ?? false
    }

    public func toggle(_ sentenceID: String) async throws -> Bool {
        var file = try await loadFavoritesFile()
        if let idx = file.items.firstIndex(where: { $0.sentenceID == sentenceID }) {
            file.items.remove(at: idx)
            try await saveFavoritesFile(file)
            return false
        } else {
            file.items.insert(FavoriteRecord(sentenceID: sentenceID), at: 0)
            try await saveFavoritesFile(file)
            return true
        }
    }

    public func allFavorites() async throws -> [FavoriteRecord] {
        try await loadFavoritesFile().items
    }

    // MARK: - Daily history

    public func loadHistory() async throws -> DailyHistoryFile {
        let url = try paths.fileURL(AppConstants.FileName.dailyHistory)
        guard FileManager.default.fileExists(atPath: url.path) else {
            return .empty
        }
        let data = try Data(contentsOf: url)
        return try decoder.decode(DailyHistoryFile.self, from: data)
    }

    public func upsertDailyRecord(_ record: DailyRecord) async throws {
        var file = try await loadHistory()
        if let idx = file.records.firstIndex(where: { $0.dateKey == record.dateKey }) {
            file.records[idx] = record
        } else {
            file.records.append(record)
        }
        file.records.sort { $0.dateKey > $1.dateKey }
        // Keep roughly a year
        if file.records.count > 400 {
            file.records = Array(file.records.prefix(400))
        }
        let url = try paths.fileURL(AppConstants.FileName.dailyHistory)
        try atomicWrite(encode(file), to: url)
    }

    // MARK: - Private

    private func loadFavoritesFile() async throws -> FavoritesFile {
        let url = try paths.fileURL(AppConstants.FileName.favorites)
        guard FileManager.default.fileExists(atPath: url.path) else {
            return .empty
        }
        let data = try Data(contentsOf: url)
        return try decoder.decode(FavoritesFile.self, from: data)
    }

    private func saveFavoritesFile(_ file: FavoritesFile) async throws {
        let url = try paths.fileURL(AppConstants.FileName.favorites)
        try atomicWrite(encode(file), to: url)
    }

    private func encode<T: Encodable>(_ value: T) throws -> Data {
        try encoder.encode(value)
    }

    private func atomicWrite(_ data: Data, to url: URL) throws {
        let dir = url.deletingLastPathComponent()
        try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        let temp = dir.appendingPathComponent(UUID().uuidString + ".tmp")
        try data.write(to: temp, options: .atomic)
        if FileManager.default.fileExists(atPath: url.path) {
            _ = try FileManager.default.replaceItemAt(url, withItemAt: temp)
        } else {
            try FileManager.default.moveItem(at: temp, to: url)
        }
    }
}
