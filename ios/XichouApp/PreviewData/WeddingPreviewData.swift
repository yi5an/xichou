import Foundation

enum WeddingPreviewData {
    static var bootstrapData: WeddingBootstrapData {
        WeddingBootstrapData(
            planSummary: planSummary,
            stages: stages,
            budgetCategories: budgetCategories,
            purchaseItems: purchaseItems,
            templatePreviews: templatePreviews,
            communityPosts: communityPosts,
            almanacRecommendations: almanacRecommendations
        )
    }

    static var emptyUserBootstrapData: WeddingBootstrapData {
        WeddingBootstrapData(
            planSummary: .placeholder,
            stages: [],
            budgetCategories: [],
            purchaseItems: [],
            templatePreviews: templatePreviews,
            communityPosts: communityPosts,
            almanacRecommendations: almanacRecommendations
        )
    }

    static var planSummary: WeddingPlanSummary {
        let allTasks = stages.flatMap(\.tasks)
        return WeddingPlanSummary(
            title: "林初 & 周叙的婚礼计划",
            weddingDate: makeDate(year: 2026, month: 10, day: 18),
            city: "上海",
            guestCount: 120,
            budgetTotal: budgetCategories.reduce(0) { $0 + $1.plannedAmount },
            budgetSpent: budgetCategories.reduce(0) { $0 + $1.spentAmount },
            theme: "草坪 / 电影感",
            coverImageName: "wedding-preview-cover",
            stageCount: stages.count,
            completedTaskCount: allTasks.filter { $0.status == .done }.count,
            totalTaskCount: allTasks.count
        )
    }

    static let budgetCategoryVenueID = UUID()
    static let budgetCategoryPhotographyID = UUID()
    static let budgetCategoryDressID = UUID()
    static let budgetCategoryDecorationID = UUID()
    static let budgetCategoryPurchaseID = UUID()

