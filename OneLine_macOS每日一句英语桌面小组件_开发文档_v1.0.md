# One Line

> 一句 · macOS 每日一句英语桌面小组件

## 产品定位

每天在 Mac 桌面留下一句英语。偶尔看见、顺手听见，便算今天和英语见过面。

| 项目 | 说明 |
|---|---|
| 形态 | macOS 原生 App + Widget Extension |
| 模式 | 纯本地优先，可选联网内容更新 |
| 最低系统 | macOS 14.0（建议） |
| 技术栈 | Swift / SwiftUI / WidgetKit / App Intents |

## 产品与开发文档

版本：v1.0 · 文档状态：可进入原型开发 · 日期：2026-07-19

# 文档说明
本文件同时承担产品需求文档（PRD）与技术设计文档（TDD）的作用。

| **项目**         | **内容**                                     |
|------------------|----------------------------------------------|
| **产品名称**     | 一句 / One Line（暂定）                      |
| **文档版本**     | v1.0                                         |
| **目标读者**     | 独立开发者、UI/UX 设计师、内容编辑、测试人员 |
| **开发目标**     | 完成可上架 Mac App Store 的 MVP 版本         |
| **默认发行模式** | 一次性买断或免费基础版 + 主题/句子包内购     |
| **数据策略**     | 默认纯本地；不要求账户；联网能力可完全关闭   |

> **文档中的关键假设**  
> 本方案以 macOS 14.0 为最低部署目标，以支持桌面小组件与 App Intents 轻量交互。若决定兼容 macOS 13，需要移除组件内按钮，改为点击组件打开主 App。

# 目录
| **章节 1–11**            | **章节 12–附录**       |
|--------------------------|------------------------|
| 1\. 产品概述与定位       | 2\. 用户与使用场景     |
| 3\. 产品原则与范围边界   | 4\. 信息架构与核心流程 |
| 5\. Widget 规格设计      | 6\. 主 App 功能规格    |
| 7\. 句子内容系统         | 8\. 每日选句与刷新机制 |
| 9\. 交互、视觉与情绪设计 | 10\. 技术架构          |
| 11\. 数据模型与存储      | 12\. 可选联网架构      |
| 13\. 权限、隐私与安全    | 14\. 无障碍与本地化    |
| 15\. 性能与可靠性        | 16\. 测试方案          |
| 17\. 里程碑与工作量      | 18\. 风险清单          |
| 19\. 上架与运营          | 20\. 验收标准与路线图  |
| 附录 A-C                 |                        |

# 1. 产品概述与定位
## 1.1 一句话定义
一个安静地待在 Mac 桌面上的英语句子小组件：每天自动更换一句，提供中文释义、短语说明与系统发音，但不制造学习焦虑。

## 1.2 核心问题
现有英语学习产品通常要求用户主动打开、连续打卡、完成课程或承受提醒压力。对于只想“保持一点英语接触”的用户，这些机制往往过重。与此同时，状态栏不适合承载长句；桌面 Widget 可以自然换行，用户无需主动操作便能偶然看见。

## 1.3 核心价值
| **价值层**   | **具体体现**                                                       |
|--------------|--------------------------------------------------------------------|
| **功能价值** | 每天稳定展示一句英语；支持翻译、短语、发音、收藏与历史。           |
| **情绪价值** | 不评分、不催促、不显示断签；句子像桌面上的一张小纸条。             |
| **隐私价值** | 句子库、历史与收藏均可完全本地保存；无需登录。                     |
| **审美价值** | 适配桌面壁纸、浅色/深色模式与系统 Widget 视觉语言。                |
| **长期价值** | 通过低摩擦重复接触，逐渐积累词组与表达，而不是追求短期课程完成率。 |

## 1.4 产品定位声明
> **我们做什么**  
> 提供“低负担、可偶遇、有温度”的英语输入；让用户在不进入学习状态时，也能与英语保持轻微连接。

> **我们不做什么**  
> 不做完整课程、不做口语评分、不做 AI 对话、不做社交排行榜、不做连续打卡惩罚、不读取用户文档或浏览内容。

## 1.5 成功指标
| **阶段**   | **指标**                         | **建议目标** |
|------------|----------------------------------|--------------|
| MVP 可用性 | 组件添加成功率                   | ≥ 95%        |
| MVP 稳定性 | 无崩溃会话占比                   | ≥ 99.5%      |
| 首周价值   | 安装后 7 日仍保留组件的用户占比  | ≥ 45%        |
| 内容价值   | 30 日内至少收藏 1 句的用户占比   | ≥ 25%        |
| 商业验证   | 免费到买断转化（若采用免费试用） | 3%–8%        |

# 2. 用户与使用场景
## 2.1 目标用户
| **用户类型**     | **需求**               | **痛点**               | **产品回应**         |
|------------------|------------------------|------------------------|----------------------|
| 轻学习者         | 保持英语接触           | 课程太重、打卡有压力   | 一天一句，无任务清单 |
| Mac 桌面美化用户 | 桌面有内容又不杂乱     | 普通 Widget 太工具化   | 排版、主题与壁纸适配 |
| 上班族/开发者    | 工作间隙偶尔看一眼     | 不愿再开一个学习 App   | 桌面常驻、零启动成本 |
| 英语表达收藏者   | 保存自然、有感觉的句子 | 素材散落在截图和备忘录 | 收藏、标签、导出卡片 |

## 2.2 典型场景
- 早上打开 Mac，桌面小组件已经换成当天句子；用户顺手读一遍。

- 工作卡顿时看见一句温和表达，点击主 App 听一次发音。

- 遇到喜欢的句子，直接在中号组件中点击收藏按钮。

- 周末打开主 App，浏览过去七天句子并导出一张极简卡片。

- 用户关闭中文，只保留英文，让 Widget 更像桌面装饰。

- 用户完全离线使用，句子仍每天正常变化。

