import Foundation

public struct SentenceFilter: Sendable, Equatable {
    public var categories: Set<SentenceCategory>
    public var difficulties: Set<SentenceDifficulty>
    public var smallOnly: Bool
    public var configurationKey: String

    public init(
        categories: Set<SentenceCategory> = Set(SentenceCategory.allCases),
        difficulties: Set<SentenceDifficulty> = Set(SentenceDifficulty.allCases),
        smallOnly: Bool = false,
        configurationKey: String = "default"
    ) {
        self.categories = categories
        self.difficulties = difficulties
        self.smallOnly = smallOnly
        self.configurationKey = configurationKey
    }

    public static let `default` = SentenceFilter()
}

public struct DailySentenceSelector: Sendable {
    private let repository: any SentenceRepository

    public init(repository: any SentenceRepository) {
        self.repository = repository
    }

    public func sentence(
        for date: Date,
        calendar: Calendar = .current,
        filter: SentenceFilter = .default
    ) throws -> Sentence {
        let eligible = try repository.eligibleSentences(for: filter)
        guard !eligible.isEmpty else {
            throw SentenceRepositoryError.emptyLibrary
        }

        let components = calendar.dateComponents([.year, .month, .day], from: date)
        let year = components.year ?? 0
        let month = components.month ?? 0
        let day = components.day ?? 0
        let version = try repository.contentVersion()

        let seedString = "\(year)-\(month)-\(day)-\(version)-\(filter.configurationKey)"
        let seed = Self.stableHash(seedString)
        let index = abs(seed) % eligible.count
        return eligible[index]
    }

    public func dateKey(for date: Date, calendar: Calendar = .current) -> String {
        let c = calendar.dateComponents([.year, .month, .day], from: date)
        let y = c.year ?? 0
        let m = c.month ?? 0
        let d = c.day ?? 0
        return String(format: "%04d-%02d-%02d", y, m, d)
    }

    /// FNV-1a 64-bit style stable hash (deterministic across launches).
    public static func stableHash(_ string: String) -> Int {
        var hash: UInt64 = 1_469_598_103_934_665_603
        for byte in string.utf8 {
            hash ^= UInt64(byte)
            hash &*= 1_099_511_628_211
        }
        // Fit into Int without sign-bit surprises for modulo
        return Int(hash & 0x7FFF_FFFF_FFFF_FFFF)
    }
}

public enum LayoutTier: String, Sendable {
    case comfortable
    case compact
}

public enum LayoutMetrics {
    public static func layoutTier(for sentence: Sentence, family: WidgetFamilySize) -> LayoutTier {
        let score = sentence.english.count
            + sentence.chinese.count / 2
            + (sentence.phrase?.count ?? 0)

        switch family {
        case .systemSmall:
            return score <= 55 ? .comfortable : .compact
        case .systemMedium:
            return score <= 105 ? .comfortable : .compact
        case .systemLarge, .systemExtraLarge:
            return score <= 160 ? .comfortable : .compact
        }
    }
}

/// Avoid importing WidgetKit inside pure selection tests.
public enum WidgetFamilySize: String, Sendable {
    case systemSmall
    case systemMedium
    case systemLarge
    case systemExtraLarge
}