    static let stages: [PlanStageModel] = [
        PlanStageModel(
            id: UUID(),
            title: "择日定档",
            order: 1,
            status: .completed,
            startDate: makeDate(year: 2025, month: 12, day: 1),
            dueDate: makeDate(year: 2026, month: 2, day: 15),
            summary: "先锁定婚期，再倒排全部筹备节点。",
            tasks: [
                PlanTaskModel(
                    title: "输入双方生辰信息",
                    detail: "用于生成候选婚期和黄历说明。",
                    dueDate: makeDate(year: 2026, month: 1, day: 8),
                    status: .done,
                    priority: .high,
                    assignee: "双方",
                    checklist: ["确认公历/农历", "确认时辰"],
                    notes: "信息已私密保存。",
                    linkedPurchaseItemIDs: []
                ),
                PlanTaskModel(
                    title: "生成候选婚期",
                    detail: "结合黄历、八字和场地档期筛出 3 个备选日期。",
                    dueDate: makeDate(year: 2026, month: 1, day: 12),
                    status: .done,
                    priority: .high,
                    assignee: "系统",
                    checklist: ["出候选日期", "做现实约束筛选"],
                    notes: nil,
                    linkedPurchaseItemIDs: []
                )
            ]
        ),
        PlanStageModel(
            id: UUID(),
            title: "场地与团队",
            order: 2,
            status: .inProgress,
            startDate: makeDate(year: 2026, month: 2, day: 16),
            dueDate: makeDate(year: 2026, month: 5, day: 30),
            summary: "锁定酒店、摄影、主持和化妆团队。",
            tasks: [
                PlanTaskModel(
                    title: "筛选 3 家酒店",
                    detail: "对比档期、餐标、草坪位置和雨天方案。",
                    dueDate: makeDate(year: 2026, month: 4, day: 24),
                    status: .done,
                    priority: .urgent,
                    assignee: "新娘",
                    checklist: ["问档期", "问餐标", "问场地费"],
                    notes: "已锁定备选 2 家。",
                    linkedPurchaseItemIDs: []
                ),
                PlanTaskModel(
                    title: "确认摄影摄像套餐",
                    detail: "确定双机位、精修张数和出片周期。",
                    dueDate: makeDate(year: 2026, month: 4, day: 28),
                    status: .doing,
                    priority: .high,
                    assignee: "双方",
                    checklist: ["看案例", "确认风格", "确认排班"],
                    notes: nil,
                    linkedPurchaseItemIDs: []
                ),
                PlanTaskModel(
                    title: "联系婚礼策划",
                    detail: "确认执行团队、流程和现场统筹。",
                    dueDate: makeDate(year: 2026, month: 5, day: 8),
                    status: .todo,
                    priority: .high,
                    assignee: "新郎",
                    checklist: ["问档期", "看案例", "对流程"],
                    notes: nil,
                    linkedPurchaseItemIDs: []
                )
            ]
        ),
        PlanStageModel(
            id: UUID(),
            title: "礼服与影像",
            order: 3,
            status: .inProgress,
            startDate: makeDate(year: 2026, month: 5, day: 1),
            dueDate: makeDate(year: 2026, month: 8, day: 31),
            summary: "试纱、定妆、婚纱照和婚礼影像同步推进。",
            tasks: [
                PlanTaskModel(
                    title: "完成试纱并确定主纱",
                    detail: "以草坪婚礼动线和天气适配度为判断标准。",
                    dueDate: makeDate(year: 2026, month: 6, day: 12),
                    status: .todo,
                    priority: .high,
                    assignee: "新娘",
                    checklist: ["试 3 套主纱", "拍照比对", "确认修改周期"],
                    notes: nil,
                    linkedPurchaseItemIDs: []
                ),
                PlanTaskModel(
                    title: "婚纱照拍摄",
                    detail: "完成外景和室内双场景拍摄。",
                    dueDate: makeDate(year: 2026, month: 7, day: 3),
                    status: .todo,
                    priority: .normal,
                    assignee: "双方",
                    checklist: ["确认风格", "定妆造", "拍摄排期"],
                    notes: nil,
                    linkedPurchaseItemIDs: []
                )
            ]
        ),
        PlanStageModel(
            id: UUID(),
            title: "宾客与纸品",
            order: 4,
            status: .notStarted,
            startDate: makeDate(year: 2026, month: 7, day: 1),
            dueDate: makeDate(year: 2026, month: 9, day: 20),
            summary: "邀请名单、请柬和座位安排。",
            tasks: [
                PlanTaskModel(
                    title: "确认宾客名单",
                    detail: "区分核心宾客、同事和远亲。",
                    dueDate: makeDate(year: 2026, month: 8, day: 10),
                    status: .todo,
                    priority: .normal,
                    assignee: "双方",
                    checklist: ["初稿", "双方确认", "家长确认"],
                    notes: nil,
                    linkedPurchaseItemIDs: []
                ),
                PlanTaskModel(
                    title: "设计请柬与席位卡",
                    detail: "统一婚礼主题视觉。",
                    dueDate: makeDate(year: 2026, month: 8, day: 25),
                    status: .todo,
                    priority: .normal,
                    assignee: "新娘",
                    checklist: ["文案", "版式", "打样"],
                    notes: nil,
                    linkedPurchaseItemIDs: []
                )
            ]
        ),
        PlanStageModel(
            id: UUID(),
            title: "婚礼冲刺",
            order: 5,
            status: .notStarted,
            startDate: makeDate(year: 2026, month: 10, day: 1),
            dueDate: makeDate(year: 2026, month: 10, day: 17),
            summary: "最后一周确认所有执行细节。",
            tasks: [
                PlanTaskModel(
                    title: "婚礼彩排",
                    detail: "对流程、站位、音乐和致辞进行最后确认。",
                    dueDate: makeDate(year: 2026, month: 10, day: 16),
                    status: .todo,
                    priority: .urgent,
                    assignee: "双方",
                    checklist: ["站位", "音乐", "流程卡"],
                    notes: nil,
                    linkedPurchaseItemIDs: []
                )
            ]
        )
    ]

