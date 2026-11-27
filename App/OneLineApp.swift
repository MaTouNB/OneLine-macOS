import SwiftUI
import AppKit
import SharedCore

@main
struct OneLineApp: App {
    @State private var selectedTab: AppTab = .today
    @State private var autoSpeakToday = false

    var body: some Scene {
        // 使用单一 Window，避免每次 URL/激活都新开一个窗口
        Window("One Line", id: "main") {
            ContentView(selectedTab: $selectedTab, autoSpeakToday: $autoSpeakToday)
                .frame(minWidth: 520, minHeight: 420)
                .task {
                    await ContentUpdateBootstrap.runIfNeeded()
                    applyPendingRoute()
                }
                .onReceive(NotificationCenter.default.publisher(for: NSApplication.didBecomeActiveNotification)) { _ in
                    applyPendingRoute()
                }
        }
        .defaultSize(width: 720, height: 560)
        .commands {
            CommandGroup(replacing: .newItem) {}
        }

        Settings {
            SettingsView()
        }
    }

    private func applyPendingRoute() {
        guard let route = LaunchRouteStore.consumePending() else { return }
        switch route {
        case .today:
            selectedTab = .today
            autoSpeakToday = false
        case .favorites:
            selectedTab = .favorites
            autoSpeakToday = false
        case .speakToday:
            selectedTab = .today
            autoSpeakToday = true
        }
    }
}

enum AppTab: String, CaseIterable, Identifiable {
    case today
    case history
    case favorites
    case settings

    var id: String { rawValue }

    var title: String {
        switch self {
        case .today: return "今日"
        case .history: return "历史"
        case .favorites: return "收藏"
        case .settings: return "设置"
        }
    }

    var systemImage: String {
        switch self {
        case .today: return "sun.max"
        case .history: return "calendar"
        case .favorites: return "heart"
        case .settings: return "gearshape"
        }
    }
}

struct ContentView: View {
    @Binding var selectedTab: AppTab
    @Binding var autoSpeakToday: Bool

    var body: some View {
        NavigationSplitView {
            List(AppTab.allCases, selection: Binding(
                get: { selectedTab },
                set: { if let v = $0 { selectedTab = v } }
            )) { tab in
                Label(tab.title, systemImage: tab.systemImage)
                    .tag(tab)
            }
            .navigationSplitViewColumnWidth(min: 160, ideal: 180)
            .listStyle(.sidebar)
        } detail: {
            switch selectedTab {
            case .today:
                TodayView(autoSpeak: autoSpeakToday)
                    .id("today-\(autoSpeakToday)") // 触发朗读时刷新 task
            case .history:
                HistoryView()
            case .favorites:
                FavoritesView()
            case .settings:
                SettingsView()
            }
        }
        // 仍支持旧的 oneline:// 链接（分享等），但 Widget 不再依赖它
        .onOpenURL { url in
            handleDeepLink(url)
        }
    }

    private func handleDeepLink(_ url: URL) {
        guard url.scheme == AppConstants.urlScheme else { return }
        let host = url.host ?? ""
        let speak = URLComponents(url: url, resolvingAgainstBaseURL: false)?
            .queryItems?
            .contains(where: { $0.name == "speak" && ($0.value == "1" || $0.value == "true") })
            ?? false

        switch host {
        case "today":
            selectedTab = .today
            autoSpeakToday = speak
        case "favorites":
            selectedTab = .favorites
            autoSpeakToday = false
        case "settings":
            selectedTab = .settings
            autoSpeakToday = false
        case "sentence":
            selectedTab = .today
            autoSpeakToday = speak
        default:
            selectedTab = .today
            autoSpeakToday = false
        }
    }
}
