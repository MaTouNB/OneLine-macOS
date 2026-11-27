import Foundation

public enum LanguageMode: String, Codable, CaseIterable, Sendable {
    case bilingual
    case englishOnly
}

public enum ThemePreference: String, Codable, CaseIterable, Sendable {
    case system
    case paper
    case translucent
}

public struct UserPreferences: Codable, Sendable, Equatable {
    public var schemaVersion: Int
    public var languageMode: LanguageMode
    public var theme: ThemePreference
    public var showPhrase: Bool
    public var preferredCategories: [SentenceCategory]
    public var preferredDifficulties: [SentenceDifficulty]
    public var voiceIdentifier: String?
    public var speechRate: Float
    public var avoidRepeatDays: Int
    public var contentUpdateURL: String?
    public var autoCheckContentUpdate: Bool

    public static let `default` = UserPreferences(
        schemaVersion: 1,
        languageMode: .bilingual,
        theme: .system,
        showPhrase: true,
        preferredCategories: SentenceCategory.allCases,
        preferredDifficulties: SentenceDifficulty.allCases,
        voiceIdentifier: nil,
        speechRate: 0.45,
        avoidRepeatDays: 30,
        contentUpdateURL: nil,
        autoCheckContentUpdate: true
    )

    public init(
        schemaVersion: Int = 1,
        languageMode: LanguageMode = .bilingual,
        theme: ThemePreference = .system,
        showPhrase: Bool = true,
        preferredCategories: [SentenceCategory] = SentenceCategory.allCases,
        preferredDifficulties: [SentenceDifficulty] = SentenceDifficulty.allCases,
        voiceIdentifier: String? = nil,
        speechRate: Float = 0.45,
        avoidRepeatDays: Int = 30,
        contentUpdateURL: String? = nil,
        autoCheckContentUpdate: Bool = true
    ) {
        self.schemaVersion = schemaVersion
        self.languageMode = languageMode
        self.theme = theme
        self.showPhrase = showPhrase
        self.preferredCategories = preferredCategories
        self.preferredDifficulties = preferredDifficulties
        self.voiceIdentifier = voiceIdentifier
        self.speechRate = speechRate
        self.avoidRepeatDays = avoidRepeatDays
        self.contentUpdateURL = contentUpdateURL
        self.autoCheckContentUpdate = autoCheckContentUpdate
    }
}

public struct FavoriteRecord: Codable, Identifiable, Sendable, Hashable {
    public var id: String { sentenceID }
    public var sentenceID: String
    public var createdAt: Date
    public var tags: [String]

    public init(sentenceID: String, createdAt: Date = Date(), tags: [String] = []) {
        self.sentenceID = sentenceID
        self.createdAt = createdAt
        self.tags = tags
    }
}

public struct FavoritesFile: Codable, Sendable {
    public var schemaVersion: Int
    public var items: [FavoriteRecord]

    public static let empty = FavoritesFile(schemaVersion: 1, items: [])

    public init(schemaVersion: Int = 1, items: [FavoriteRecord] = []) {
        self.schemaVersion = schemaVersion
        self.items = items
    }
}

public struct DailyRecord: Codable, Identifiable, Sendable, Hashable {
    public var id: String { dateKey }
    public var dateKey: String
    public var sentenceID: String
    public var overrideID: String?

    public init(dateKey: String, sentenceID: String, overrideID: String? = nil) {
        self.dateKey = dateKey
        self.sentenceID = sentenceID
        self.overrideID = overrideID
    }

    public var effectiveSentenceID: String {
        overrideID ?? sentenceID
    }
}

public struct DailyHistoryFile: Codable, Sendable {
    public var schemaVersion: Int
    public var records: [DailyRecord]

    public static let empty = DailyHistoryFile(schemaVersion: 1, records: [])

    public init(schemaVersion: Int = 1, records: [DailyRecord] = []) {
        self.schemaVersion = schemaVersion
        self.records = records
    }
}