## 2.3 核心用户故事
| **编号** | **用户故事**                                             | **优先级** |
|----------|----------------------------------------------------------|------------|
| US-01    | 作为用户，我希望每天自动看到一句新英语，不需要打开 App。 | P0         |
| US-02    | 作为用户，我希望句子能自然换行，而不是占满菜单栏。       | P0         |
| US-03    | 作为用户，我希望点击组件能进入完整解释页。               | P0         |
| US-04    | 作为用户，我希望收藏喜欢的句子，并在本地查看历史。       | P0         |
| US-05    | 作为用户，我希望听到系统英文发音。                       | P0         |
| US-06    | 作为用户，我希望选择纯英文、中英双语或学习模式。         | P1         |
| US-07    | 作为用户，我希望更换主题但不上传私人数据。               | P1         |
| US-08    | 作为用户，我希望下载新的人工编辑句子包。                 | P2         |

# 3. 产品原则与范围边界
## 3.1 设计原则
| **原则**                 | **解释**                                             |
|--------------------------|------------------------------------------------------|
| **Glanceable 一眼可读**  | 用户在 2–5 秒内看清英文核心，不依赖滚动。            |
| **Quiet 安静**           | 没有红点、连续打卡、倒计时、失败提示或过度动画。     |
| **Local-first 本地优先** | 核心功能断网可用；无账户也能获得完整基础体验。       |
| **Editorial 人工编辑**   | 句子由人工筛选和标注，避免质量不稳定与版权风险。     |
| **Native 原生**          | 尊重 macOS WidgetKit、系统字体、动态颜色与辅助功能。 |

## 3.2 MVP 范围
| **模块** | **MVP 包含**                                     | **MVP 不包含**               |
|----------|--------------------------------------------------|------------------------------|
| Widget   | 小/中/大三种尺寸；每日更新；点击打开；中号可收藏 | 复杂动画、滚动内容、游戏化   |
| 内容     | 500 条人工句子；翻译；短语；难度；分类           | 生成式内容、用户投稿审核系统 |
| 主 App   | 今日详情、历史、收藏、设置、发音                 | 账户、社区、课程、测验       |
| 数据     | 本地 JSON + App Group；收藏/偏好持久化           | 跨设备实时协作               |
| 联网     | 默认关闭；MVP 可不实现                           | 服务器强依赖、远程推送       |

## 3.3 版本优先级定义
P0：没有该能力便无法发布；P1：首个大版本内完成；P2：根据反馈决定；P3：长期探索。

# 4. 信息架构与核心流程
## 4.1 产品结构
```text
OneLine.app
├─ 桌面 Widget
│  ├─ Small：短句 / 纯英文优先
│  ├─ Medium：英文 + 中文 + 短语
│  └─ Large：完整学习信息
├─ 主 App
│  ├─ 今日
│  ├─ 历史
│  ├─ 收藏
│  └─ 设置
└─ 共享数据层（App Group）
   ├─ 内置句子库
   ├─ 用户偏好
   ├─ 收藏 ID
   └─ 今日 / 历史状态
```

## 4.2 首次使用流程
| **步骤** | **页面/动作**   | **说明**                                |
|----------|-----------------|-----------------------------------------|
| 1        | 首次启动主 App  | 展示 3 屏内的极简介绍，不强制注册。     |
| 2        | 选择显示偏好    | 中英双语 / 纯英文；主题；是否每日提醒。 |
| 3        | 引导添加 Widget | 提供系统操作说明与“打开小组件库”提示。  |
| 4        | 添加 Widget     | 用户在桌面编辑模式中选择 One Line。     |
| 5        | 首次价值呈现    | 立即显示当天句子，并可播放发音。        |

## 4.3 日常流程
系统在时间线中切换当天句子 → 用户偶然看到 → 可直接收藏或点击打开详情 → 主 App 中播放发音/查看解释 → 收藏与偏好写入共享容器 → 请求 WidgetKit 刷新。

## 4.4 异常流程
- 共享数据读取失败：Widget 使用打包内的兜底句子，不显示空白。

- 句子库损坏：回退到只读内置资源，并在主 App 设置页提供“修复内容库”。

- 当天时间线未按零点刷新：以 entry.date 计算当日句子，最迟下一次系统刷新时纠正。

- 用户更改时区：按本地日历重新计算日期键，并刷新所有 Widget。

- 用户卸载主 App：Widget 会随包含它的 App 一起移除，不保留孤立数据。

# 5. Widget 规格设计
## 5.1 Widget 家族
| **尺寸**         | **主要用途**    | **内容层级**                  | **MVP** |
|------------------|-----------------|-------------------------------|---------|
| systemSmall      | 桌面装饰、短句  | 英文主句 + 极短中文/日期      | 是      |
| systemMedium     | 默认推荐        | 英文 + 中文 + 短语 + 收藏     | 是      |
| systemLarge      | 学习详情        | 完整句子 + 翻译 + 短语 + 例句 | 是      |
| systemExtraLarge | 周回顾/多句展示 | 周视图、收藏墙                | P2      |

## 5.1.1 视觉方向 · Editorial（2026-07-21 冻结）

**定位：** 杂志摘句卡，不是工具面板。

| 原则 | 实现 |
|------|------|
| 主信息 | 英文 **serif**（`.title3` / `.title2` / `.title`），行距略松 |
| 次信息 | 中文为**脚注**（更小、`.secondary` 约 0.72 透明） |
| 三级 | 短语 / 例句为注释级（tertiary / quaternary），无色块底 |
| 装饰 | 巨型开引号水印；**无日期、无分类 chip、无左侧竖条** |
| 留白 | 主句上下大空白；宁少字不多框 |
| 操作 | 中/大：**仅收藏 + 复制**；小：整卡打开、无底栏 |
| 不做 | 四等权工具条、rounded 主句、系统 bordered 按钮 |

发音与完整详情：主 App（`SpeakTodayIntent` 仍可在大号后续加回，当前 Editorial 默认不露出）。

## 5.2 小号组件规格
| **项目**     | **规则**                                        |
|--------------|-------------------------------------------------|
| **内容**     | **不显示日期**；极淡分类 + 英文主角；双语时可选中文。 |
| **英文行数** | 最多 5 行；字号 `.title3` rounded medium。        |
| **适用长度** | 建议 ≤ 55 个英文字符；超过原则上不进入小号池。    |
| **字号**     | 分类 `SoftTag`；英文 `.title3`；中文 `.caption`。 |
| **交互**     | 整卡点开今日；无操作条。                        |
| **偏好**     | 纯英文隐藏中文；与设置 `languageMode` 同步。      |
| **兜底**     | 无合适短句时使用独立的小号句子池。              |

