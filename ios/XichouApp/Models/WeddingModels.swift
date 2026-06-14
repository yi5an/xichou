import Foundation

enum PlanStageStatus: String, Codable, CaseIterable, Identifiable, Sendable {
    case notStarted
    case inProgress
    case blocked
    case completed

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .notStarted: return "未开始"
        case .inProgress: return "进行中"
        case .blocked: return "受阻"
        case .completed: return "已完成"
        }
    }
}

enum TaskStatus: String, Codable, CaseIterable, Identifiable, Sendable {
    case todo
    case doing
    case done
    case blocked

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .todo: return "待办"
        case .doing: return "进行中"
        case .done: return "已完成"
        case .blocked: return "阻塞"
        }
    }
}

enum TaskPriority: String, Codable, CaseIterable, Identifiable, Sendable {
    case low
    case normal
    case high
    case urgent

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .low: return "低"
        case .normal: return "中"
        case .high: return "高"
        case .urgent: return "紧急"
        }
    }
}

enum PurchaseItemStatus: String, Codable, CaseIterable, Identifiable, Sendable {
    case notStarted
    case researching
    case readyToBuy
    case purchased
    case delivered

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .notStarted: return "未开始"
        case .researching: return "调研中"
        case .readyToBuy: return "待购买"
        case .purchased: return "已购买"
        case .delivered: return "已收货"
        }
    }
}

enum TemplateVisibility: String, Codable, CaseIterable, Identifiable, Sendable {
    case privateTemplate
    case publicTemplate

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .privateTemplate: return "私密"
        case .publicTemplate: return "公开"
        }
    }
}

enum CommunityPostType: String, Codable, CaseIterable, Identifiable, Sendable {
    case note
    case planTemplate
    case review
    case checklist
    case question

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .note: return "笔记"
        case .planTemplate: return "计划模板"
        case .review: return "测评"
        case .checklist: return "清单"
        case .question: return "问答"
        }
    }
}

enum AlmanacRecommendationLevel: String, Codable, CaseIterable, Identifiable, Sendable {
    case excellent
    case good
    case fair

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .excellent: return "优选"
        case .good: return "可选"
        case .fair: return "备选"
        }
    }
}

struct WeddingPlanSummary: Identifiable, Codable, Hashable, Sendable {
    var id: UUID = UUID()
    var title: String
    var weddingDate: Date?
    var city: String
    var guestCount: Int
    var budgetTotal: Decimal
    var budgetSpent: Decimal
    var theme: String
    var coverImageName: String?
    var stageCount: Int
    var completedTaskCount: Int
    var totalTaskCount: Int

    var budgetRemaining: Decimal {
        max(budgetTotal - budgetSpent, 0)
    }

    var completionRate: Double {
        guard totalTaskCount > 0 else { return 0 }
        return Double(completedTaskCount) / Double(totalTaskCount)
    }

    static let placeholder = WeddingPlanSummary(
        title: "正在准备你的婚礼计划",
        weddingDate: nil,
        city: "待设置",
        guestCount: 0,
        budgetTotal: 0,
        budgetSpent: 0,
        theme: "婚礼风格待定",
        coverImageName: nil,
        stageCount: 0,
        completedTaskCount: 0,
        totalTaskCount: 0
    )
}

struct PlanTaskModel: Identifiable, Codable, Hashable, Sendable {
    var id: UUID = UUID()
    var title: String
    var detail: String
    var dueDate: Date?
    var status: TaskStatus
    var priority: TaskPriority
    var assignee: String?
    var checklist: [String]
    var notes: String?
    var linkedPurchaseItemIDs: [UUID]

    var isOverdue: Bool {
        guard let dueDate, status != .done else { return false }
        return dueDate < Date()
    }
}

struct PlanStageModel: Identifiable, Codable, Hashable, Sendable {
    var id: UUID = UUID()
    var title: String
    var order: Int
    var status: PlanStageStatus
    var startDate: Date?
    var dueDate: Date?
    var summary: String
    var tasks: [PlanTaskModel]

    var completedTaskCount: Int {
        tasks.filter { $0.status == .done }.count
    }

    var progress: Double {
        guard !tasks.isEmpty else { return 0 }
        return Double(completedTaskCount) / Double(tasks.count)
    }
}

struct BudgetCategoryModel: Identifiable, Codable, Hashable, Sendable {
    var id: UUID = UUID()
    var name: String
    var plannedAmount: Decimal
    var spentAmount: Decimal
    var currencyCode: String
    var accentToken: String
    var notes: String?

    var remainingAmount: Decimal {
        max(plannedAmount - spentAmount, 0)
    }

    var usageRate: Double {
        guard plannedAmount > 0 else { return 0 }
        return NSDecimalNumber(decimal: spentAmount).doubleValue / NSDecimalNumber(decimal: plannedAmount).doubleValue
    }
}

struct PurchaseItemModel: Identifiable, Codable, Hashable, Sendable {
    var id: UUID = UUID()
    var title: String
    var categoryName: String
    var status: PurchaseItemStatus
    var quantity: Int
    var unitPrice: Decimal
    var platformName: String
    var sourceURL: URL?
    var notes: String?
    var linkedBudgetCategoryID: UUID?

    var totalPrice: Decimal {
        unitPrice * Decimal(quantity)
    }
}

struct TemplatePreviewModel: Identifiable, Codable, Hashable, Sendable {
    var id: UUID = UUID()
    var title: String
    var subtitle: String
    var city: String
    var budgetRange: String
    var guestCountRange: String
    var styleTags: [String]
    var stageCount: Int
    var taskCount: Int
    var forkCount: Int
    var visibility: TemplateVisibility
    var authorName: String
    var coverImageName: String?
    var updatedAt: Date
}

struct TemplateForkOptions: Codable, Equatable, Sendable {
    var keepPhases: Bool = true
    var keepTasks: Bool = true
    var keepBudgetCategories: Bool = true
    var keepShoppingList: Bool = true

    static let `default` = TemplateForkOptions()
}

struct CommunityPostModel: Identifiable, Codable, Hashable, Sendable {
    var id: UUID = UUID()
    var title: String
    var excerpt: String
    var authorName: String
    var authorAvatarName: String?
    var type: CommunityPostType
    var createdAt: Date
    var coverImageName: String?
    var likeCount: Int
    var commentCount: Int
    var saveCount: Int
    var tags: [String]
    var relatedTemplateID: UUID?
    var relatedPlanID: UUID?
}

struct AlmanacRecommendationModel: Identifiable, Codable, Hashable, Sendable {
    var id: UUID = UUID()
    var weddingDate: Date
    var weekdayText: String
    var lunarDateText: String
    var level: AlmanacRecommendationLevel
    var score: Int
    var traditionalReason: String
    var practicalReason: String
    var suitableFor: [String]
    var avoid: [String]

    var displayTitle: String {
        "\(weekdayText) · \(level.displayName)"
    }
}
