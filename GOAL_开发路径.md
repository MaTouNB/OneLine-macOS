# One Line · Goal 开发路径

> 终点：**可提审的 Mac App Store v1.0**  
> 模式：Goal 驱动 · 按关卡解锁 · 不确定项当场问人  
> 更新日期：2026-07-19

---

## 0. 已冻结决策（不再摇摆）

| ID | 决策 | 结论 |
|----|------|------|
| D-01 | 产品名 | **One Line**（中文：**一句**） |
| D-02 | Bundle | `com.karl.oneline` · App Group `group.com.karl.oneline` |
| D-03 | 最低系统 | **macOS 14.0**（Widget 内收藏 Intent 可用） |
| D-04 | 商业 | **MVP 全免费**；商业化后置 |
| D-05 | 联网 | **MVP 含句子包在线更新** |
| D-06 | 托管 | **GitHub Releases / raw**（manifest + pack JSON） |
| D-07 | 完整性 | **HTTPS + SHA-256**（不做非对称验签） |
| D-08 | 首包内容 | **约 50 条种子句**跑通提审；持续用在线包扩充 |
| D-09 | 环境 | **本机有 Xcode**，可直接建工程 |
| D-10 | 界面语言 | 简中 + 英文（沿用文档默认） |

**深层链接 scheme：** `oneline://`  
**Widget kind：** `DailySentenceWidget`  
**内容更新 base（占位，部署时填真实仓库）：**  
`https://github.com/<owner>/<repo>/releases/download/<tag>/`

---

## 1. 总 Goal

```text
G0  决策冻结 ✅
G1  可编译骨架：App + Widget + App Group + 本地每日一句
G2  主路径完整：今日 / 历史 / 收藏 / 发音 / 设置 / Onboarding
G3  在线内容包：检查更新 → 校验 SHA-256 → 原子替换 → 刷新 Widget
G4  体验达标：三尺寸排版、浅深色、VoiceOver、错误兜底
G5  提审就绪：测试清单、隐私、截图文案、Archive 包
```

**完成定义（DoD · 对齐文档 20.1，按已定决策微调）**

- [ ] 可安装并添加小 / 中 / 大 Widget  
- [ ] 断网时：内置 50 句仍每日切换；历史 / 收藏 / 发音可用  
- [ ] 联网时：能拉取新 pack，失败保留旧包  
- [ ] 同日句子稳定；中号收藏与主 App 一致  
- [ ] 今日 + 最近 30 天历史 + 收藏  
- [ ] 系统语音可播、可配  
- [ ] 无关键裁切；浅/深色与 VoiceOver 基本可用  
- [ ] 权限最小；隐私标签声明「内容更新会联网」  
- [ ] Archive 可提交审核  

---

## 2. 关卡路径（严格顺序）

每关有 **入口条件 → 任务 → 出口验收**。未过验收不进下一关。

### G1 · 可编译骨架（约 4–6 天）

**入口：** 决策已冻结  

| 序 | 任务 | 产出 |
|----|------|------|
| 1 | 建 Xcode 工程：`OneLine` App + Widget Extension | 工程可打开 |
| 2 | Entitlements：Sandbox + App Group `group.com.karl.oneline` | 两端一致 |
| 3 | `SharedCore`（本地 Package）：Models / Repository / Selection / SharedStore | App+Widget 共链 |
| 4 | 内置 `bundled_sentences.json`（50 条）+ schema | 校验脚本绿 |
| 5 | 日期键 + 稳定哈希选句；14 天 Timeline | 同日不跳句 |
| 6 | 小/中/大 Widget 能显示英文（+ 可选中文） | 桌面可见 |
| 7 | 点击 Widget → `oneline://today` 打开主 App 今日页壳 | 深层链接通 |

**出口验收**

- [ ] Release 配置可跑  
- [ ] 完全断网 Widget 不空白  
- [ ] TC-01：同日多次刷新 ID 不变  

**失败回退：** App Group 读失败 → 打包内兜底句池  

---

### G2 · 主路径完整（约 7–10 天）

**入口：** G1 出口全绿  