> **小号原则**  
> 宁可减少信息，也不要把长句压成很小的字。小号组件负责“偶遇”，不是完整学习。

## 5.3 中号组件规格
| **区域** | **内容**        | **行为**                      |
|----------|-----------------|-------------------------------|
| 左侧     | 引用细条        | 视觉「纸条」，**无日期**      |
| 顶标     | 极淡分类        | `SoftTag`，不抢英文           |
| 主体     | 英文 2–3 行     | `.title2` rounded；纯英文时可 3 行 |
| 次级     | 中文            | 仅 `languageMode == bilingual` |
| 短语     | 短语（+ 简义）  | `showPhrase`；纯英不显示中文释义 |
| 底部操作 | 收藏 / 发音 / **复制** / 打开 | 同款 `WidgetGlyphLabel`；复制不打开 App |

## 5.4 大号组件规格
大号组件用于“看懂一句”，而不是塞入整页课程。**不显示日期。** 最多一个短语、一个例句。若内容超长，优先藏例句再藏短语，始终保留英文（双语时保留中文）。

| **区域** | **字号 / 规则（当前实现）** |
|----------|----------------------|
| 分类·难度 | `SoftTag` 一行极淡文案 |
| 英文     | `.title` rounded medium |
| 中文     | `.title3`；纯英文模式隐藏 |
| 短语块   | 短语 semibold；释义仅双语 |
| 例句     | 英文 italic secondary；中文仅双语 |
| 操作     | 收藏 / 发音 / 复制 / 打开（可带短文案） |

## 5.5 内容适配算法
**示意代码：布局档位判断**

```swift
func layoutTier(for sentence: Sentence, family: WidgetFamily) -> LayoutTier {
    let score = sentence.english.count
        + sentence.chinese.count / 2
        + (sentence.phrase?.count ?? 0)

    switch family {
    case .systemSmall:
        return score <= 55 ? .comfortable : .compact
    case .systemMedium:
        return score <= 105 ? .comfortable : .compact
    default:
        return score <= 160 ? .comfortable : .compact
    }
}
```

## 5.6 Widget 配置项
| **配置项** | **选项**                         | **默认值** | **实现**               |
|------------|----------------------------------|------------|------------------------|
| 显示语言   | 中英双语 / 纯英文                | 中英双语   | AppIntentConfiguration |
| 内容气质   | 混合 / 温柔 / 日常 / 工作 / 幽默 | 混合       | App Enum               |
| 难度       | 混合 / A1-A2 / B1-B2 / C1+       | 混合       | App Enum               |
| 背景风格   | 系统 / 纸张 / 透明感             | 系统       | 配置参数或主题设置     |
| 强调元素   | 短语 / 日期 / 无                 | 短语       | App Enum               |

## 5.7 Widget 交互限制与决策
Widget 由系统按时间线渲染，不应依赖持续运行、即时动画或复杂状态绑定。收藏等轻量动作使用 App Intents；发音与完整详情通过深层链接打开主 App。这样可避免在扩展中承担音频会话和复杂生命周期。

### 5.7.1 macOS 交互按钮稳定性（已踩坑 · 2026-07-21）

**现象：**

1. 中号收藏位变成「一条空白浅色 pill」。  
2. **更精确：** 桌面空闲时常正常；**一打开其他窗口遮住桌面**后变白条。  
3. 同排的**发音 / 打开始终正常**。

**根因（叠加）：**

1. 带 `@Parameter` 的 `AppIntent` 在 macOS Widget 重解档时易丢自定义 label。  
2. 系统 `.bordered` / `.borderedProminent` 在桌面被遮挡后重绘不可靠。  
3. 收藏若用**单独 View / 粉色动态样式**，比旁侧静态 glyph 更易在遮挡重绘时失败。  
4. 双重 `reloadAllTimelines()` 会加重重绘。

**现行约定（实现以代码为准）：**

| 项 | 约定 |
|----|------|
| `ToggleFavoriteIntent` | **无参数**；读 `widget_displayed_sentence.json`，回退本地选句；`openAppWhenRun = false` |
| 按钮 UI | 收藏 / 发音 / **复制** / 打开 **全部**用同一 `WidgetGlyphLabel` + `.plain` |
| 收藏视觉 | `heart` / `heart.fill`，与旁侧同色 |
| 内容偏好 | `PreferenceSnapshot`：`englishOnly` 藏中文；`showPhrase` 控短语；**不展示日期** |
| 复制 | `CopyTodayIntent` 无参；双语英+中换行，纯英仅英文；写系统剪贴板 |
| Timeline | 14 天；`policy: .after(次日零点)` |
| Widget reload | 仅 `reloadTimelines(ofKind:)`；设置变更后必须 reload |
| Intent 编译位置 | `SharedIntents/` 编入 App + Widget，**不要**放进 SharedCore SPM |

# 6. 主 App 功能规格
## 6.1 今日页
| **组件** | **功能**                             | **P** |
|----------|--------------------------------------|-------|
| 英文句子 | 大字号展示；支持文本选择与复制       | P0    |
| 中文翻译 | 可隐藏；提供自然翻译而非逐字翻译     | P0    |
| 播放按钮 | 调用系统英文语音；支持语速与口音设置 | P0    |
| 短语说明 | 词组、释义、简短用法                 | P0    |
| 例句     | 仅 1 条；与今日句子同一语境          | P1    |
| 收藏     | 切换收藏状态并刷新 Widget            | P0    |
| 分享     | 导出句子卡片或系统分享文本           | P1    |

## 6.2 历史页
默认展示最近 30 天，按日期倒序。用户可以按分类、难度、是否收藏过滤。纯本地版不需要记录“用户是否看过”，只记录日期与当日句子映射，避免伪装成学习进度。

## 6.3 收藏页
- 支持搜索英文、中文和短语。

- 支持自定义轻量标签（例如“工作表达”“安慰我”）。

- 支持导出为 Markdown、纯文本或句子卡片。

- 删除收藏只移除收藏关系，不删除内置句子。

