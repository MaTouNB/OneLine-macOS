import Foundation

#if canImport(WidgetKit)
import WidgetKit
import SharedCore

enum WidgetCenterBridge {
    /// 只刷新本 App 的 DailySentence timeline。
    /// 不要再调 `reloadAllTimelines()`：双重 reload 会让 macOS 反复解档交互按钮，加重「过一会儿变空白」。
    static func reload() {
        WidgetCenter.shared.reloadTimelines(ofKind: AppConstants.widgetKind)
    }
}
#else
enum WidgetCenterBridge {
    static func reload() {}
}
#endif