| 序 | 任务 | 产出 |
|----|------|------|
| 1 | 今日页：英/中/短语/收藏/复制 | P0 详情 |
| 2 | `AVSpeechSynthesizer` + 语速/voice 设置 | 发音 P0 |
| 3 | `FavoriteStore` + 中号 `ToggleFavoriteIntent` + reload | 收藏闭环 |
| 4 | 历史页：30 天 `DailyRecord` | 本地历史 |
| 5 | 收藏页：列表 + 搜索（英/中/短语） | 本地收藏 |
| 6 | 设置：显示模式、声音、隐私说明、重置/修复 | 设置 P0 |
| 7 | Onboarding ≤3 屏 + 添加 Widget 引导 | 首次体验 |
| 8 | 小号 smallEligible / 大号内容降级 / 动态字号 | 布局 P0 |

**出口验收**

- [ ] TC-05：Widget 收藏 → 主 App 可见  
- [ ] 发音可播；失败有温和文案  
- [ ] 无账户、无付费墙（全免费）  

**本关明确不做：** 订阅、IAP、账户、社交  

---

### G3 · 在线内容包（约 3–5 天）· **相对原文档新增关键路径**

**入口：** G2 主路径可用；内置 50 句稳定  

| 序 | 任务 | 产出 |
|----|------|------|
| 1 | 约定协议：`manifest.json` + `pack-vN.json` | 文档 + 样例文件 |
| 2 | `ContentUpdateService`：拉 manifest → 比 version → 下 pack → SHA-256 → 原子写入 App Group | 客户端 |
| 3 | 设置页：「检查内容更新」+ 上次更新时间/版本 + 失败文案 | UI |
| 4 | 可选：启动后静默检查（默认开、可关；失败静默） | 策略 |
| 5 | GitHub Release 发布流程说明 + 示例 pack（v2 多几句即可） | 运营侧 |
| 6 | 隐私：设置与商店声明「为更新句子会访问网络」 | 合规 |
| 7 | 网络 entitlement（出站 client）；无则下载失败有提示 | 沙盒 |

**协议（MVP）**

```http
GET {base}/manifest.json
```

```json
{
  "version": 2,
  "minimumAppVersion": "1.0.0",
  "url": "https://github.com/<owner>/<repo>/releases/download/content-v2/pack-v2.json",
  "sha256": "<hex>",
  "publishedAt": "2026-07-19T00:00:00Z",
  "sentenceCount": 80
}
```

校验顺序：`minimumAppVersion` → 下载到临时文件 → `sha256` 一致 → `replaceItem` 原子替换 → 更新 local manifest → `reloadTimelines`。  
任一步失败：**保留旧包**，文案：「新句子包没有下载完成，现有内容仍可正常使用。」

**出口验收**

- [ ] TC-10：校验成功替换；故意错 SHA 保留旧包  
- [ ] 断网 30 天模拟：本地功能不受影响  
- [ ] 更新后选句使用新 `contentVersion`（与哈希种子一致）  

**仍不做：** 非对称签名、账户、浏览历史上传、APNs  

---

### G4 · 体验达标（约 4–6 天）

**入口：** G2 + G3 可用  

| 序 | 任务 | 产出 |
|----|------|------|
| 1 | 「桌面纸条」视觉：浅/深色、对比度 | 视觉 |
| 2 | 50 条 × 三尺寸挤布局扫描 | 无关键裁切 |
| 3 | VoiceOver 顺序与收藏状态 | 无障碍 |
| 4 | String Catalog 简中/英 | 本地化 |
| 5 | 错误/空状态文案（文档 15.3） | 情绪一致 |
| 6 | （P1）卡片导出 / 历史过滤 / 本地通知 — 时间够再做 | 增强 |

**出口验收**

- [ ] TC-04 / TC-08 / TC-09  
- [ ] 自己愿意把中号 Widget 留在桌面 ≥ 3 天（主观门）  

---

### G5 · 提审就绪（约 4–6 天）

**入口：** G4 出口  

| 序 | 任务 | 产出 |
|----|------|------|
| 1 | 单测：选句、过滤、SHA、layoutTier | Tests 绿 |
| 2 | TC-01～10 清单勾完 | QA |
| 3 | App Privacy：联网仅用于内容更新；不收集用户内容 | 标签 |
| 4 | 隐私政策页（可 GitHub Pages 静态） | URL |
| 5 | 商店截图 4+、描述、关键词 | 素材 |
| 6 | Archive + 自检附录 B | 提审包 |
| 7 | 内容声明：首包约 50 句，支持应用内更新扩充 | 审核话术 |

**出口验收 = 总 Goal DoD 全勾** → 可点 Submit  

---

## 3. 时间盒（单人参考）