## 6.4 设置页
| **分组** | **设置项**                                     |
|----------|------------------------------------------------|
| **显示** | 默认中英模式、主题、字体大小偏好、是否显示短语 |
| **声音** | 口音、系统 voice、语速、自动播放（默认关闭）   |
| **内容** | 分类偏好、难度偏好、避免重复天数               |
| **提醒** | 本地通知开关、提醒时间；不作为必需权限         |
| **数据** | 导出、导入、重置、内容库修复                   |
| **隐私** | 明确说明本地数据范围与联网开关                 |

## 6.5 Onboarding
最多三屏：① 每天一句，不要求打卡；② 所有核心数据可只保存在本机；③ 如何添加桌面小组件。首次进入后直接显示今日句子，不要求先完成配置。

# 7. 句子内容系统
## 7.1 内容原则
- 自然：优先真实、现代、能在日常使用的英语。

- 短而完整：句子必须脱离上下文仍然成立。

- 温和但不悬浮：避免廉价鸡汤、过度承诺或心理诊断。

- 版权安全：优先原创或公版表达；影视/书籍引句需有明确授权。

- 可教学：至少包含一个可解释的词组、结构或语气点。

- 文化中性：避免歧视、攻击、敏感政治或不适合全年龄的内容。

## 7.2 内容分类
| **分类 ID** | **中文名** | **比例建议** | **示例气质**                            |
|-------------|------------|--------------|-----------------------------------------|
| comfort     | 温柔安慰   | 20%          | You can take your time.                 |
| daily       | 日常表达   | 25%          | I’ll figure it out.                     |
| work        | 工作场景   | 15%          | Let’s keep it simple.                   |
| humor       | 轻幽默     | 10%          | That sounded better in my head.         |
| action      | 行动鼓励   | 15%          | Start with the next small thing.        |
| night       | 深夜句子   | 10%          | Tomorrow can hold the rest.             |
| reflection  | 轻思考     | 5%           | Not every answer needs to be immediate. |

## 7.3 难度定义
难度用于内容筛选而非考试评价。建议采用 CEFR 粗粒度标签：A1–A2、B1–B2、C1+。对用户只显示“基础 / 日常 / 进阶”也可以降低学习压力。

## 7.4 数据结构
**Sentence JSON 示例**

```json
{
  "id": "comfort_0128",
  "english": "You don't have to figure everything out today.",
  "chinese": "你不必今天就把所有事情都想明白。",
  "category": "comfort",
  "difficulty": "A2",
  "phrase": "figure out",
  "phraseMeaning": "弄明白；解决",
  "example": "I'll figure it out tomorrow.",
  "exampleChinese": "我明天再想办法。",
  "smallEligible": false,
  "tags": ["gentle", "workday"],
  "sourceType": "original",
  "contentVersion": 1
}
```

## 7.5 内容生产流程
| **阶段** | **执行项**                        | **产出**     |
|----------|-----------------------------------|--------------|
| 选题     | 按分类与难度规划配额              | 内容清单     |
| 英语编辑 | 检查自然度、语法、语域            | 英文初稿     |
| 中文编辑 | 自然翻译；避免机械逐字            | 中英对照     |
| 教学标注 | 短语、难度、例句、小号适配        | 结构化 JSON  |
| 版权审查 | 确认原创、公版或已授权            | 来源字段     |
| 自动校验 | ID 唯一、长度、字段完整、重复检测 | 可发布内容包 |
| 抽样预览 | 在三种 Widget 尺寸中预览          | 视觉 QA 结果 |

## 7.6 内容校验规则
- 英文不能为空，建议 8–160 个字符。

- 中文不能为空，建议不超过 70 个汉字。

- smallEligible = true 时英文建议不超过 55 个字符。

- 短语必须真实出现在英文句子中，除非标记为 grammarNote。

- 同一英文标准化后不得重复。

- sourceType 只能为 original / publicDomain / licensed。

# 8. 每日选句与刷新机制
## 8.1 选句目标
同一用户在同一天的句子必须稳定；时区变化后应按用户本地日期重新计算；不同 Widget 配置可以选择不同内容池，但同一配置不应因刷新而随机跳句。

## 8.2 日期键
```swift
let dateKey = Calendar.current.dateComponents(
    [.year, .month, .day],
    from: now
)
let seed = stableHash(
    "\(year)-\(month)-\(day)-\(contentPackVersion)-\(configurationKey)"
)
let index = seed % eligibleSentenceCount
```

## 8.3 防重复策略
对默认池使用“日期哈希 + 洗牌周期”而不是简单取模。每个内容包生成固定伪随机排列，在一个周期内不重复；周期结束后更换盐值。用户改变分类时，为该配置生成独立序列。

## 8.4 Widget 时间线
TimelineProvider 一次生成未来 7–30 天的条目，每个条目的 date 设为当地下一天零点。刷新策略使用 .atEnd 或在内容包更新后调用 WidgetCenter 请求重新加载。系统拥有最终调度权，因此不能承诺精确到零点的即时变化。

**示意代码：14 天时间线**

```swift
func getTimeline(
    in context: Context,
    completion: @escaping (Timeline<Entry>) -> Void
) {
    let start = Calendar.current.startOfDay(for: Date())
    let entries = (0..<14).compactMap { offset -> SentenceEntry? in
        guard let date = Calendar.current.date(
            byAdding: .day,
            value: offset,
            to: start
        ) else {
            return nil
        }

        return SentenceEntry(
            date: date,
            sentence: selector.sentence(for: date)
        )
    }

    completion(Timeline(entries: entries, policy: .atEnd))
}
```

## 8.5 用户主动更换一句
MVP 默认不提供无限“换一句”，避免把产品变成刷卡片工具。可以提供“今天再看一句”作为 P1：每日最多 1–3 次，并记录本地 overrideSentenceID。次日自动清除。

# 9. 交互、视觉与情绪设计
## 9.1 视觉方向
采用“桌面纸条”而非“课程卡片”的风格。背景保持低对比、无复杂插画；英文是唯一视觉主角。颜色使用系统动态色，并为桌面浅色/深色、彩色与单色 Widget 外观做好适配。

