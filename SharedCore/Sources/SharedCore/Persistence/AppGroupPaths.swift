import Foundation

public struct AppGroupPaths: Sendable {
    public static let shared = AppGroupPaths()

    public var containerURL: URL? {
        FileManager.default.containerURL(
            forSecurityApplicationGroupIdentifier: AppConstants.appGroupID
        )
    }

    public func supportDirectory() throws -> URL {
        guard let container = containerURL else {
            // Simulator / pre-entitlement fallback for local dev
            let fallback = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
                .appendingPathComponent("OneLineDev", isDirectory: true)
            try FileManager.default.createDirectory(at: fallback, withIntermediateDirectories: true)
            return fallback
        }
        let dir = container
            .appendingPathComponent("Library", isDirectory: true)
            .appendingPathComponent("Application Support", isDirectory: true)
            .appendingPathComponent("OneLine", isDirectory: true)
        try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        return dir
    }

    public func fileURL(_ name: String) throws -> URL {
        try supportDirectory().appendingPathComponent(name)
    }
}
