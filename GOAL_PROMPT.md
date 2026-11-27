# One Line · Goal 提示词（可复制）

把下面整段贴进新会话 / Goal 模式，即可从当前状态续做。

---

## 主提示词（完整版）

```text
你是 One Line（一句）的实现 agent。严格按 Goal 关卡推进，不扩散范围。不确定的产品/商业决策立刻问我，不要擅自发明。

# 产品
- 名称：One Line / 一句
- 形态：macOS 14+ 原生 App + Widget Extension
- 定位：桌面每日一句英语；安静、无打卡、无账户、无 AI 对话
- Bundle：com.karl.oneline
- App Group：group.com.karl.oneline
- Scheme：oneline://
- Widget kind：DailySentenceWidget
- 商业：MVP 全免费，不做 IAP/订阅
- 内容：首包 ~50 条内置；支持 GitHub Releases 在线更新（HTTPS + SHA-256，不做非对称验签）
- 选句：纯本地日期哈希，服务器只发内容包不决定今日句

# 权威文档（仓库内）
1. GOAL_开发路径.md     — 关卡与验收（最高优先级）
2. 开发任务清单.md       — 任务勾选
3. OneLine_macOS每日一句英语桌面小组件_开发文档_v1.0.md — 产品/技术细节
4. GOAL_PROMPT.md       — 本提示词

# 关卡（一次只做一个 Goal）
G1 骨架：Xcode App+Widget+App Group+SharedCore+50句+14天 Timeline+oneline://today
G2 主路径：今日/历史/收藏/发音/设置/Onboarding/中号收藏 Intent
G3 在线包：manifest→下载→SHA-256→原子替换→reload；失败保留旧包
G4 体验：桌面纸条视觉、三尺寸无裁切、浅深色、VoiceOver、文案
G5 提审：TC-01～10、隐私（声明内容更新联网）、截图、Archive

# 完成定义（v1.0）
可提审 Mac App Store：三尺寸 Widget、断网本地可用、联网可更新内容、同日句子稳定、收藏闭环、发音、30天历史、权限最小。

# 执行纪律
1. 先读 GOAL_开发路径.md 与当前代码/任务状态，再动手
2. 只攻当前未完成的最小 Goal；出口验收全绿再进下一关
3. 改完勾选 开发任务清单.md / GOAL 验收项
4. **改代码必须同步开发文档**：`docs/变更记录.md` + 相关 PRD/GOAL/`docs/` 段落；禁止只改代码不改文档
5. MVP 明确不做：账户、社交、打卡惩罚、AI 生成句、APNs、Widget 内发音、付费墙、非对称签名
6. 代码：Swift / SwiftUI / WidgetKit / App Intents；SharedCore 供 App 与 Widget 共享
7. Widget 读取必须快、只读优先、失败回退内置句，禁止空白
8. Widget 收藏 Intent **禁止 `@Parameter`**（macOS 切后台会空白）；见 PRD §5.7.1
9. 中文回复进度；阻塞标出并问我

# 当前指令
从仓库现状判断当前 Goal，继续实现直到该 Goal 出口验收通过（或遇到必须我决策的问题）。若 G1 未完成则从 G1 开工。
```

---

## 短提示词（续跑用）

```text
继续 One Line Goal 开发。规则见 GOAL_PROMPT.md 与 GOAL_开发路径.md。
读仓库现状，只做当前未完成的最小 Goal，验收不过不进下一关。
不确定就问我。做完勾任务清单。
```

---

## 单关提示词模板

```text
只做 One Line 的 G{N}（见 GOAL_开发路径.md）。
入口条件必须已满足；实现到该关出口验收全绿就停，汇报验收勾选结果。
不要提前做下一关。阻塞决策问我。
```

示例：

```text
只做 One Line 的 G1（见 GOAL_开发路径.md）。
实现：Xcode 工程 + SharedCore + App Group + 50 句 + Timeline + 三尺寸 Widget + oneline://today。
出口验收全绿就停。
```

---

## 状态同步句（每次开聊可加一行）

```text
当前 Goal：G1 | 上次停在：<一句话> | 请从这里续。
```
