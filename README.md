# One Line（一句）

macOS 每日一句英语桌面小组件。

## 文档

| 文件 | 用途 |
|------|------|
| `GOAL_PROMPT.md` | **Goal 提示词（复制用）** |
| `GOAL_开发路径.md` | 关卡与验收 |
| `开发任务清单.md` | 任务勾选 |
| `OneLine_macOS每日一句英语桌面小组件_开发文档_v1.0.md` | 完整 PRD/TDD |
| `docs/数据存放说明.md` | App Group / 文件约定 |
| `docs/变更记录.md` | **实现变更日志（改代码必写）** |

## Xcode 装好后（第一次）

```bash
# 1. 切换到完整 Xcode（不要只用 Command Line Tools）
sudo xcode-select -s /Applications/Xcode.app/Contents/Developer
sudo xcodebuild -license accept   # 若提示

# 2. 生成工程（二选一）
brew install xcodegen             # 若尚未安装
cd /path/to/workspace/Documents/Project/OneLine
xcodegen generate
open OneLine.xcodeproj

# 3. 在 Xcode 中
# - Signing & Capabilities → 选你的 Team
# - 确认 App Groups: group.com.karl.oneline（App + Widget 两端）
# - Scheme 选 OneLine，Run
```

## 只测 SharedCore（不依赖 Widget 签名）

```bash
cd SharedCore
swift test
```

## 当前进度（2026-07-21）

- G1 骨架 ✅ 真机已加三尺寸 Widget  
- G2 主路径 ✅（今日/历史/收藏/发音/设置/中号收藏）；缺 Onboarding  
- G3 客户端 ✅；真实 GitHub Release 待部署  
- 已修：Widget 收藏切后台变空白（无参 Intent + 自绘按钮）  
- 已调：Widget 字号加大（中号英文 title3 / 大号 title2）  
- 变更细节见 `docs/变更记录.md`

## 桌面出现 / 更新 One Line 小组件（必须签名 Run）

1. Scheme 选 **OneLine**（不是 `One Line` 字符串）→ **Run**
2. 确认 **App Groups**：`group.com.karl.oneline`（App + Widget）
3. 改 Widget 代码后：Run 一次；若仍旧样式，删除桌面组件再添加
4. 若库里找不到：

```bash
killall chronod 2>/dev/null
killall WidgetKitExtension 2>/dev/null
# 再从 Xcode Run 一次
```

**注意**：`CODE_SIGNING_ALLOWED=NO` 的包**永远不会**出现在小组件库里。
