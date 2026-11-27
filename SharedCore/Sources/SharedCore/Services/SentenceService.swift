import Foundation

/// Facade used by App and Widget for today's sentence + favorites snapshot.
public struct SentenceService: Sendable {
    public let repository: any SentenceRepository
    public let selector: DailySentenceSelector

    public init(repository: (any SentenceRepository)? = nil) throws {
        let repo = try repository ?? BundledSentenceRepository.loadDefault()
        self.repository = repo
        self.selector = DailySentenceSelector(repository: repo)
    }

    public static func makeFallback() -> SentenceService {
        let fallback = Self.hardcodedFallbackSentences
        let repo = BundledSentenceRepository(sentences: fallback, contentVersion: 0)
        return SentenceService(repository: repo, selector: DailySentenceSelector(repository: repo))
    }

    public init(repository: any SentenceRepository, selector: DailySentenceSelector) {
        self.repository = repository
        self.selector = selector
    }

    public func sentence(for date: Date = Date(), filter: SentenceFilter = .default) -> Sentence {
        do {
            return try selector.sentence(for: date, filter: filter)
        } catch {
            return Self.hardcodedFallbackSentences[0]
        }
    }

    public func sentence(id: String) -> Sentence? {
        try? repository.sentence(id: id)
    }

    private static let hardcodedFallbackSentences: [Sentence] = [
        Sentence(
            id: "fallback_0001",
            english: "You can take your time.",
            chinese: "你可以慢慢来。",
            category: .comfort,
            difficulty: .a1a2,
            phrase: "take your time",
            phraseMeaning: "不着急；慢慢来",
            smallEligible: true,
            tags: ["fallback"],
            sourceType: .original,
            contentVersion: 0
        ),
        Sentence(
            id: "fallback_0002",
            english: "One thing at a time.",
            chinese: "一次只做一件事。",
            category: .daily,
            difficulty: .a1a2,
            phrase: "one thing at a time",
            phraseMeaning: "一件一件来",
            smallEligible: true,
            tags: ["fallback"],
            sourceType: .original,
            contentVersion: 0
        ),
        Sentence(
            id: "fallback_0003",
            english: "Tomorrow can hold the rest.",
            chinese: "剩下的，可以交给明天。",
            category: .night,
            difficulty: .a1a2,
            phrase: "hold the rest",
            phraseMeaning: "承接剩余的部分",
            smallEligible: true,
            tags: ["fallback"],
            sourceType: .original,
            contentVersion: 0
        )
    ]
}
