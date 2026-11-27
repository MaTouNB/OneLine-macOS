import Foundation

/// 远程 manifest（GitHub Releases / raw 皆可）
public struct RemoteContentManifest: Codable, Sendable, Equatable {
    public var version: Int
    public var minimumAppVersion: String?
    public var url: String
    public var sha256: String
    public var publishedAt: String?
    public var sentenceCount: Int?
    public var notes: String?

    public init(
        version: Int,
        minimumAppVersion: String? = nil,
        url: String,
        sha256: String,
        publishedAt: String? = nil,
        sentenceCount: Int? = nil,
        notes: String? = nil
    ) {
        self.version = version
        self.minimumAppVersion = minimumAppVersion
        self.url = url
        self.sha256 = sha256
        self.publishedAt = publishedAt
        self.sentenceCount = sentenceCount
        self.notes = notes
    }
}

/// 本机记录的内容更新状态（App Group）
public struct ContentUpdateState: Codable, Sendable, Equatable {
    public var schemaVersion: Int
    public var installedVersion: Int
    public var lastCheckedAt: Date?
    public var lastSuccessAt: Date?
    public var lastError: String?
    public var lastManifestURL: String?
    public var lastSentenceCount: Int?

    public static let empty = ContentUpdateState(
        schemaVersion: 1,
        installedVersion: 0,
        lastCheckedAt: nil,
        lastSuccessAt: nil,
        lastError: nil,
        lastManifestURL: nil,
        lastSentenceCount: nil
    )

    public init(
        schemaVersion: Int = 1,
        installedVersion: Int = 0,
        lastCheckedAt: Date? = nil,
        lastSuccessAt: Date? = nil,
        lastError: String? = nil,
        lastManifestURL: String? = nil,
        lastSentenceCount: Int? = nil
    ) {
        self.schemaVersion = schemaVersion
        self.installedVersion = installedVersion
        self.lastCheckedAt = lastCheckedAt
        self.lastSuccessAt = lastSuccessAt
        self.lastError = lastError
        self.lastManifestURL = lastManifestURL
        self.lastSentenceCount = lastSentenceCount
    }
}

public enum ContentUpdateOutcome: Sendable, Equatable {
    case alreadyLatest(version: Int)
    case updated(from: Int, to: Int, sentenceCount: Int)
    case skippedAppTooOld(minimum: String)
    case failed(message: String)
}

public enum ContentUpdateError: Error, LocalizedError, Sendable {
    case invalidManifestURL
    case invalidManifest(String)
    case downloadFailed(String)
    case checksumMismatch(expected: String, actual: String)
    case invalidPack(String)
    case writeFailed(String)

    public var errorDescription: String? {
        switch self {
        case .invalidManifestURL:
            return "更新地址无效"
        case .invalidManifest(let reason):
            return "manifest 无效：\(reason)"
        case .downloadFailed(let reason):
            return "下载失败：\(reason)"
        case .checksumMismatch:
            return "校验失败：文件可能被篡改或下载不完整"
        case .invalidPack(let reason):
            return "句子包无效：\(reason)"
        case .writeFailed(let reason):
            return "保存失败：\(reason)"
        }
    }
}
