import Foundation

public extension SentenceCategory {
    /// 小组件 / 主 App 展示用中文名
    var displayNameChinese: String {
        switch self {
        case .comfort: return "温柔"
        case .daily: return "日常"
        case .work: return "工作"
        case .humor: return "幽默"
        case .action: return "行动"
        case .night: return "深夜"
        case .reflection: return "思考"
        }
    }

    var systemImage: String {
        switch self {
        case .comfort: return "heart.text.square"
        case .daily: return "sun.max"
        case .work: return "briefcase"
        case .humor: return "face.smiling"
        case .action: return "figure.walk"
        case .night: return "moon.stars"
        case .reflection: return "leaf"
        }
    }
}

public extension SentenceDifficulty {
    /// 对用户更温和的难度文案
    var displayNameChinese: String {
        switch self {
        case .a1a2: return "基础"
        case .b1b2: return "日常"
        case .c1plus: return "进阶"
        }
    }
}

public extension Sentence {
    var categoryLabel: String { category.displayNameChinese }
    var difficultyLabel: String { difficulty.displayNameChinese }
}