    static let budgetCategories: [BudgetCategoryModel] = [
        BudgetCategoryModel(
            id: budgetCategoryVenueID,
            name: "场地",
            plannedAmount: 80_000,
            spentAmount: 32_000,
            currencyCode: "CNY",
            accentToken: "sage",
            notes: "酒店与场地布置费用。"
        ),
        BudgetCategoryModel(
            id: budgetCategoryPhotographyID,
            name: "摄影摄像",
            plannedAmount: 18_000,
            spentAmount: 12_000,
            currencyCode: "CNY",
            accentToken: "amber",
            notes: "含双机位和精修。"
        ),
        BudgetCategoryModel(
            id: budgetCategoryDressID,
            name: "礼服",
            plannedAmount: 20_000,
            spentAmount: 9_800,
            currencyCode: "CNY",
            accentToken: "rose",
            notes: "主纱、敬酒服和婚鞋。"
        ),
        BudgetCategoryModel(
            id: budgetCategoryDecorationID,
            name: "花艺布置",
            plannedAmount: 50_000,
            spentAmount: 4_600,
            currencyCode: "CNY",
            accentToken: "ivory",
            notes: "舞台、迎宾区和桌花。"
        ),
        BudgetCategoryModel(
            id: budgetCategoryPurchaseID,
            name: "伴手礼",
            plannedAmount: 12_000,
            spentAmount: 0,
            currencyCode: "CNY",
            accentToken: "gold",
            notes: "喜糖、伴手礼和纸品。"
        )
    ]

    static let purchaseItems: [PurchaseItemModel] = [
        PurchaseItemModel(
            title: "喜糖礼盒",
            categoryName: "伴手礼",
            status: .readyToBuy,
            quantity: 120,
            unitPrice: 18,
            platformName: "天猫",
            sourceURL: URL(string: "https://example.com/happy-candy"),
            notes: "和请柬统一视觉。",
            linkedBudgetCategoryID: budgetCategoryPurchaseID
        ),
        PurchaseItemModel(
            title: "婚鞋",
            categoryName: "礼服",
            status: .researching,
            quantity: 1,
            unitPrice: 1_680,
            platformName: "小红书种草",
            sourceURL: nil,
            notes: "考虑舒适度和草坪婚礼适配。",
            linkedBudgetCategoryID: budgetCategoryDressID
        ),
        PurchaseItemModel(
            title: "誓言卡",
            categoryName: "纸品",
            status: .notStarted,
            quantity: 2,
            unitPrice: 48,
            platformName: "淘宝",
            sourceURL: nil,
            notes: "婚礼当天使用。",
            linkedBudgetCategoryID: budgetCategoryPurchaseID
        ),
        PurchaseItemModel(
            title: "应急包",
            categoryName: "婚礼物资",
            status: .purchased,
            quantity: 1,
            unitPrice: 320,
            platformName: "京东",
            sourceURL: nil,
            notes: "已购买备用。",
            linkedBudgetCategoryID: budgetCategoryDecorationID
        )
    ]

    static let templatePreviews: [TemplatePreviewModel] = [
        TemplatePreviewModel(
            id: UUID(),
            title: "15 万上海草坪婚礼计划",
            subtitle: "适合 100-140 人的轻松自然风格婚礼模板。",
            city: "上海",
            budgetRange: "12-18 万",
            guestCountRange: "100-140 人",
            styleTags: ["草坪", "电影感", "自然光"],
            stageCount: 6,
            taskCount: 42,
            forkCount: 1248,
            visibility: .publicTemplate,
            authorName: "木木备婚",
            coverImageName: "template-lawn-wedding",
            updatedAt: makeDate(year: 2026, month: 4, day: 14)
        ),
        TemplatePreviewModel(
            id: UUID(),
            title: "极简酒店婚礼模板",
            subtitle: "适合预算中等、执行效率优先的城市婚礼。",
            city: "杭州",
            budgetRange: "10-15 万",
            guestCountRange: "80-120 人",
            styleTags: ["极简", "酒店", "高效"],
            stageCount: 5,
            taskCount: 31,
            forkCount: 866,
            visibility: .publicTemplate,
            authorName: "June",
            coverImageName: "template-hotel-wedding",
            updatedAt: makeDate(year: 2026, month: 4, day: 10)
        )
    ]

