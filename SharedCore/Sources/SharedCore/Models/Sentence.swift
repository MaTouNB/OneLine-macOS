import Foundation

public enum SentenceCategory: String, Codable, CaseIterable, Sendable {
    case comfort
    case daily
    case work
    case humor
    case action
    case night
    case reflection
}

public enum SentenceDifficulty: String, Codable, CaseIterable, Sendable {
    case a1a2 = "A1-A2"
    case b1b2 = "B1-B2"
    case c1plus = "C1+"

    /// Accept both document forms: "A2" and "A1-A2"
    public init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        let raw = try container.decode(String.self)
        switch raw.uppercased() {
        case "A1", "A2", "A1-A2", "A1–A2":
            self = .a1a2
        case "B1", "B2", "B1-B2", "B1–B2":
            self = .b1b2
        case "C1", "C1+", "C2", "C1-C2":
            self = .c1plus
        default:
            throw DecodingError.dataCorruptedError(
                in: container,
                debugDescription: "Unknown difficulty: \(raw)"
            )
        }
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode(rawValue)
    }
}

public enum SourceType: String, Codable, Sendable {
    case original
    case publicDomain
    case licensed
}

public struct Sentence: Codable, Identifiable, Hashable, Sendable {
    public let id: String
    public let english: String
    public let chinese: String
    public let category: SentenceCategory
    public let difficulty: SentenceDifficulty
    public let phrase: String?
    public let phraseMeaning: String?
    public let example: String?
    public let exampleChinese: String?
    public let smallEligible: Bool
    public let tags: [String]
    public let sourceType: SourceType
    public let contentVersion: Int

    public init(
        id: String,
        english: String,
        chinese: String,
        category: SentenceCategory,
        difficulty: SentenceDifficulty,
        phrase: String? = nil,
        phraseMeaning: String? = nil,
        example: String? = nil,
        exampleChinese: String? = nil,
        smallEligible: Bool = false,
        tags: [String] = [],
        sourceType: SourceType = .original,
        contentVersion: Int = 1
    ) {
        self.id = id
        self.english = english
        self.chinese = chinese
        self.category = category
        self.difficulty = difficulty
        self.phrase = phrase
        self.phraseMeaning = phraseMeaning
        self.example = example
        self.exampleChinese = exampleChinese
        self.smallEligible = smallEligible
        self.tags = tags
        self.sourceType = sourceType
        self.contentVersion = contentVersion
    }
}

public struct ContentManifest: Codable, Sendable {
    public var version: Int
    public var checksum: String?
    public var publishedAt: String?
    public var sentenceCount: Int
    public var minimumAppVersion: String?
    public var url: String?
    public var sha256: String?

    public init(
        version: Int,
        checksum: String? = nil,
        publishedAt: String? = nil,
        sentenceCount: Int,
        minimumAppVersion: String? = nil,
        url: String? = nil,
        sha256: String? = nil
    ) {
        self.version = version
        self.checksum = checksum
        self.publishedAt = publishedAt
        self.sentenceCount = sentenceCount
        self.minimumAppVersion = minimumAppVersion
        self.url = url
        self.sha256 = sha256
    }
}

public struct SentencePack: Codable, Sendable {
    public var schemaVersion: Int
    public var contentVersion: Int
    public var sentences: [Sentence]

    public init(schemaVersion: Int = 1, contentVersion: Int, sentences: [Sentence]) {
        self.schemaVersion = schemaVersion
        self.contentVersion = contentVersion
        self.sentences = sentences
    }
}
