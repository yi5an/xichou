import Foundation
import Combine

@MainActor
final class WeddingStore: ObservableObject {
    @Published var planSummary: WeddingPlanSummary
    @Published var stages: [PlanStageModel]
    @Published var budgetCategories: [BudgetCategoryModel]
    @Published var purchaseItems: [PurchaseItemModel]
    @Published var templatePreviews: [TemplatePreviewModel]
    @Published var communityPosts: [CommunityPostModel]
    @Published var almanacRecommendations: [AlmanacRecommendationModel]
    @Published var privateRecords: [String]

    static let empty = WeddingStore(
        planSummary: WeddingPlanSummary.placeholder,
        stages: [],
        budgetCategories: [],
        purchaseItems: [],
        templatePreviews: [],
        communityPosts: [],
        almanacRecommendations: [],
        privateRecords: []
    )

    init(
        planSummary: WeddingPlanSummary,
        stages: [PlanStageModel],
        budgetCategories: [BudgetCategoryModel],
        purchaseItems: [PurchaseItemModel],
        templatePreviews: [TemplatePreviewModel],
        communityPosts: [CommunityPostModel],
        almanacRecommendations: [AlmanacRecommendationModel],
        privateRecords: [String] = []
    ) {
        self.planSummary = planSummary
        self.stages = stages
        self.budgetCategories = budgetCategories
        self.purchaseItems = purchaseItems
        self.templatePreviews = templatePreviews
        self.communityPosts = communityPosts
        self.almanacRecommendations = almanacRecommendations
        self.privateRecords = privateRecords
        refreshSummary()
    }

    convenience init(bootstrapData: WeddingBootstrapData) {
        self.init(
            planSummary: bootstrapData.planSummary,
            stages: bootstrapData.stages,
            budgetCategories: bootstrapData.budgetCategories,
            purchaseItems: bootstrapData.purchaseItems,
            templatePreviews: bootstrapData.templatePreviews,
            communityPosts: bootstrapData.communityPosts,
            almanacRecommendations: bootstrapData.almanacRecommendations
        )
    }

    var progressRate: Double {
        guard !stages.isEmpty else { return 0 }
        return stages.reduce(0) { $0 + $1.progress } / Double(stages.count)
    }

    var upcomingTasks: [PlanTaskModel] {
        stages
            .flatMap(\.tasks)
            .filter { $0.status != .done }
            .sorted { (lhs: PlanTaskModel, rhs: PlanTaskModel) in
                switch (lhs.dueDate, rhs.dueDate) {
                case let (lhs?, rhs?):
                    return lhs < rhs
                case (_?, nil):
                    return true
                case (nil, _?):
                    return false
                case (nil, nil):
                    return lhs.priority.prioritySortKey > rhs.priority.prioritySortKey
                }
            }
    }

    var overdueTasks: [PlanTaskModel] {
        stages.flatMap(\.tasks).filter(\.isOverdue)
    }

    var totalPlannedBudget: Decimal {
        budgetCategories.reduce(0) { $0 + $1.plannedAmount }
    }

    var totalSpentBudget: Decimal {
        budgetCategories.reduce(0) { $0 + $1.spentAmount }
    }

    var totalPurchaseCount: Int {
        purchaseItems.count
    }

    var hasActivePlan: Bool {
        !stages.isEmpty || planSummary.title != WeddingPlanSummary.placeholder.title
    }

    func updateTaskStatus(taskID: UUID, status: TaskStatus) {
        for stageIndex in stages.indices {
            guard let taskIndex = stages[stageIndex].tasks.firstIndex(where: { $0.id == taskID }) else {
                continue
            }
            stages[stageIndex].tasks[taskIndex].status = status
            refreshSummary()
            return
        }
    }

    func updatePurchaseItemStatus(itemID: UUID, status: PurchaseItemStatus) {
        guard let itemIndex = purchaseItems.firstIndex(where: { $0.id == itemID }) else { return }
        purchaseItems[itemIndex].status = status
    }

    func addCommunityPost(_ post: CommunityPostModel) {
        communityPosts.insert(post, at: 0)
    }