    static let communityPosts: [CommunityPostModel] = [
        CommunityPostModel(
            title: "我们把草坪婚礼预算压到 15 万的办法",
            excerpt: "分享酒店对比、花艺压缩和摄影套餐的真实决策过程。",
            authorName: "木木备婚",
            authorAvatarName: "avatar-mumu",
            type: .planTemplate,
            createdAt: makeDate(year: 2026, month: 4, day: 8),
            coverImageName: "post-budget-cover",
            likeCount: 3521,
            commentCount: 186,
            saveCount: 1248,
            tags: ["预算", "草坪婚礼", "避坑"],
            relatedTemplateID: templatePreviews[0].id,
            relatedPlanID: nil
        ),
        CommunityPostModel(
            title: "试纱记录：如何选到一条真正适合草坪婚礼的主纱",
            excerpt: "三家店、九套纱、最后留下来的判断标准。",
            authorName: "棠棠",
            authorAvatarName: "avatar-tangtang",
            type: .note,
            createdAt: makeDate(year: 2026, month: 4, day: 11),
            coverImageName: "post-dress-cover",
            likeCount: 1834,
            commentCount: 91,
            saveCount: 622,
            tags: ["试纱", "礼服", "记录"],
            relatedTemplateID: nil,
            relatedPlanID: nil
        ),
        CommunityPostModel(
            title: "上海婚礼黄历择日实录",
            excerpt: "结合黄历、八字和酒店档期给出的三个候选日期，最后怎么定。",
            authorName: "周叙",
            authorAvatarName: "avatar-zhouxu",
            type: .review,
            createdAt: makeDate(year: 2026, month: 4, day: 13),
            coverImageName: "post-almanac-cover",
            likeCount: 902,
            commentCount: 54,
            saveCount: 210,
            tags: ["择日", "八字", "黄历"],
            relatedTemplateID: nil,
            relatedPlanID: nil
        )
    ]

    static let almanacRecommendations: [AlmanacRecommendationModel] = [
        AlmanacRecommendationModel(
            weddingDate: makeDate(year: 2026, month: 10, day: 18),
            weekdayText: "周日",
            lunarDateText: "农历八月廿八",
            level: .excellent,
            score: 94,
            traditionalReason: "宜嫁娶，五行协调度高。",
            practicalReason: "周末档期友好，亲友到场便利。",
            suitableFor: ["户外仪式", "草坪婚礼", "家庭聚会"],
            avoid: ["需要超早开场的流程"]
        ),
        AlmanacRecommendationModel(
            weddingDate: makeDate(year: 2026, month: 10, day: 25),
            weekdayText: "周日",
            lunarDateText: "农历九月初五",
            level: .good,
            score: 88,
            traditionalReason: "宜订盟、纳采，适合做婚礼仪式。",
            practicalReason: "预算和档期平衡较好。",
            suitableFor: ["酒店婚礼", "中预算婚礼"],
            avoid: ["极端天气敏感型户外布置"]
        ),
        AlmanacRecommendationModel(
            weddingDate: makeDate(year: 2026, month: 11, day: 8),
            weekdayText: "周日",
            lunarDateText: "农历九月十九",
            level: .fair,
            score: 79,
            traditionalReason: "可作为备选良日。",
            practicalReason: "长辈接受度高，行程安排宽松。",
            suitableFor: ["家庭型婚礼", "冬季前婚礼"],
            avoid: ["草坪落叶季的布置复杂度"]
        )
    ]

    @MainActor
    static var store: WeddingStore {
        WeddingStore(bootstrapData: bootstrapData)
    }

    private static func makeDate(year: Int, month: Int, day: Int) -> Date {
        let components = DateComponents(calendar: Calendar(identifier: .gregorian), year: year, month: month, day: day)
        return components.date ?? Date()
    }
}