## 9.2 排版规则
| **元素** | **建议**                                              |
|----------|-------------------------------------------------------|
| **英文** | 优先使用系统圆体或系统正文；字重 Medium；避免全大写。 |
| **中文** | 比英文小 25%–35%，颜色弱一级，但仍满足对比度。        |
| **短语** | 使用小型胶囊或一行脚注，不使用高饱和标签。            |
| **日期** | 仅用于时间感，不做醒目标题。                          |
| **图标** | 最多一个心形收藏图标；避免多个操作抢占句子空间。      |

## 9.3 情绪文案原则
- 不说“你今天还没有学习”。

- 不说“连续第 N 天”，除非用户主动开启并明确想要。

- 不使用“懒惰、落后、坚持失败”等评价。

- 通知文案是邀请，不是催促，例如“今天的句子已经在桌面上了”。

- 空状态不制造压力，例如“收藏会慢慢长出来，不急”。

## 9.4 动效
Widget 自身不依赖持续动画。主 App 在切换收藏、播放发音和导出成功时使用短、克制的系统动画；尊重“减少动态效果”设置。

## 9.5 句子卡片导出
使用 SwiftUI ImageRenderer 在主 App 中导出 1:1、4:5 与桌面横版三种比例。卡片只包含句子、翻译、日期与产品标记，不添加水印式强营销。

# 10. 技术架构
## 10.1 技术选型
| **领域** | **选型**                                          | **原因**                                    |
|----------|---------------------------------------------------|---------------------------------------------|
| 语言     | Swift                                             | macOS 原生、类型安全、与 WidgetKit 集成最佳 |
| UI       | SwiftUI                                           | 主 App 与 Widget 共享视图模型和设计 token   |
| Widget   | WidgetKit                                         | 系统桌面与通知中心小组件能力                |
| 交互     | App Intents                                       | 组件收藏、配置与深层动作                    |
| 持久化   | App Group + UserDefaults/JSON；主库可用 SwiftData | 扩展与主 App 共享，离线简单可靠             |
| 语音     | AVSpeechSynthesizer                               | 使用系统语音，无需音频服务器                |
| 通知     | UserNotifications                                 | 可选本地提醒，无需推送服务器                |
| 测试     | XCTest / Swift Testing + Snapshot 方案            | 覆盖选择算法、数据和 UI                     |

## 10.2 模块图
```mermaid
flowchart TB
    App[OneLine macOS App<br/>Today · History · Favorites · Settings<br/>Speech · Export]
    Widget[OneLine Widget Extension<br/>Timeline Provider<br/>Small · Medium · Large<br/>Favorite App Intent]
    Core[SharedCore Swift Package<br/>Models · Selector · Repository<br/>Theme · Deep Links]
    Group[App Group Container<br/>sentences.json<br/>preferences.json<br/>favorites.json<br/>history.json]

    App --> Core
    Widget --> Core
    Core --> Group
```

## 10.3 Target 结构
| **Target/Package**         | **职责**                                           |
|----------------------------|----------------------------------------------------|
| **OneLineApp**             | 主 App 生命周期、窗口、设置、历史、发音、导出。    |
| **OneLineWidgets**         | WidgetBundle、Provider、各尺寸视图、配置。         |
| **SharedCore**             | 数据模型、内容仓库、每日选择、日期工具、共享设置。 |
| **ContentValidationTests** | 句子 JSON 校验、重复检测、长度检查。               |
| **OneLineTests**           | 业务逻辑与持久化测试。                             |
| **OneLineUITests**         | 关键用户流程自动化。                               |

## 10.4 推荐目录
```text
OneLine/
├─ App/
│  ├─ OneLineApp.swift
│  ├─ Features/Today
│  ├─ Features/History
│  ├─ Features/Favorites
│  └─ Features/Settings
├─ Widgets/
│  ├─ OneLineWidgetBundle.swift
│  ├─ SentenceProvider.swift
│  ├─ Views/SmallWidgetView.swift
│  ├─ Views/MediumWidgetView.swift
│  └─ Intents/FavoriteSentenceIntent.swift
├─ SharedCore/
│  ├─ Models
│  ├─ Repositories
│  ├─ Selection
│  ├─ Persistence
│  └─ DesignSystem
├─ Resources/Sentences
└─ Tests
```

# 11. 数据模型与存储
## 11.1 核心模型
| **模型**        | **关键字段**                                        | **说明**     |
|-----------------|-----------------------------------------------------|--------------|
| Sentence        | id, english, chinese, category, difficulty, phrase… | 只读内容实体 |
| UserPreferences | languageMode, theme, categories, voiceID, rate      | 用户配置     |
| FavoriteRecord  | sentenceID, createdAt, tags                         | 收藏关系     |
| DailyRecord     | dateKey, sentenceID, overrideID                     | 历史映射     |
| ContentManifest | version, checksum, publishedAt, sentenceCount       | 内容包元数据 |

## 11.2 存储决策
MVP 建议避免让 Widget 直接访问复杂 SwiftData 容器。句子库使用只读 JSON；偏好与收藏使用 App Group 下的 UserDefaults 或原子写入 JSON。主 App 若使用 SwiftData 管理标签与大量历史，应另外生成一个轻量 WidgetSnapshot 写入共享容器供扩展读取。

> **关键原则**  
> Widget 读取路径必须快、只读优先、失败可回退。不要让组件渲染依赖数据库迁移、网络请求或长时间 I/O。

## 11.3 文件布局
```text
group.com.example.oneline/
├─ Library/Application Support/OneLine/
│  ├─ bundled_sentences.json
│  ├─ downloaded_pack.json      # 可选
│  ├─ content_manifest.json
│  ├─ user_preferences.json
│  ├─ favorites.json
│  ├─ daily_history.json
│  └─ widget_snapshot.json
└─ Library/Caches/OneLine/
   └─ exported_cards/
```

## 11.4 并发与原子性
- 所有共享写入通过 SharedStore actor 串行执行。

- JSON 写入采用临时文件 + replaceItem 原子替换。

- 扩展只读取已完成文件，不读取临时文件。

- 收藏 App Intent 写入后调用 WidgetCenter.reloadTimelines。

- 数据结构包含 schemaVersion，便于未来迁移。

