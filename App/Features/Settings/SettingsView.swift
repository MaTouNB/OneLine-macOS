import SwiftUI
import SharedCore

struct SettingsView: View {
    @State private var preferences = UserPreferences.default
    @State private var activeVersion: Int = 1
    @State private var bundledVersion: Int = 1
    @State private var usingDownloaded = false
    @State private var updateState = ContentUpdateState.empty
    @State private var statusText: String?
    @State private var isChecking = false
    @State private var manifestURLDraft: String = ""

    var body: some View {
        Form {
            Section {
                Picker("语言", selection: $preferences.languageMode) {
                    Text("中英双语").tag(LanguageMode.bilingual)
                    Text("纯英文").tag(LanguageMode.englishOnly)
                }
                Toggle("显示短语", isOn: $preferences.showPhrase)
            } header: {
                Text("显示")
            } footer: {
                Text("「纯英文」会隐藏主 App 与桌面小组件中的中文（含释义）；「显示短语」控制小组件是否展示短语行。改后会刷新小组件。")
            }

            Section {
                LabeledContent("当前使用版本", value: "v\(activeVersion)")
                LabeledContent("内置版本", value: "v\(bundledVersion)")
                LabeledContent("内容来源", value: usingDownloaded ? "在线句子包" : "App 内置")
                if let count = updateState.lastSentenceCount {
                    LabeledContent("句子数量", value: "\(count)")
                }
                if let checked = updateState.lastCheckedAt {
                    LabeledContent("上次检查", value: format(checked))
                }
                if let ok = updateState.lastSuccessAt {
                    LabeledContent("上次成功", value: format(ok))
                }

                Toggle("启动时自动检查更新", isOn: $preferences.autoCheckContentUpdate)

                TextField("Manifest URL (HTTPS)", text: $manifestURLDraft, axis: .vertical)
                    .lineLimit(2...4)
                    .textFieldStyle(.roundedBorder)
                    .font(.caption)
                    .disableAutocorrection(true)

                HStack {
                    Button {
                        Task { await checkUpdate(force: false) }
                    } label: {
                        if isChecking {
                            ProgressView()
                                .controlSize(.small)
                            Text("检查中…")
                        } else {
                            Text("检查更新")
                        }
                    }
                    .disabled(isChecking)

                    Button("强制重新下载") {
                        Task { await checkUpdate(force: true) }
                    }
                    .disabled(isChecking)

                    if usingDownloaded {
                        Button("恢复内置内容", role: .destructive) {
                            Task { await resetBundled() }
                        }
                        .disabled(isChecking)
                    }
                }

                if let statusText {
                    Text(statusText)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .textSelection(.enabled)
                }

                Text("流程：拉取 manifest → 下载句子包 → SHA-256 校验 → 写入本机。失败则保留旧内容。选句始终在本地完成。")
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
            } header: {
                Text("内容更新")
            } footer: {
                Text("可把 GitHub Releases / raw 的 manifest.json 地址填在上方。发布说明见 ContentPipeline/README.md。")
            }

            Section("隐私") {
                Text("One Line 不读取你的文档、浏览器或键盘输入。句子、收藏与历史默认只在本机。仅在检查/下载内容包时访问网络。")
                    .font(.callout)
                    .foregroundStyle(.secondary)
            }

            Section("数据位置") {
                Text("用户数据在 App Group：`group.com.karl.oneline` 下的 Application Support/OneLine/。内置句子在 App 包内，下载的句子包覆盖「当前使用」但不删内置。")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Section("小组件") {
                Text("桌面空白处二次点击 → 编辑小组件 → 添加「One Line」。更新内容后会自动请求刷新小组件。")
                    .font(.callout)
                    .foregroundStyle(.secondary)
            }

            Section("关于") {
                LabeledContent("产品", value: "\(AppConstants.appNameChinese) / \(AppConstants.appName)")
                LabeledContent("Bundle", value: AppConstants.bundleID)
                LabeledContent("App 版本", value: appVersionString)
            }
        }
        .formStyle(.grouped)
        .navigationTitle("设置")
        .task {
            await refreshMeta()
            if preferences.autoCheckContentUpdate {
                // 静默检查：有配置 URL 才跑
                let url = effectiveManifestURL
                if url != nil {
                    await checkUpdate(force: false, silent: true)
                }
            }
        }
        .onChange(of: preferences) { _, newValue in
            Task {
                var toSave = newValue
                toSave.contentUpdateURL = normalizedDraftURL
                try? await SharedStore.shared.save(toSave)
                WidgetCenterBridge.reload()
            }
        }
        .onChange(of: manifestURLDraft) { _, _ in
            // 防抖式写入由离开焦点时 preferences onChange 覆盖；这里同步字段
            preferences.contentUpdateURL = normalizedDraftURL
        }
    }

    private var appVersionString: String {
        let v = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
        let b = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "1"
        return "\(v) (\(b))"
    }

    private var normalizedDraftURL: String? {
        let t = manifestURLDraft.trimmingCharacters(in: .whitespacesAndNewlines)
        return t.isEmpty ? nil : t
    }

    private var effectiveManifestURL: String? {
        normalizedDraftURL ?? AppConstants.defaultContentManifestURL
    }

    @MainActor
    private func refreshMeta() async {
        preferences = (try? await SharedStore.shared.load()) ?? .default
        manifestURLDraft = preferences.contentUpdateURL
            ?? AppConstants.defaultContentManifestURL
            ?? ""
        activeVersion = await ContentUpdateService.shared.activeContentVersion()
        bundledVersion = await ContentUpdateService.shared.bundledContentVersion()
        usingDownloaded = await ContentUpdateService.shared.isUsingDownloadedPack()
        updateState = await ContentUpdateService.shared.loadState()
        if updateState.lastSentenceCount == nil {
            // 估算当前句数
            if let all = try? BundledSentenceRepository.loadDefault().allSentences() {
                updateState.lastSentenceCount = all.count
            }
        }
    }

    @MainActor
    private func checkUpdate(force: Bool, silent: Bool = false) async {
        isChecking = true
        if !silent { statusText = "正在检查…" }
        defer { isChecking = false }

        // 先保存 URL
        preferences.contentUpdateURL = normalizedDraftURL
        try? await SharedStore.shared.save(preferences)

        let outcome = await ContentUpdateService.shared.checkAndUpdate(
            manifestURLString: effectiveManifestURL,
            appVersion: Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0.0",
            force: force
        )

        await refreshMeta()
        WidgetCenterBridge.reload()

        switch outcome {
        case .alreadyLatest(let v):
            statusText = silent ? statusText : "已是最新（v\(v)）。"
        case .updated(let from, let to, let count):
            statusText = "已更新 v\(from) → v\(to)，共 \(count) 句。"
        case .skippedAppTooOld(let min):
            statusText = "此内容包需要 App ≥ \(min)，已跳过。"
        case .failed(let message):
            statusText = "新句子包没有下载完成：\(message)。现有内容仍可正常使用。"
        }
    }

    @MainActor
    private func resetBundled() async {
        do {
            try await ContentUpdateService.shared.resetToBundled()
            await refreshMeta()
            WidgetCenterBridge.reload()
            statusText = "已恢复为内置句子包。"
        } catch {
            statusText = "恢复失败：\(error.localizedDescription)"
        }
    }

    private func format(_ date: Date) -> String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "zh_CN")
        f.dateStyle = .medium
        f.timeStyle = .short
        return f.string(from: date)
    }
}
