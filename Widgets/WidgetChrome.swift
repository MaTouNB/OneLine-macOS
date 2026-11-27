import SwiftUI
import SharedCore

// MARK: - Editorial 设计系统
// 方向 A：杂志摘句 — serif 英文、大留白、中文脚注、操作极简。
// 禁止：日期、分类 chip、等权工具条、rounded 主句。

enum EditorialType {
    /// 主句：衬线，像印刷摘句
    static func english(_ style: EnglishStyle) -> Font {
        switch style {
        case .small:
            return .system(.title3, design: .serif, weight: .regular)
        case .medium:
            return .system(.title2, design: .serif, weight: .regular)
        case .large:
            return .system(.title, design: .serif, weight: .regular)
        }
    }

    /// 中文脚注：系统无衬线，更小更淡
    static func chineseFootnote(_ style: FootnoteStyle) -> Font {
        switch style {
        case .small: return .caption
        case .medium: return .subheadline
        case .large: return .body
        }
    }

    /// 短语 / 例句：编辑注释级
    static var annotation: Font { .caption }

    enum EnglishStyle { case small, medium, large }
    enum FootnoteStyle { case small, medium, large }
}

/// 巨型开引号水印（装饰，不抢主句）
struct EditorialQuoteMark: View {
    var body: some View {
        Text("\u{201C}")
            .font(.system(size: 72, weight: .ultraLight, design: .serif))
            .foregroundStyle(Color.primary.opacity(0.07))
            .offset(x: -4, y: -18)
            .accessibilityHidden(true)
    }
}

/// 短语脚注（无色块底，像杂志旁注）
struct EditorialPhrase: View {
    let phrase: String
    let meaning: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(phrase)
                .font(EditorialType.annotation.weight(.medium))
                .foregroundStyle(.tertiary)
                .lineLimit(2)
            if let meaning, !meaning.isEmpty {
                Text(meaning)
                    .font(EditorialType.annotation)
                    .foregroundStyle(.quaternary)
                    .lineLimit(2)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// 例句脚注
struct EditorialExample: View {
    let english: String
    let chinese: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(english)
                .font(.subheadline.italic())
                .foregroundStyle(.tertiary)
                .fixedSize(horizontal: false, vertical: true)
            if let chinese, !chinese.isEmpty {
                Text(chinese)
                    .font(.caption)
                    .foregroundStyle(.quaternary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

// MARK: - 极简操作（仅心形 + 复制）
// 与旁侧同构、无参 Intent；轻符号、无重胶囊，贴近摘句卡。

struct EditorialIconLabel: View {
    let systemName: String

    var body: some View {
        Image(systemName: systemName)
            .font(.system(size: 15, weight: .regular))
            .symbolRenderingMode(.monochrome)
            .foregroundStyle(Color.primary.opacity(0.55))
            .frame(width: 28, height: 28)
            .contentShape(Rectangle())
    }
}

/// 仅收藏 + 复制；右下角轻触区
struct EditorialActionBar: View {
    let isFavorite: Bool

    var body: some View {
        HStack(spacing: 6) {
            Spacer(minLength: 0)

            Button(intent: ToggleFavoriteIntent()) {
                EditorialIconLabel(
                    systemName: isFavorite ? "heart.fill" : "heart"
                )
            }
            .buttonStyle(.plain)
            .accessibilityLabel(isFavorite ? "已收藏，点击取消" : "收藏")

            Button(intent: CopyTodayIntent()) {
                EditorialIconLabel(systemName: "doc.on.doc")
            }
            .buttonStyle(.plain)
            .accessibilityLabel("复制")
        }
        .frame(minHeight: 28)
    }
}
