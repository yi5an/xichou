import Foundation

struct WeddingBootstrapResponseDTO: Decodable {
    let planSummary: WeddingPlanSummaryDTO
    let stages: [PlanStageDTO]
    let budgetCategories: [BudgetCategoryDTO]
    let purchaseItems: [PurchaseItemDTO]
    let templatePreviews: [TemplatePreviewDTO]
    let communityPosts: [CommunityPostDTO]
    let almanacRecommendations: [AlmanacRecommendationDTO]

    func toDomain() -> WeddingBootstrapData {
        WeddingBootstrapData(
            planSummary: planSummary.toDomain(),
            stages: stages.map { $0.toDomain() },
            budgetCategories: budgetCategories.map { $0.toDomain() },
            purchaseItems: purchaseItems.map { $0.toDomain() },
            templatePreviews: templatePreviews.map { $0.toDomain() },
            communityPosts: communityPosts.map { $0.toDomain() },
            almanacRecommendations: almanacRecommendations.map { $0.toDomain() }
        )
    }
}

struct GeneratedPlanDraftDTO: Decodable {
    let stageCount: Int
    let taskCount: Int
    let budgetText: String
    let stages: [String]
    let risks: [String]

    func toDomain() -> GeneratedPlanDraft {
        GeneratedPlanDraft(
            stageCount: stageCount,
            taskCount: taskCount,
            budgetText: budgetText,
            stages: stages,
            risks: risks
        )
    }
}

struct WeddingPlanSummaryDTO: Decodable {
    let id: String?
    let title: String
    let weddingDate: String?
    let city: String
    let guestCount: Int
    let budgetTotal: Decimal
    let budgetSpent: Decimal
    let theme: String
    let coverImageName: String?
    let stageCount: Int
    let completedTaskCount: Int
    let totalTaskCount: Int

    func toDomain() -> WeddingPlanSummary {
        WeddingPlanSummary(
            id: UUID(uuidString: id ?? "") ?? UUID(),
            title: title,
            weddingDate: weddingDate?.apiDate,
            city: city,
            guestCount: guestCount,
            budgetTotal: budgetTotal,
            budgetSpent: budgetSpent,
            theme: theme,
            coverImageName: coverImageName,
            stageCount: stageCount,
            completedTaskCount: completedTaskCount,
            totalTaskCount: totalTaskCount
        )
    }
}

struct PlanStageDTO: Decodable {
    let id: String?
    let title: String
    let order: Int
    let status: String
    let startDate: String?
    let dueDate: String?
    let summary: String
    let tasks: [PlanTaskDTO]

    func toDomain() -> PlanStageModel {
        PlanStageModel(
            id: UUID(uuidString: id ?? "") ?? UUID(),
            title: title,
            order: order,
            status: PlanStageStatus(rawValue: status) ?? .notStarted,
            startDate: startDate?.apiDate,
            dueDate: dueDate?.apiDate,
            summary: summary,
            tasks: tasks.map { $0.toDomain() }
        )
    }
}

struct PlanTaskDTO: Decodable {
    let id: String?
    let title: String
    let detail: String
    let dueDate: String?
    let status: String
    let priority: String
    let assignee: String?
    let checklist: [String]
    let notes: String?
    let linkedPurchaseItemIDs: [String]

    func toDomain() -> PlanTaskModel {
        PlanTaskModel(
            id: UUID(uuidString: id ?? "") ?? UUID(),
            title: title,
            detail: detail,
            dueDate: dueDate?.apiDate,
            status: TaskStatus(rawValue: status) ?? .todo,
            priority: TaskPriority(rawValue: priority) ?? .normal,
            assignee: assignee,
            checklist: checklist,
            notes: notes,
            linkedPurchaseItemIDs: linkedPurchaseItemIDs.compactMap(UUID.init(uuidString:))
        )
    }
}

struct BudgetCategoryDTO: Decodable {
    let id: String?
    let name: String
    let plannedAmount: Decimal
    let spentAmount: Decimal
    let currencyCode: String
    let accentToken: String
    let notes: String?

    func toDomain() -> BudgetCategoryModel {
        BudgetCategoryModel(
            id: UUID(uuidString: id ?? "") ?? UUID(),
            name: name,
            plannedAmount: plannedAmount,
            spentAmount: spentAmount,
            currencyCode: currencyCode,
            accentToken: accentToken,
            notes: notes
        )
    }
}

struct PurchaseItemDTO: Decodable {
    let id: String?
    let title: String
    let categoryName: String
    let status: String
    let quantity: Int
    let unitPrice: Decimal
    let platformName: String
    let sourceURL: String?
    let notes: String?
    let linkedBudgetCategoryID: String?

    func toDomain() -> PurchaseItemModel {
        PurchaseItemModel(
            id: UUID(uuidString: id ?? "") ?? UUID(),
            title: title,
            categoryName: categoryName,
            status: PurchaseItemStatus(rawValue: status) ?? .notStarted,
            quantity: quantity,
            unitPrice: unitPrice,
            platformName: platformName,
            sourceURL: sourceURL.flatMap(URL.init(string:)),
            notes: notes,
            linkedBudgetCategoryID: linkedBudgetCategoryID.flatMap(UUID.init(uuidString:))
        )
    }
}

