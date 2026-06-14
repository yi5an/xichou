import SwiftUI

extension WeddingPlanSummary {
    var planName: String { title }

    var daysToWeddingText: String {
        guard let weddingDate else { return "待设置" }
        let days = Calendar.current.dateComponents([.day], from: Calendar.current.startOfDay(for: .now), to: Calendar.current.startOfDay(for: weddingDate)).day ?? 0
        return days >= 0 ? "\(days) 天" : "已完成"
    }

    var progressText: String {
        "\(Int(completionRate * 100))%"
    }

    var taskProgressNote: String {
        "\(completedTaskCount) / \(totalTaskCount) 任务已完成"
    }

    var budgetSpentText: String {
        budgetSpent.currencyDisplay
    }

    var budgetNote: String {
        "总预算 \(budgetTotal.currencyDisplay)"
    }

    var communityText: String {
        "\(stageCount) 阶段"
    }

    var stageName: String {
        if completionRate >= 0.8 { return "婚礼冲刺期" }
        if completionRate >= 0.45 { return "内容定型期" }
        return "筹备推进期"
    }

    var headerMeta: String {
        let dateText = weddingDate?.shortDateText ?? "待定婚期"
        return "\(dateText) | \(city) | \(guestCount) 人 | 预算 \(budgetTotal.currencyDisplay)"
    }

    var budgetBand: String {
        budgetTotal.currencyDisplay
    }

    var styleLabel: String {
        theme
    }

    var focusNotes: [String] {
        [
            "先完成当前阶段里最接近截止时间的事项，再处理灵感型内容。",
            "预算已经初步成型，采购最好直接挂到预算类目下跟踪。",
            "适合把确定下来的做法分享成模板，后续也方便套用复用。"
        ]
    }
}

extension PlanStageModel {
    var isCurrent: Bool {
        status == .inProgress
    }

    var windowLabel: String {
        if let startDate, let dueDate {
            return "\(startDate.shortDateText) - \(dueDate.shortDateText)"
        }
        return "待排期"
    }
}

extension PlanTaskModel {
    var stageTitle: String {
        assignee.map { "负责人：\($0)" } ?? "待分配"
    }

    var executionHint: String {
        detail
    }

    var statusDisplayName: String {
        status.displayName
    }

    var priorityDisplayName: String {
        "优先级 \(priority.displayName)"
    }

    var dueDateText: String {
        dueDate?.shortDateText ?? "待定时间"
    }

    var statusTint: Color {
        switch status {
        case .todo:
            return WeddingPalette.gold
        case .doing:
            return WeddingPalette.accent
        case .done:
            return WeddingPalette.success
        case .blocked:
            return WeddingPalette.warning
        }
    }

    var aiBreakdownSuggestions: [String] {
        let baseSuggestion = "补充判断标准、负责人和截止提醒，避免只写一句模糊待办。"

        if title.contains("酒店") || title.contains("场地") {
            return [
                "整理 3 家候选场地的档期、餐标、雨备和场地费。",
                "生成一张供应商问询表，方便统一对比。",
                baseSuggestion
            ]
        }

        if title.contains("摄影") || title.contains("婚纱照") {
            return [
                "收集 5 套真实客片，按纪实感、修图风格和交付周期打分。",
                "确认双机位、精修数量、加班费和原片交付规则。",
                baseSuggestion
            ]
        }

        if title.contains("宾客") || title.contains("请柬") {
            return [
                "把宾客名单拆成双方亲友、同事、异地宾客三组。",
                "确认电子请柬、纸质请柬和席位卡的统一视觉。",
                baseSuggestion
            ]
        }

        return [
            "拆出信息收集、方案对比、最终确认三个动作。",
            "如果涉及采购，同步加入预算中心追踪。",
            baseSuggestion
        ]
    }
}

extension BudgetCategoryModel {
    var usageText: String {
        "\(spentAmount.currencyDisplay) / \(plannedAmount.currencyDisplay)"
    }

    var progressValue: Double {
        min(max(usageRate, 0), 1)
    }

    var isOverBudget: Bool {
        spentAmount > plannedAmount
    }

    var note: String {
        notes ?? "建议把该类目下的采购集中管理。"
    }
}

extension PurchaseItemModel {
    var name: String { title }

    var platformHint: String {
        "\(platformName) · \(categoryName)"
    }

    var statusDisplayName: String {
        status.displayName
    }

    var statusTint: Color {
        switch status {
        case .notStarted:
            return WeddingPalette.gold
        case .researching:
            return WeddingPalette.sage
        case .readyToBuy:
            return WeddingPalette.accent
        case .purchased, .delivered:
            return WeddingPalette.success
        }
    }
}

extension TemplatePreviewModel {
    var summary: String { subtitle }
    var budgetBand: String { budgetRange }
    var styleLabel: String { styleTags.joined(separator: " / ") }
}

extension CommunityPostModel {
    var summary: String { excerpt }
    var favoriteCount: Int { saveCount }
    var postTypeDisplayName: String { type.displayName }
}

extension AlmanacRecommendationModel {
    var dateText: String {
        weddingDate.mediumDateText
    }

    var scoreSummary: String {
        "\(lunarDateText) · 综合评分 \(score)"
    }

    var rankLabel: String {
        level.displayName
    }

    var explanation: String {
        "\(traditionalReason) \(practicalReason)"
    }

    var tags: [String] {
        suitableFor.prefix(3).map { $0 }
    }
}

extension WeddingStore {
    var prioritizedTasks: [PlanTaskModel] { upcomingTasks }
    var featuredTemplates: [TemplatePreviewModel] { templatePreviews }
    var highlightPosts: [CommunityPostModel] { communityPosts }
    var purchaseHighlights: [PurchaseItemModel] { purchaseItems.prefix(4).map { $0 } }
    var recordHighlights: [String] {
        let defaultRecords = [
            "试纱决策记录：重点是行动感和草坪适配度",
            "酒店比价纪要：档期、草坪、雨备方案已完成首轮筛选",
            "摄影风格讨论：纪实感与氛围感要平衡"
        ]

        return Array(privateRecords.prefix(3)) + defaultRecords
    }
    var almanacNotes: [String] {
        [
            "生辰信息默认私密，不参与模板分享和套用。",
            "择日结果是建议清单，不替代家庭讨论与现实档期确认。",
            "推荐婚期可以直接应用到计划里，并自动重排阶段节点。"
        ]
    }
}

private extension Decimal {
    var currencyDisplay: String {
        let number = NSDecimalNumber(decimal: self)
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "CNY"
        formatter.maximumFractionDigits = 0
        return formatter.string(from: number) ?? "¥0"
    }
}

extension Date {
    var shortDateText: String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "zh_CN")
        formatter.dateFormat = "M月d日"
        return formatter.string(from: self)
    }

    var mediumDateText: String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "zh_CN")
        formatter.dateFormat = "yyyy年M月d日"
        return formatter.string(from: self)
    }

    var homeTimestampText: String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "zh_CN")
        formatter.dateFormat = "M月d日 HH:mm"
        return formatter.string(from: self)
    }
}