## 11.5 数据迁移
每个用户数据文件包含 schemaVersion。升级时由主 App 执行迁移；Widget 遇到未知版本时只读取兼容字段或回退默认值，不负责迁移。

# 12. 可选联网架构
## 12.1 联网功能边界
联网不是核心依赖。即使服务器停机，内置句子、每日切换、收藏、历史和发音仍然可用。MVP 可以完全不实现网络层。

## 12.2 可选能力
| **能力**     | **价值**                       | **优先级**     |
|--------------|--------------------------------|----------------|
| 句子包更新   | 新增人工编辑内容，无需更新 App | P1             |
| 主题包下载   | 增加背景与排版风格             | P2             |
| iCloud 同步  | 多台 Mac 同步收藏与设置        | P2             |
| 匿名质量统计 | 了解组件尺寸与崩溃情况         | P2，需明确同意 |
| 远程推送     | 不建议；每日更新不需要 APNs    | P3/不做        |

## 12.3 内容更新协议
```http
GET /content/manifest.json

{
  "version": 3,
  "minimumAppVersion": "1.0.0",
  "url": "https://cdn.example.com/oneline/pack-v3.json",
  "sha256": "...",
  "signature": "..."
}
```

客户端先下载 manifest，再校验版本、SHA-256 与签名。下载到临时文件，通过校验后原子替换。任何失败均继续使用上一版本。

## 12.4 网络安全
- 只允许 HTTPS；使用系统 URLSession。

- 内容包签名防止 CDN 或中间链路被篡改。

- 不上传句子浏览历史和收藏，除非用户主动启用同步。

- 服务器不决定“今日句子”，只发布内容包；日选择仍在本地完成。

# 13. 权限、隐私与安全
## 13.1 权限矩阵
| **权限/能力** | **是否必需** | **用途**                    | **策略**           |
|---------------|--------------|-----------------------------|--------------------|
| App Sandbox   | 是（商店版） | 符合 Mac App Store 分发要求 | 启用               |
| App Groups    | 是           | 主 App 与 Widget 共享数据   | 仅本产品 Targets   |
| 网络客户端    | 否           | 下载内容包                  | 联网版才启用       |
| 通知          | 否           | 可选每日提醒                | 用户主动开启时请求 |
| 文件访问      | 否/有限      | 用户主动导出/导入           | 使用系统文件面板   |
| 麦克风        | 否           | 产品不录音                  | 不声明             |
| 辅助功能      | 否           | 不读取其他应用              | 不声明             |

## 13.2 隐私承诺
> **推荐公开文案**  
> One Line 不读取你的文档、浏览器、窗口标题或键盘输入。每日句子、收藏与历史默认只保存在你的 Mac 上。

## 13.3 App Store 隐私标签
若纯本地且无第三方分析、无账户、无网络上传，目标可为“不收集数据”。一旦加入崩溃分析、下载日志或同步，必须按实际数据类型重新填写 App Privacy，并在设置和隐私政策中说明。

## 13.4 内容与版权
禁止未经许可收录影视、歌曲、出版物中的受版权保护长句。引用型内容必须记录来源与授权状态。营销页面不得暗示与原作者或影视作品存在官方关系。

# 14. 无障碍与本地化
## 14.1 无障碍要求
- 支持 VoiceOver：英文、中文、短语和收藏状态具有清晰标签。

- 支持系统动态字体；Widget 在可读性和内容取舍之间优先可读性。

- 不只通过颜色表达收藏或难度。

- 尊重“减少动态效果”和“增强对比度”。

- 按钮点击区域满足系统推荐尺寸。

- 语音播放按钮提供播放/停止状态描述。

## 14.2 VoiceOver 顺序
Widget 朗读顺序：英文句子 → 中文翻译（若显示）→ 短语释义 → “已收藏/收藏这句话”按钮。日期与装饰标签应降低无障碍优先级或隐藏。

## 14.3 本地化策略
首发界面支持简体中文与英文。句子内容层可以独立支持繁体中文、日文解释等。界面字符串使用 String Catalog；句子 JSON 使用 translation map 或按语言拆分内容包。

# 15. 性能与可靠性
## 15.1 性能预算
| **指标**                | **目标**                                        |
|-------------------------|-------------------------------------------------|
| **Widget 快照数据读取** | \< 50 ms（本地热缓存条件）                      |
| **Widget 视图构建**     | 避免图片解码和网络；保持轻量                    |
| **主 App 冷启动**       | \< 1.5 s（常见设备）                            |
| **句子库加载**          | 500–5000 条 JSON 在后台解析并缓存索引           |
| **内存**                | Widget 扩展遵守系统内存约束；不持有全量复杂对象 |
| **导出卡片**            | 在主 App 异步生成，失败可重试                   |

## 15.2 可靠性策略
- 打包至少 30 条兜底句子，任何情况下不显示空白组件。

- 内容包采用 checksum 和 schemaVersion。

- 所有日期计算使用 Calendar.current 与 startOfDay，避免直接拼 UTC。

- 主 App 前台激活、偏好变化、内容更新后主动 reloadTimelines。

- 日志仅记录技术事件，不记录完整用户收藏文本。

## 15.3 错误状态文案
| **场景**     | **用户文案**                                       |
|--------------|----------------------------------------------------|
| 内容加载失败 | 今天的句子暂时迷路了，先留一句旧的在这里。         |
| 发音不可用   | 当前系统声音暂时无法播放，可以在设置里换一个声音。 |
| 导出失败     | 卡片没有保存成功，再试一次就好。                   |
| 内容更新失败 | 新句子包没有下载完成，现有内容仍可正常使用。       |

# 16. 测试方案
## 16.1 测试层级
| **层级** | **覆盖内容**                             | **工具**                  |
|----------|------------------------------------------|---------------------------|
| 单元测试 | 日期键、稳定哈希、去重、过滤、布局档位   | Swift Testing / XCTest    |
| 数据测试 | JSON schema、字段、版权来源、长度、重复  | XCTest + CI 脚本          |
| 集成测试 | App Group 读写、收藏 Intent、Widget 刷新 | XCTest / 手工             |
| UI 测试  | 首次启动、收藏、历史、设置、深层链接     | XCUITest                  |
| 视觉测试 | 三种 Widget 尺寸、主题、语言、长句       | Snapshot + 真机截图       |
| 发布测试 | 沙盒、签名、离线、升级迁移、App Store 包 | Archive/TestFlight 类流程 |

