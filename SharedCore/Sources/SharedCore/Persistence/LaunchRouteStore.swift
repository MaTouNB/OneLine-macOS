import Foundation

/// Widget Intent → 主 App 的轻量路由（App Group UserDefaults，避免 oneline:// 连开多窗）
public enum LaunchRoute: String, Sendable {
    case today
    case favorites
    case speakToday
}

public enum LaunchRouteStore {
    private static let suiteName = AppConstants.appGroupID
    private static let key = "pendingLaunchRoute"

    private static var suite: UserDefaults? {
        UserDefaults(suiteName: suiteName)
    }

    public static func setPending(_ route: LaunchRoute) {
        suite?.set(route.rawValue, forKey: key)
        suite?.synchronize()
    }

    /// 读取并清除
    public static func consumePending() -> LaunchRoute? {
        guard let raw = suite?.string(forKey: key) else { return nil }
        suite?.removeObject(forKey: key)
        suite?.synchronize()
        return LaunchRoute(rawValue: raw)
    }
}