    func addPrivateRecord(_ content: String) {
        privateRecords.insert(content, at: 0)
    }

    func applyCommunityPostReaction(postID: UUID, reaction: CommunityPostReaction) {
        guard let postIndex = communityPosts.firstIndex(where: { $0.id == postID }) else { return }

        switch reaction {
        case .like:
            communityPosts[postIndex].likeCount += 1
        case .comment:
            communityPosts[postIndex].commentCount += 1
        case .save:
            communityPosts[postIndex].saveCount += 1
        }
    }

    func taskStatus(for taskID: UUID) -> TaskStatus? {
        stages
            .flatMap(\.tasks)
            .first(where: { $0.id == taskID })?
            .status
    }

    func purchaseStatus(for itemID: UUID) -> PurchaseItemStatus? {
        purchaseItems
            .first(where: { $0.id == itemID })?
            .status
    }

    func applyWeddingDate(_ weddingDate: Date) {
        planSummary.weddingDate = weddingDate
    }

    func applyFork(template: TemplatePreviewModel, options: TemplateForkOptions) {
        let forkedStages = options.keepPhases ? Self.makeForkStages(for: template, includeTasks: options.keepTasks) : []
        let forkedBudgets = options.keepBudgetCategories ? Self.makeForkBudgetCategories(for: template) : []
        let forkedPurchases = options.keepShoppingList ? Self.makeForkPurchaseItems(for: template, budgetCategories: forkedBudgets) : []
        let derivedGuestCount = Self.parseUpperBound(from: template.guestCountRange) ?? planSummary.guestCount
        let derivedBudget = Self.parseBudgetAmount(from: template.budgetRange) ?? planSummary.budgetTotal
        let planTitle = template.title.hasPrefix("我的") ? template.title : "我的\(template.title)"

        planSummary = WeddingPlanSummary(
            id: UUID(),
            title: planTitle,
            weddingDate: planSummary.weddingDate,
            city: template.city,
            guestCount: derivedGuestCount,
            budgetTotal: derivedBudget,
            budgetSpent: 0,
            theme: template.styleTags.joined(separator: " / "),
            coverImageName: template.coverImageName,
            stageCount: forkedStages.count,
            completedTaskCount: 0,
            totalTaskCount: forkedStages.flatMap(\.tasks).count
        )
        stages = forkedStages
        budgetCategories = forkedBudgets
        purchaseItems = forkedPurchases
        refreshSummary()
    }