## 16.2 必测用例
| **编号** | **场景**              | **预期**                                 |
|----------|-----------------------|------------------------------------------|
| TC-01    | 同一天多次刷新        | 句子 ID 不变化                           |
| TC-02    | 跨零点                | 切换到次日句子                           |
| TC-03    | 更改时区              | 按本地日期重新计算                       |
| TC-04    | 小号遇到长句          | 使用适配池或隐藏次级内容，不截断核心英文 |
| TC-05    | Widget 收藏           | 收藏写入成功，图标更新，主 App 可见      |
| TC-06    | App Group 文件损坏    | 回退内置默认，组件不空白                 |
| TC-07    | 完全断网 30 天        | 每日切换、历史、收藏、发音均正常         |
| TC-08    | 浅色/深色/单色 Widget | 文字对比与层级清晰                       |
| TC-09    | VoiceOver             | 朗读顺序和按钮状态正确                   |
| TC-10    | 升级内容包            | 校验成功后替换，失败保留旧包             |

## 16.3 句子 QA 矩阵
每次发布内容包时，至少抽样覆盖：最短句、最长句、含撇号、含破折号、含数字、含专有名词、三种难度、每种分类，以及小/中/大 Widget 的最拥挤布局。

# 17. 里程碑与工作量
## 17.1 单人开发建议排期
| **阶段**          | **时间**          | **主要产出**                                          |
|-------------------|-------------------|-------------------------------------------------------|
| M0 方案与视觉样式 | 3–5 天            | 信息架构、三种 Widget 静态原型、数据 schema           |
| M1 技术骨架       | 4–6 天            | App/Widget Targets、App Group、SharedCore、基础时间线 |
| M2 MVP 功能       | 7–10 天           | 今日、历史、收藏、设置、发音、深层链接                |
| M3 内容与适配     | 5–8 天            | 500 条内容导入、校验工具、长句布局与主题              |
| M4 QA 与上架      | 5–8 天            | 测试、无障碍、隐私、截图、商店材料                    |
| 总计              | 约 24–37 个工作日 | 约 5–8 周，取决于内容编辑与视觉要求                   |

## 17.2 角色配置
| **角色**     | **最低配置**        | **工作**                       |
|--------------|---------------------|--------------------------------|
| macOS 开发   | 1 人                | SwiftUI、WidgetKit、存储、上架 |
| UI/视觉      | 0.2–0.5 人          | Widget 排版、主题、商店素材    |
| 英语内容编辑 | 0.5 人短期          | 句子、翻译、难度、版权         |
| 测试         | 开发者兼任或 0.2 人 | 设备、系统、内容与回归测试     |

## 17.3 成本敏感点
- 技术开发并非最大成本，500 条高质量人工内容的编辑与审校可能占较多时间。

- 若增加多语言翻译，内容成本近似按语言线性增长。

- 复杂主题插画会显著增加视觉制作与 Widget 适配成本。

- 联网与账户会引入服务器、隐私、支持与数据迁移成本，不建议首版加入。

# 18. 风险清单
| **风险**             | **概率** | **影响** | **缓解措施**                                      |
|----------------------|----------|----------|---------------------------------------------------|
| Widget 刷新不精确    | 中       | 中       | 预生成多日 timeline；文案不承诺精确零点           |
| 长句布局拥挤         | 高       | 中       | 尺寸适配池 + 内容降级顺序 + 视觉快照测试          |
| 用户觉得功能太少     | 中       | 中       | 以主题、历史、收藏与内容质量形成长期价值          |
| 内容像鸡汤或不自然   | 中       | 高       | 英语编辑规范、分类配额、用户屏蔽类别              |
| 版权问题             | 低–中    | 高       | 原创优先、来源字段、发布前审查                    |
| App Group 同步问题   | 中       | 高       | 轻量快照、原子写入、兜底句子                      |
| 商店审核认为价值不足 | 中       | 高       | 主 App 提供历史、收藏、发音、设置与导出等完整功能 |
| 可选联网引发隐私成本 | 中       | 中       | MVP 不联网；后续明确同意、最小数据                |

## 18.1 关键产品风险判断
> **最大风险不是技术，而是内容与留存**  
> Widget 技术可在较小范围内完成；真正决定产品是否被长期保留的是句子质量、桌面视觉适配和“每天看一眼仍不腻”的内容节奏。

# 19. 上架与运营
## 19.1 分发选择
| **方式**        | **优点**                   | **缺点**               | **建议**   |
|-----------------|----------------------------|------------------------|------------|
| Mac App Store   | 安装与更新简单、用户信任高 | 沙盒与审核要求；抽成   | 首选       |
| 官网签名 + 公证 | 商业模式自由、可快速更新   | 支付与更新系统自建     | 后续可选   |
| 双渠道          | 覆盖不同用户               | 许可证与版本维护更复杂 | 验证后再做 |

## 19.2 商店素材
- 首图：中号 Widget 放在真实 Mac 桌面上的效果。

- 第二图：小、中、大三个尺寸的内容层级。

- 第三图：收藏与历史，不止是一个 Widget。

- 第四图：纯本地、无需账户、无打卡压力。

- 预览视频：早晨桌面出现一句 → 点击听发音 → 收藏。

## 19.3 商业模式建议
推荐方案 A：一次性买断，包含全部基础句子和功能，后续主题/句子包可选购买。方案 B：免费提供 100 条句子与 7 天历史，买断解锁完整内容、无限历史与主题。避免仅为每日句子强制订阅。

## 19.4 客服与反馈
设置页提供“反馈一句内容”入口，允许用户选择问题类型：翻译不自然、英文不自然、排版拥挤、内容不喜欢、版权疑问。纯本地模式下，只有用户主动提交时才发送对应句子 ID 与反馈。

# 20. 验收标准与路线图
## 20.1 MVP 发布验收
- 用户可成功安装并添加小、中、大三种 Widget。

