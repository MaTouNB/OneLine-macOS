import CryptoKit
import Foundation

/// 句子包在线更新：manifest → 下载 → SHA-256 → 原子写入 App Group。
/// 任何失败保留旧包；选句仍在本地完成。
public actor ContentUpdateService {
    public static let shared = ContentUpdateService()

    private let session: URLSession
    private let paths: AppGroupPaths
    private let encoder: JSONEncoder
    private let decoder: JSONDecoder

    public init(paths: AppGroupPaths = .shared, session: URLSession = .shared) {
        self.paths = paths
        self.session = session
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        encoder.dateEncodingStrategy = .iso8601
        self.encoder = encoder
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        self.decoder = decoder
    }

    // MARK: - Public

    public func loadState() -> ContentUpdateState {
        (try? readState()) ?? .empty
    }

    public func activeContentVersion() -> Int {
        if let pack = try? BundledSentenceRepository.loadDownloadedPack() {
            return pack.contentVersion
        }
        return (try? BundledSentenceRepository.loadBundled().contentVersion()) ?? 1
    }

    public func bundledContentVersion() -> Int {
        (try? BundledSentenceRepository.loadBundled().contentVersion()) ?? 1
    }

    public func isUsingDownloadedPack() -> Bool {
        (try? BundledSentenceRepository.loadDownloadedPack()) != nil
    }

    /// 检查并在有新版本时安装。`force` 为 true 时即使 version 相同也重新下载校验。
    public func checkAndUpdate(
        manifestURLString: String?,
        appVersion: String,
        force: Bool = false
    ) async -> ContentUpdateOutcome {
        let resolved = resolveManifestURL(manifestURLString)
        guard let resolved else {
            let outcome = ContentUpdateOutcome.failed(message: ContentUpdateError.invalidManifestURL.localizedDescription)
            await rememberFailure(outcome, manifestURL: manifestURLString)
            return outcome
        }

        do {
            let manifest = try await fetchManifest(from: resolved)
            let localVersion = activeContentVersion()

            if let min = manifest.minimumAppVersion,
               Self.compareVersions(appVersion, min) == .orderedAscending {
                let outcome = ContentUpdateOutcome.skippedAppTooOld(minimum: min)
                try writeState(
                    ContentUpdateState(
                        installedVersion: localVersion,
                        lastCheckedAt: Date(),
                        lastSuccessAt: loadState().lastSuccessAt,
                        lastError: nil,
                        lastManifestURL: resolved.absoluteString,
                        lastSentenceCount: loadState().lastSentenceCount
                    )
                )
                return outcome
            }

            if !force && manifest.version <= localVersion {
                try writeState(
                    ContentUpdateState(
                        installedVersion: localVersion,
                        lastCheckedAt: Date(),
                        lastSuccessAt: loadState().lastSuccessAt ?? Date(),
                        lastError: nil,
                        lastManifestURL: resolved.absoluteString,
                        lastSentenceCount: loadState().lastSentenceCount
                    )
                )
                return .alreadyLatest(version: localVersion)
            }

            guard let packURL = URL(string: manifest.url) else {
                throw ContentUpdateError.invalidManifest("pack url 无效")
            }

            let packData = try await downloadData(from: packURL)
            let actualHash = Self.sha256Hex(packData)
            let expected = manifest.sha256.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
            guard actualHash == expected else {
                throw ContentUpdateError.checksumMismatch(expected: expected, actual: actualHash)
            }

            let pack = try decodeAndValidatePack(data: packData)
            // 版本以 manifest 为准写回，避免 pack 内字段不一致
            let normalized = SentencePack(
                schemaVersion: pack.schemaVersion,
                contentVersion: manifest.version,
                sentences: pack.sentences
            )
            try install(pack: normalized, manifest: manifest, manifestURL: resolved)

            return .updated(
                from: localVersion,
                to: manifest.version,
                sentenceCount: normalized.sentences.count
            )
        } catch {
            let message = (error as? LocalizedError)?.errorDescription ?? error.localizedDescription
            let outcome = ContentUpdateOutcome.failed(message: message)
            await rememberFailure(outcome, manifestURL: resolved.absoluteString)
            return outcome
        }
    }

    /// 删除已下载包，回退内置内容。
    public func resetToBundled() throws {
        let packURL = try paths.fileURL(AppConstants.FileName.downloadedPack)
        let manifestURL = try paths.fileURL(AppConstants.FileName.contentManifest)
        try? FileManager.default.removeItem(at: packURL)
        try? FileManager.default.removeItem(at: manifestURL)
        let bundled = try BundledSentenceRepository.loadBundled()
        try writeState(
            ContentUpdateState(
                installedVersion: try bundled.contentVersion(),
                lastCheckedAt: Date(),
                lastSuccessAt: Date(),
                lastError: nil,
                lastManifestURL: loadState().lastManifestURL,
                lastSentenceCount: try bundled.allSentences().count
            )
        )
    }

    // MARK: - Pipeline

    private func resolveManifestURL(_ string: String?) -> URL? {
        let raw = (string?.trimmingCharacters(in: .whitespacesAndNewlines)).flatMap { $0.isEmpty ? nil : $0 }
            ?? AppConstants.defaultContentManifestURL
        guard let raw, let url = URL(string: raw), let scheme = url.scheme?.lowercased(),
              scheme == "https" || scheme == "http" else {
            return nil
        }
        return url
    }

    private func fetchManifest(from url: URL) async throws -> RemoteContentManifest {
        let data = try await downloadData(from: url)
        do {
            return try decoder.decode(RemoteContentManifest.self, from: data)
        } catch {
            throw ContentUpdateError.invalidManifest(error.localizedDescription)
        }
    }

    private func downloadData(from url: URL) async throws -> Data {
        do {
            let (data, response) = try await session.data(from: url)
            if let http = response as? HTTPURLResponse, !(200...299).contains(http.statusCode) {
                throw ContentUpdateError.downloadFailed("HTTP \(http.statusCode)")
            }
            guard !data.isEmpty else {
                throw ContentUpdateError.downloadFailed("空响应")
            }
            return data
        } catch let error as ContentUpdateError {
            throw error
        } catch {
            throw ContentUpdateError.downloadFailed(error.localizedDescription)
        }
    }

    private func decodeAndValidatePack(data: Data) throws -> SentencePack {
        // Reuse repository decoder path
        if let pack = try? decoder.decode(SentencePack.self, from: data) {
            guard !pack.sentences.isEmpty else {
                throw ContentUpdateError.invalidPack("句子列表为空")
            }
            // light validation
            var seen = Set<String>()
            for s in pack.sentences {
                if s.english.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    throw ContentUpdateError.invalidPack("存在空英文句子")
                }
                if seen.contains(s.id) {
                    throw ContentUpdateError.invalidPack("重复 ID：\(s.id)")
                }
                seen.insert(s.id)
            }
            return pack
        }
        if let array = try? decoder.decode([Sentence].self, from: data), !array.isEmpty {
            let version = array.map(\.contentVersion).max() ?? 1
            return SentencePack(schemaVersion: 1, contentVersion: version, sentences: array)
        }
        throw ContentUpdateError.invalidPack("无法解析 JSON")
    }

    private func install(
        pack: SentencePack,
        manifest: RemoteContentManifest,
        manifestURL: URL
    ) throws {
        let packURL = try paths.fileURL(AppConstants.FileName.downloadedPack)
        let manifestFileURL = try paths.fileURL(AppConstants.FileName.contentManifest)
        let packData = try encoder.encode(pack)
        let manifestData = try encoder.encode(manifest)
        try atomicWrite(packData, to: packURL)
        try atomicWrite(manifestData, to: manifestFileURL)
        try writeState(
            ContentUpdateState(
                installedVersion: pack.contentVersion,
                lastCheckedAt: Date(),
                lastSuccessAt: Date(),
                lastError: nil,
                lastManifestURL: manifestURL.absoluteString,
                lastSentenceCount: pack.sentences.count
            )
        )
    }

    private func rememberFailure(_ outcome: ContentUpdateOutcome, manifestURL: String?) async {
        guard case .failed(let message) = outcome else { return }
        var state = loadState()
        state.lastCheckedAt = Date()
        state.lastError = message
        state.lastManifestURL = manifestURL ?? state.lastManifestURL
        state.installedVersion = activeContentVersion()
        try? writeState(state)
    }

    // MARK: - Persistence helpers

    private func readState() throws -> ContentUpdateState {
        let url = try paths.fileURL(AppConstants.FileName.contentUpdateState)
        guard FileManager.default.fileExists(atPath: url.path) else { return .empty }
        let data = try Data(contentsOf: url)
        return try decoder.decode(ContentUpdateState.self, from: data)
    }

    private func writeState(_ state: ContentUpdateState) throws {
        let url = try paths.fileURL(AppConstants.FileName.contentUpdateState)
        try atomicWrite(try encoder.encode(state), to: url)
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

    // MARK: - Utils

    public static func sha256Hex(_ data: Data) -> String {
        let digest = SHA256.hash(data: data)
        return digest.map { String(format: "%02x", $0) }.joined()
    }

    /// 简易语义版本比较：`1.0.0` vs `1.2`
    public static func compareVersions(_ lhs: String, _ rhs: String) -> ComparisonResult {
        let l = lhs.split(separator: ".").compactMap { Int($0) }
        let r = rhs.split(separator: ".").compactMap { Int($0) }
        let count = max(l.count, r.count)
        for i in 0..<count {
            let a = i < l.count ? l[i] : 0
            let b = i < r.count ? r[i] : 0
            if a < b { return .orderedAscending }
            if a > b { return .orderedDescending }
        }
        return .orderedSame
    }
}