    func applyAIGeneratedPlan(prompt: String, sourceLabel: String) {
        let city = prompt.localizedCaseInsensitiveContains("上海") ? "上海" : planSummary.city
        let guestCount = prompt.contains("100") ? 100 : (prompt.contains("120") ? 120 : max(planSummary.guestCount, 80))
        let totalBudget: Decimal = prompt.contains("15") ? 150_000 : (prompt.contains("20") ? 200_000 : max(planSummary.budgetTotal, 160_000))
        let theme = prompt.contains("草坪") ? "草坪 / 电影感" : "生成风格"

        let budgetIDs = (
            venue: UUID(),
            photo: UUID(),
            dress: UUID(),
            decoration: UUID(),
            gift: UUID()
        )

        planSummary = WeddingPlanSummary(
            id: UUID(),
            title: "我的婚礼计划",
            weddingDate: planSummary.weddingDate,
            city: city,
            guestCount: guestCount,
            budgetTotal: totalBudget,
            budgetSpent: 0,
            theme: theme,
            coverImageName: nil,
            stageCount: 5,
            completedTaskCount: 0,
            totalTaskCount: 0
        )

        stages = Self.makeAIGeneratedStages(sourceLabel: sourceLabel)
        budgetCategories = [
            BudgetCategoryModel(id: budgetIDs.venue, name: "场地", plannedAmount: totalBudget * 0.42, spentAmount: 0, currencyCode: "CNY", accentToken: "sage", notes: "酒店、草坪、雨备空间和餐标。"),
            BudgetCategoryModel(id: budgetIDs.photo, name: "摄影摄像", plannedAmount: totalBudget * 0.14, spentAmount: 0, currencyCode: "CNY", accentToken: "amber", notes: "双机位、精修、快剪和交付周期。"),
            BudgetCategoryModel(id: budgetIDs.dress, name: "礼服", plannedAmount: totalBudget * 0.12, spentAmount: 0, currencyCode: "CNY", accentToken: "rose", notes: "主纱、敬酒服、婚鞋和配饰。"),
            BudgetCategoryModel(id: budgetIDs.decoration, name: "花艺布置", plannedAmount: totalBudget * 0.20, spentAmount: 0, currencyCode: "CNY", accentToken: "ivory", notes: "仪式区、迎宾区、桌花和灯光。"),
            BudgetCategoryModel(id: budgetIDs.gift, name: "伴手礼", plannedAmount: totalBudget * 0.12, spentAmount: 0, currencyCode: "CNY", accentToken: "gold", notes: "喜糖、纸品、伴手礼和应急物料。")
        ]
        purchaseItems = [
            PurchaseItemModel(title: "喜糖礼盒", categoryName: "伴手礼", status: .notStarted, quantity: guestCount, unitPrice: 18, platformName: "天猫", sourceURL: nil, notes: "先收藏 3 个候选款式再比价。", linkedBudgetCategoryID: budgetIDs.gift),
            PurchaseItemModel(title: "婚鞋", categoryName: "礼服", status: .researching, quantity: 1, unitPrice: 1_500, platformName: "小红书种草", sourceURL: nil, notes: "草坪婚礼优先舒适和稳定。", linkedBudgetCategoryID: budgetIDs.dress),
            PurchaseItemModel(title: "誓言卡", categoryName: "纸品", status: .notStarted, quantity: 2, unitPrice: 48, platformName: "淘宝", sourceURL: nil, notes: "和请柬视觉保持一致。", linkedBudgetCategoryID: budgetIDs.gift),
            PurchaseItemModel(title: "婚礼应急包", categoryName: "婚礼物资", status: .readyToBuy, quantity: 1, unitPrice: 320, platformName: "京东", sourceURL: nil, notes: "婚礼前一个月完成采购。", linkedBudgetCategoryID: budgetIDs.decoration)
        ]
        refreshSummary()
    }

    func refreshSummary() {
        let allTasks = stages.flatMap(\.tasks)
        let completedTaskCount = allTasks.filter { $0.status == .done }.count
        planSummary.stageCount = stages.count
        planSummary.completedTaskCount = completedTaskCount
        planSummary.totalTaskCount = allTasks.count
        planSummary.budgetTotal = totalPlannedBudget
        planSummary.budgetSpent = totalSpentBudget
    }

    func stage(for id: UUID) -> PlanStageModel? {
        stages.first { $0.id == id }
    }

    func purchaseItems(for budgetCategoryID: UUID) -> [PurchaseItemModel] {
        purchaseItems.filter { $0.linkedBudgetCategoryID == budgetCategoryID }
    }

    func apply(_ bootstrapData: WeddingBootstrapData) {
        planSummary = bootstrapData.planSummary
        stages = bootstrapData.stages
        budgetCategories = bootstrapData.budgetCategories
        purchaseItems = bootstrapData.purchaseItems
        templatePreviews = bootstrapData.templatePreviews
        communityPosts = bootstrapData.communityPosts
        almanacRecommendations = bootstrapData.almanacRecommendations
        privateRecords = []
        refreshSummary()
    }

    func apply(_ snapshot: WeddingStoreSnapshot) {
        planSummary = snapshot.planSummary
        stages = snapshot.stages
        budgetCategories = snapshot.budgetCategories
        purchaseItems = snapshot.purchaseItems
        templatePreviews = snapshot.templatePreviews
        communityPosts = snapshot.communityPosts
        almanacRecommendations = snapshot.almanacRecommendations
        privateRecords = snapshot.privateRecords
        refreshSummary()
    }

    func makeSnapshot() -> WeddingStoreSnapshot {
        WeddingStoreSnapshot(
            planSummary: planSummary,
            stages: stages,
            budgetCategories: budgetCategories,
            purchaseItems: purchaseItems,
            templatePreviews: templatePreviews,
            communityPosts: communityPosts,
            almanacRecommendations: almanacRecommendations,
            privateRecords: privateRecords,
            savedAt: .now
        )
    }
}

