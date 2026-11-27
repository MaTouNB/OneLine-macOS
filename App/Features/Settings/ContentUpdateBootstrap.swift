import Foundation
import SharedCore

/// App 启动时可选静默检查内容更新（失败不影响使用）。
enum ContentUpdateBootstrap {
    static func runIfNeeded() async {
        let prefs = (try? await SharedStore.shared.load()) ?? .default
        guard prefs.autoCheckContentUpdate else { return }
        let url = prefs.contentUpdateURL ?? AppConstants.defaultContentManifestURL
        guard let url, !url.isEmpty else { return }

        let appVersion = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0.0"
        _ = await ContentUpdateService.shared.checkAndUpdate(
            manifestURLString: url,
            appVersion: appVersion,
            force: false
        )
        WidgetCenterBridge.reload()
    }
}