| Goal | 天数 | 累计 |
|------|------|------|
| G1 骨架 | 4–6 | 4–6 |
| G2 主路径 | 7–10 | 11–16 |
| G3 在线包 | 3–5 | 14–21 |
| G4 体验 | 4–6 | 18–27 |
| G5 提审 | 4–6 | **22–33 工作日** |

比原文档略收紧：内容不做满 500 首发，把时间让给 **G3 联网更新** 与提审。

---

## 4. 工程结构（落地时按此建）

```text
OneLine/
├─ App/
│  ├─ OneLineApp.swift
│  └─ Features/{Today,History,Favorites,Settings,Onboarding,Update}
├─ Widgets/
│  ├─ OneLineWidgetBundle.swift
│  ├─ SentenceProvider.swift
│  ├─ Views/{Small,Medium,Large}WidgetView.swift
│  └─ Intents/ToggleFavoriteIntent.swift
├─ SharedCore/                    # Swift Package
│  ├─ Models/
│  ├─ Repositories/
│  ├─ Selection/
│  ├─ Persistence/
│  ├─ ContentUpdate/              # G3
│  └─ DesignSystem/
├─ Resources/Sentences/
│  └─ bundled_sentences.json      # ~50
├─ ContentPipeline/               # 仓库侧：校验 + 发 Release 说明
│  ├─ validate_sentences.swift 或脚本
│  └─ sample_manifest.json
└─ Tests/
```

---

## 5. 风险与缓解（Goal 视角）

| 风险 | 影响 | 缓解 |
|------|------|------|
| 首包仅 50 句，审核嫌薄 | 拒审 | 主 App 功能完整 + 说明可更新；截图强调历史/收藏/发音 |
| GitHub raw/Release 国内访问 | 更新失败 | 失败静默/可手动重试；核心离线可用 |
| SHA 流程写错导致「永远更不了」 | 运营事故 | G3 必测错 hash / 旧包保留 |
| Widget 零点不准 | 体验 | 14 天 timeline；文案不承诺整点 |
| 免费后续变现 | 商业 | MVP 不埋 IAP；1.x 再加主题/扩展包 |

---

## 6. 当前状态与下一步

| 项 | 状态 |
|----|------|
| 产品/技术决策 | ✅ 已冻结（本文 §0） |
| 任务清单 | 见 `开发任务清单.md` |
| Goal 提示词 | 见 `GOAL_PROMPT.md` |
| SharedCore + 50 句 + App/Widget 源码 | ✅ 已落地 |
| Xcode / 签名 Run / 真机加 Widget | ✅ 已跑通（2026-07） |
| G1 骨架（工程+选句+Timeline+三尺寸） | ✅ 代码完成；桌面已验证 |
| G2 主路径（今日/历史/收藏/发音/设置/Intent） | ✅ 主体完成；**缺 Onboarding** |
| G3 在线包客户端 | ✅ 已有 Service + 设置 UI + 样例 pack |
| Widget 收藏空白 bug | ✅ 2026-07-21：无参 Intent；收藏与发音/打开同 `WidgetGlyphLabel`（开窗后白条） |
| Widget 字号加大 | ✅ 2026-07-21：中号英文 title3 / 大号 title2 等 |
| Widget 去日期 + 纯英文/复制 | ✅ 2026-07-21：纸条布局；PreferenceSnapshot；CopyTodayIntent |
| Widget Editorial 视觉 | ✅ 2026-07-21：serif 摘句、脚注中文、仅心+复制 |
| **下一动作** | 补 Onboarding；G3 真实 manifest 托管；同步勾任务清单 |

### 执行纪律

1. **一次只攻一个 Goal**（当前可收尾 G2 缺口 / 体验）。  
2. **出口验收不过不进下一关**。  
3. **不确定就问**，不默认发明产品决策。  
4. 内容编辑与工程可并行：50 句种子可先 AI/草稿，你事后改自然度。  
5. **改代码必同步开发文档**（PRD / GOAL / `docs/` / `docs/变更记录.md`），避免文档落后于真机。  

---

## 7. 仍可能要你拍板的点（未阻塞 G1）

进入对应阶段前再问：

| 何时 | 问题 |
|------|------|
| G3 前 | GitHub 仓库名 / owner（公开 content 仓还是挂在产品仓） |
| G5 前 | 隐私政策域名；开发者账号 Team ID；商店副标题文案偏好 |
| G4 中 | 是否要做 P1：卡片导出、本地通知、「今天再看一句」 |

**G1 无需再问，可直接开工。**