private extension TaskPriority {
    var prioritySortKey: Int {
        switch self {
        case .urgent: return 4
        case .high: return 3
        case .normal: return 2
        case .low: return 1
        }
    }
}

private extension WeddingStore {
    static func makeForkStages(for template: TemplatePreviewModel, includeTasks: Bool) -> [PlanStageModel] {
        let titles = [
            "择日定档",
            "场地与团队",
            "礼服与影像",
            "宾客与纸品",
            "婚礼冲刺",
            "婚后复盘"
        ]

        let stageCount = max(1, min(template.stageCount, titles.count))
        let taskTotal = includeTasks ? max(stageCount, min(template.taskCount, stageCount * 3)) : 0
        let baseTaskCount = stageCount > 0 ? taskTotal / stageCount : 0
        let extraTaskCount = stageCount > 0 ? taskTotal % stageCount : 0

        return Array(titles.prefix(stageCount)).enumerated().map { index, title in
            let taskCount = includeTasks ? baseTaskCount + (index < extraTaskCount ? 1 : 0) : 0
            return PlanStageModel(
                title: title,
                order: index + 1,
                status: index == 0 ? .inProgress : .notStarted,
                startDate: nil,
                dueDate: nil,
                summary: stageSummary(for: title, styleTags: template.styleTags),
                tasks: makeForkTasks(for: title, count: taskCount)
            )
        }
    }

    static func stageSummary(for title: String, styleTags: [String]) -> String {
        let styleLabel = styleTags.isEmpty ? "婚礼风格" : styleTags.joined(separator: " / ")

        switch title {
        case "择日定档":
            return "先锁定婚期与核心约束，再倒排整个筹备路径。"
        case "场地与团队":
            return "围绕\(styleLabel)风格筛选场地、策划与影像团队。"
        case "礼服与影像":
            return "试纱、妆造与婚礼影像同步推进，尽量减少返工。"
        case "宾客与纸品":
            return "把邀请、视觉物料和宾客体验集中收口。"
        case "婚礼冲刺":
            return "婚礼前一周完成彩排、确认单和当天执行流。"
        case "婚后复盘":
            return "整理账单、相册与可分享的备婚经验资产。"
        default:
            return "围绕婚礼节点推进这一阶段的执行事项。"
        }
    }

    static func makeForkTasks(for stageTitle: String, count: Int) -> [PlanTaskModel] {
        let seeds = taskSeedMap[stageTitle] ?? ["补充阶段任务", "完善执行清单", "确认决策项"]
        return Array(seeds.prefix(count)).enumerated().map { index, title in
            PlanTaskModel(
                title: title,
                detail: "套用模板后生成的推荐任务，可以按自己的城市、预算和婚期继续改。",
                dueDate: nil,
                status: index == 0 ? .doing : .todo,
                priority: index == 0 ? .high : .normal,
                assignee: nil,
                checklist: ["补充本地约束", "确认执行负责人"],
                notes: nil,
                linkedPurchaseItemIDs: []
            )
        }
    }

    static func makeAIGeneratedStages(sourceLabel: String) -> [PlanStageModel] {
        let stageSeeds: [(String, String, [String])] = [
            ("择日定档", "先用黄历、八字、家庭意见和场地档期筛出候选婚期。", ["补充双方生辰信息", "生成候选婚期", "和双方家人确认最终日期"]),
            ("场地与团队", "优先锁定场地，再确认摄影、主持、化妆和策划团队。", ["筛选 3 家场地", "确认摄影摄像风格", "联系婚礼策划"]),
            ("礼服与影像", "试纱、妆造、婚纱照和婚礼影像同步推进。", ["安排试纱", "确认婚纱照档期", "整理妆造需求"]),
            ("宾客与纸品", "邀请名单、请柬、席位卡和异地宾客接待集中处理。", ["确认宾客名单", "设计请柬与席位卡", "安排异地宾客接待"]),
            ("婚礼冲刺", "最后两周完成彩排、付款、物料和当天流程确认。", ["输出婚礼当天流程单", "完成婚礼彩排", "确认供应商到场时间"])
        ]

        return stageSeeds.enumerated().map { index, seed in
            PlanStageModel(
                title: seed.0,
                order: index + 1,
                status: index == 0 ? .inProgress : .notStarted,
                startDate: nil,
                dueDate: nil,
                summary: "\(seed.1) 来源：\(sourceLabel)。",
                tasks: seed.2.enumerated().map { taskIndex, title in
                    PlanTaskModel(
                        title: title,
                        detail: "推荐任务，可继续深拆、改负责人或关联预算采购。",
                        dueDate: nil,
                        status: index == 0 && taskIndex == 0 ? .doing : .todo,
                        priority: taskIndex == 0 ? .high : .normal,
                        assignee: taskIndex == 0 ? "双方" : nil,
                        checklist: ["确认约束", "补充负责人", "设置截止时间"],
                        notes: nil,
                        linkedPurchaseItemIDs: []
                    )
                }
            )
        }
    }