struct TemplatePreviewDTO: Decodable {
    let id: String?
    let title: String
    let subtitle: String
    let city: String
    let budgetRange: String
    let guestCountRange: String
    let styleTags: [String]
    let stageCount: Int
    let taskCount: Int
    let forkCount: Int
    let visibility: String
    let authorName: String
    let coverImageName: String?
    let updatedAt: String

    func toDomain() -> TemplatePreviewModel {
        TemplatePreviewModel(
            id: UUID(uuidString: id ?? "") ?? UUID(),
            title: title,
            subtitle: subtitle,
            city: city,
            budgetRange: budgetRange,
            guestCountRange: guestCountRange,
            styleTags: styleTags,
            stageCount: stageCount,
            taskCount: taskCount,
            forkCount: forkCount,
            visibility: TemplateVisibility(rawValue: visibility) ?? .publicTemplate,
            authorName: authorName,
            coverImageName: coverImageName,
            updatedAt: updatedAt.apiDate ?? .now
        )
    }
}

struct CommunityPostDTO: Decodable {
    let id: String?
    let title: String
    let excerpt: String
    let authorName: String
    let authorAvatarName: String?
    let type: String
    let createdAt: String
    let coverImageName: String?
    let likeCount: Int
    let commentCount: Int
    let saveCount: Int
    let tags: [String]
    let relatedTemplateID: String?
    let relatedPlanID: String?

    func toDomain() -> CommunityPostModel {
        CommunityPostModel(
            id: UUID(uuidString: id ?? "") ?? UUID(),
            title: title,
            excerpt: excerpt,
            authorName: authorName,
            authorAvatarName: authorAvatarName,
            type: CommunityPostType(rawValue: type) ?? .note,
            createdAt: createdAt.apiDate ?? .now,
            coverImageName: coverImageName,
            likeCount: likeCount,
            commentCount: commentCount,
            saveCount: saveCount,
            tags: tags,
            relatedTemplateID: relatedTemplateID.flatMap(UUID.init(uuidString:)),
            relatedPlanID: relatedPlanID.flatMap(UUID.init(uuidString:))
        )
    }
}

struct AlmanacRecommendationDTO: Decodable {
    let id: String?
    let weddingDate: String
    let weekdayText: String
    let lunarDateText: String
    let level: String
    let score: Int
    let traditionalReason: String
    let practicalReason: String
    let suitableFor: [String]
    let avoid: [String]

    func toDomain() -> AlmanacRecommendationModel {
        AlmanacRecommendationModel(
            id: UUID(uuidString: id ?? "") ?? UUID(),
            weddingDate: weddingDate.apiDate ?? .now,
            weekdayText: weekdayText,
            lunarDateText: lunarDateText,
            level: AlmanacRecommendationLevel(rawValue: level) ?? .good,
            score: score,
            traditionalReason: traditionalReason,
            practicalReason: practicalReason,
            suitableFor: suitableFor,
            avoid: avoid
        )
    }
}

struct TaskStatusUpdateRequestDTO: Encodable {
    let status: String

    init(status: TaskStatus) {
        self.status = status.rawValue
    }
}

struct GeneratedPlanRequestDTO: Encodable {
    let prompt: String
    let sourceLabel: String
}

struct PurchaseStatusUpdateRequestDTO: Encodable {
    let status: String

    init(status: PurchaseItemStatus) {
        self.status = status.rawValue
    }
}

struct WeddingDateUpdateRequestDTO: Encodable {
    let weddingDate: String

    init(weddingDate: Date) {
        self.weddingDate = weddingDate.apiRequestDate
    }
}

struct TemplateForkRequestDTO: Encodable {
    let keepPhases: Bool
    let keepTasks: Bool
    let keepBudgetCategories: Bool
    let keepShoppingList: Bool

    init(options: TemplateForkOptions) {
        keepPhases = options.keepPhases
        keepTasks = options.keepTasks
        keepBudgetCategories = options.keepBudgetCategories
        keepShoppingList = options.keepShoppingList
    }
}

private extension String {
    var apiDate: Date? {
        DateParsers.apiDateParsers.lazy.compactMap { $0.date(from: self) }.first
    }
}

extension Date {
    var apiRequestDate: String {
        DateParsers.requestDateFormatter.string(from: self)
    }
}

private enum DateParsers {
    static let apiDateParsers: [DateFormatter] = {
        let formats = [
            "yyyy-MM-dd'T'HH:mm:ssZ",
            "yyyy-MM-dd'T'HH:mm:ss.SSSZ",
            "yyyy-MM-dd",
            "yyyy/MM/dd"
        ]
        return formats.map { format in
            let formatter = DateFormatter()
            formatter.locale = Locale(identifier: "en_US_POSIX")
            formatter.timeZone = TimeZone(secondsFromGMT: 0)
            formatter.dateFormat = format
            return formatter
        }
    }()

    static let requestDateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = TimeZone(secondsFromGMT: 0)
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter
    }()
}