- 完全断网时，未来至少 30 天每天正常显示句子。

- 同一天刷新、重启和重新添加 Widget 时句子保持稳定。

- 中号 Widget 可收藏；主 App 收藏状态一致。

- 主 App 可查看今日、最近 30 天与收藏。

- 系统语音可播放英语，且声音/语速可配置。

- 三种尺寸对 500 条句子均不存在关键文字裁切。

- 支持浅色、深色、高对比度与 VoiceOver 基本流程。

- 不请求非必要权限；隐私说明与实际行为一致。

- 通过 Archive、签名、沙盒与商店审核前自检。

## 20.2 路线图
| **版本** | **主题**       | **功能**                                      |
|----------|----------------|-----------------------------------------------|
| 1.0      | 安静的每日一句 | 三尺寸 Widget、500 句、历史、收藏、发音、设置 |
| 1.1      | 更像自己的桌面 | 主题、字体偏好、内容屏蔽、卡片导出            |
| 1.2      | 内容持续生长   | 签名句子包更新、内容反馈                      |
| 1.5      | 多设备         | iCloud 同步、iPhone/iPad Widget（可选）       |
| 2.0      | 回顾而非打卡   | 周回顾、个人句子集、无压力复习                |

## 20.3 暂不建议的方向
- 引入大模型实时生成句子：会增加成本、质量与隐私不确定性。

- 加入社交排行榜：破坏安静的产品定位。

- 加入连续打卡与积分商城：容易把情绪价值变成绩效压力。

- 读取其他 App 内容自动推荐句子：权限、隐私与审核成本过高。

- 在 Widget 中塞入完整测验：不符合 glanceable 原则。

# 附录 A：接口与伪代码
## A.1 Repository 协议
```swift
protocol SentenceRepository: Sendable {
    func sentence(id: String) throws -> Sentence?
    func eligibleSentences(for filter: SentenceFilter) throws -> [Sentence]
    func contentVersion() throws -> Int
}

protocol PreferenceStore: Sendable {
    func load() async throws -> UserPreferences
    func save(_ preferences: UserPreferences) async throws
}

protocol FavoriteStore: Sendable {
    func isFavorite(_ sentenceID: String) async -> Bool
    func toggle(_ sentenceID: String) async throws -> Bool
}
```

## A.2 深层链接
| **URL**                    | **动作**             |
|----------------------------|----------------------|
| oneline://today            | 打开今日详情         |
| oneline://sentence/{id}    | 打开指定句子         |
| oneline://favorites        | 打开收藏             |
| oneline://settings/widgets | 打开 Widget 设置说明 |

## A.3 收藏 Intent（无参 · 避免 macOS 空白按钮）

```swift
// 故意无 @Parameter。带 sentenceID 参数的按钮在切后台后 label 会变空白。
struct ToggleFavoriteIntent: AppIntent {
    static var title: LocalizedStringResource = "收藏这句话"
    static var openAppWhenRun: Bool { false }
    static var isDiscoverable: Bool { false }

    func perform() async throws -> some IntentResult {
        let id = WidgetDisplayedSentence.currentID()
            ?? SentenceService.makeFallback().sentence().id
        _ = try FavoriteMutations.toggle(sentenceID: id)
        WidgetCenter.shared.reloadTimelines(ofKind: AppConstants.widgetKind)
        return .result()
    }
}
```

Timeline 生成今日中/大号 entry 时写入：

```swift
WidgetDisplayedSentence.setCurrent(sentenceID: sentence.id, date: date)
```

# 附录 B：上线检查清单
## 产品
- [ ] MVP 范围冻结

- [ ] 所有 P0 用户故事完成

- [ ] 空状态与错误文案已审核

## 内容
- [ ] 500 条句子通过自动校验

- [ ] 版权字段完整

- [ ] 三尺寸抽样视觉预览通过

## 技术
- [ ] App Group entitlement 一致

- [ ] Widget timeline 测试通过

- [ ] 迁移与兜底测试通过

## 隐私
- [ ] 无多余权限

- [ ] 隐私政策与 App Privacy 一致

- [ ] 联网默认策略明确

## 无障碍
- [ ] VoiceOver

- [ ] 高对比度

- [ ] 减少动态效果

- [ ] 键盘操作

## 商店
- [ ] 截图

- [ ] 描述

- [ ] 关键词

- [ ] 支持 URL

- [ ] 隐私 URL

- [ ] 签名与公证/审核包

# 附录 C：官方技术参考
以下资料用于验证本方案中的 Widget、时间线、交互、共享容器、语音、通知与商店要求。建议开发时以 Apple 最新文档为准。

- [Creating a widget extension](https://developer.apple.com/documentation/widgetkit/creating-a-widget-extension)

- [Developing a WidgetKit strategy](https://developer.apple.com/documentation/widgetkit/developing-a-widgetkit-strategy)

- [Keeping a widget up to date](https://developer.apple.com/documentation/widgetkit/keeping-a-widget-up-to-date)

- [Adding interactivity to widgets and Live Activities](https://developer.apple.com/documentation/widgetkit/adding-interactivity-to-widgets-and-live-activities)

- [Making a configurable widget](https://developer.apple.com/documentation/widgetkit/making-a-configurable-widget)

- [Widgets - Human Interface Guidelines](https://developer.apple.com/design/human-interface-guidelines/widgets)

- [Configuring app groups](https://developer.apple.com/documentation/xcode/configuring-app-groups)

- [Shared data](https://developer.apple.com/documentation/technologyoverviews/shared-data)

- [AVSpeechSynthesizer](https://developer.apple.com/documentation/avfaudio/avspeechsynthesizer)

- [Scheduling a notification locally from your app](https://developer.apple.com/documentation/usernotifications/scheduling-a-notification-locally-from-your-app)

- [Configuring the macOS App Sandbox](https://developer.apple.com/documentation/xcode/configuring-the-macos-app-sandbox)

- [App Review Guidelines](https://developer.apple.com/app-store/review/guidelines/)

> **最终建议**  
> 先用 30–50 条句子做一周原型，重点验证三种 Widget 的排版与“用户愿不愿意一直放在桌面”。验证成立后再扩充到 500 条并准备上架。