    static func makeForkBudgetCategories(for template: TemplatePreviewModel) -> [BudgetCategoryModel] {
        let totalBudget = parseBudgetAmount(from: template.budgetRange) ?? 0
        let ratios: [(String, Decimal, String)] = [
            ("场地", 0.42, "sage"),
            ("摄影摄像", 0.14, "amber"),
            ("礼服", 0.12, "rose"),
            ("花艺布置", 0.20, "ivory"),
            ("伴手礼", 0.12, "gold")
        ]

        return ratios.map { name, ratio, accent in
            BudgetCategoryModel(
                name: name,
                plannedAmount: totalBudget * ratio,
                spentAmount: 0,
                currencyCode: "CNY",
                accentToken: accent,
                notes: "根据模板预算比例生成，可按实际情况继续调整。"
            )
        }
    }

    static func makeForkPurchaseItems(for template: TemplatePreviewModel, budgetCategories: [BudgetCategoryModel]) -> [PurchaseItemModel] {
        let budgetLookup = Dictionary(uniqueKeysWithValues: budgetCategories.map { ($0.name, $0.id) })
        let baseItems: [(String, String, String)] = [
            ("喜糖礼盒", "伴手礼", "天猫"),
            ("婚鞋", "礼服", "小红书种草"),
            ("誓言卡", "伴手礼", "淘宝"),
            ("应急包", "花艺布置", "京东")
        ]

        return baseItems.map { title, category, platform in
            PurchaseItemModel(
                title: title,
                categoryName: category,
                status: .notStarted,
                quantity: category == "伴手礼" ? max(parseUpperBound(from: template.guestCountRange) ?? 0, 1) : 1,
                unitPrice: 0,
                platformName: platform,
                sourceURL: nil,
                notes: "来自 \(template.title) 的模板建议采购项。",
                linkedBudgetCategoryID: budgetLookup[category]
            )
        }
    }

    static func parseBudgetAmount(from rawValue: String) -> Decimal? {
        let values = numericTokens(in: rawValue).map { NSDecimalNumber(value: $0).decimalValue }
        guard let maxValue = values.max() else { return nil }
        return maxValue * 10_000
    }

    static func parseUpperBound(from rawValue: String) -> Int? {
        numericTokens(in: rawValue).map(Int.init).max()
    }

    static func numericTokens(in rawValue: String) -> [Double] {
        rawValue
            .split(whereSeparator: { !"0123456789.".contains($0) })
            .compactMap { Double($0) }
    }

    static let taskSeedMap: [String: [String]] = [
        "择日定档": ["确认婚期范围", "生成候选婚期", "和家人确认最终日期"],
        "场地与团队": ["筛选 3 家场地", "确认摄影摄像风格", "联系婚礼策划"],
        "礼服与影像": ["安排试纱", "确认婚纱照档期", "整理妆造需求"],
        "宾客与纸品": ["确认宾客名单", "设计请柬与席位卡", "安排异地宾客接待"],
        "婚礼冲刺": ["输出婚礼当天流程单", "完成婚礼彩排", "确认供应商到场时间"],
        "婚后复盘": ["整理账单与发票", "归档照片视频", "发布备婚复盘"]
    ]
}
