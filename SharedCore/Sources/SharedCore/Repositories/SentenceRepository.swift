import Foundation

public enum SentenceRepositoryError: Error, LocalizedError, Sendable {
    case emptyLibrary
    case sentenceNotFound(String)
    case invalidData(String)
    case fileUnavailable(String)

    public var errorDescription: String? {
        switch self {
        case .emptyLibrary:
            return "句子库为空"
        case .sentenceNotFound(let id):
            return "找不到句子：\(id)"
        case .invalidData(let reason):
            return "内容数据无效：\(reason)"
        case .fileUnavailable(let name):
            return "无法读取：\(name)"
        }
    }
}

public protocol SentenceRepository: Sendable {
    func sentence(id: String) throws -> Sentence?
    func eligibleSentences(for filter: SentenceFilter) throws -> [Sentence]
    func contentVersion() throws -> Int
    func allSentences() throws -> [Sentence]
}

public struct BundledSentenceRepository: SentenceRepository {
    private let sentences: [Sentence]
    private let byID: [String: Sentence]
    private let version: Int

    public init(sentences: [Sentence], contentVersion: Int) {
        self.sentences = sentences
        self.byID = Dictionary(uniqueKeysWithValues: sentences.map { ($0.id, $0) })
        self.version = contentVersion
    }

    public static func loadDefault() throws -> BundledSentenceRepository {
        // Prefer downloaded pack in App Group, then bundled resource.
        if let downloaded = try? loadDownloadedPack() {
            return BundledSentenceRepository(
                sentences: downloaded.sentences,
                contentVersion: downloaded.contentVersion
            )
        }
        return try loadBundled()
    }

    public static func loadBundled() throws -> BundledSentenceRepository {
        guard let url = Bundle.module.url(
            forResource: AppConstants.bundledSentencesResource,
            withExtension: "json"
        ) else {
            throw SentenceRepositoryError.fileUnavailable("bundled_sentences.json")
        }
        let data = try Data(contentsOf: url)
        return try decodePack(data: data)
    }

    public static func loadDownloadedPack() throws -> SentencePack {
        let url = try AppGroupPaths.shared.fileURL(AppConstants.FileName.downloadedPack)
        guard FileManager.default.fileExists(atPath: url.path) else {
            throw SentenceRepositoryError.fileUnavailable(AppConstants.FileName.downloadedPack)
        }
        let data = try Data(contentsOf: url)
        return try JSONDecoder().decode(SentencePack.self, from: data)
    }

    public static func decodePack(data: Data) throws -> BundledSentenceRepository {
        // Support either raw array or SentencePack wrapper
        if let pack = try? JSONDecoder().decode(SentencePack.self, from: data) {
            guard !pack.sentences.isEmpty else {
                throw SentenceRepositoryError.emptyLibrary
            }
            return BundledSentenceRepository(
                sentences: pack.sentences,
                contentVersion: pack.contentVersion
            )
        }
        if let array = try? JSONDecoder().decode([Sentence].self, from: data) {
            guard !array.isEmpty else {
                throw SentenceRepositoryError.emptyLibrary
            }
            let version = array.map(\.contentVersion).max() ?? 1
            return BundledSentenceRepository(sentences: array, contentVersion: version)
        }
        throw SentenceRepositoryError.invalidData("无法解析句子 JSON")
    }

    public func sentence(id: String) throws -> Sentence? {
        byID[id]
    }

    public func allSentences() throws -> [Sentence] {
        sentences
    }

    public func contentVersion() throws -> Int {
        version
    }

    public func eligibleSentences(for filter: SentenceFilter) throws -> [Sentence] {
        let filtered = sentences.filter { sentence in
            if filter.smallOnly && !sentence.smallEligible { return false }
            if !filter.categories.isEmpty && !filter.categories.contains(sentence.category) {
                return false
            }
            if !filter.difficulties.isEmpty && !filter.difficulties.contains(sentence.difficulty) {
                return false
            }
            return true
        }
        if filtered.isEmpty {
            // Fall back to full library rather than blank widget
            return sentences
        }
        return filtered
    }
}
