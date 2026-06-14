import Foundation

struct WeddingStoreSnapshot: Codable, Sendable {
    var planSummary: WeddingPlanSummary
    var stages: [PlanStageModel]
    var budgetCategories: [BudgetCategoryModel]
    var purchaseItems: [PurchaseItemModel]
    var templatePreviews: [TemplatePreviewModel]
    var communityPosts: [CommunityPostModel]
    var almanacRecommendations: [AlmanacRecommendationModel]
    var privateRecords: [String]
    var savedAt: Date

    init(
        planSummary: WeddingPlanSummary,
        stages: [PlanStageModel],
        budgetCategories: [BudgetCategoryModel],
        purchaseItems: [PurchaseItemModel],
        templatePreviews: [TemplatePreviewModel],
        communityPosts: [CommunityPostModel],
        almanacRecommendations: [AlmanacRecommendationModel],
        privateRecords: [String] = [],
        savedAt: Date
    ) {
        self.planSummary = planSummary
        self.stages = stages
        self.budgetCategories = budgetCategories
        self.purchaseItems = purchaseItems
        self.templatePreviews = templatePreviews
        self.communityPosts = communityPosts
        self.almanacRecommendations = almanacRecommendations
        self.privateRecords = privateRecords
        self.savedAt = savedAt
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        planSummary = try container.decode(WeddingPlanSummary.self, forKey: .planSummary)
        stages = try container.decode([PlanStageModel].self, forKey: .stages)
        budgetCategories = try container.decode([BudgetCategoryModel].self, forKey: .budgetCategories)
        purchaseItems = try container.decode([PurchaseItemModel].self, forKey: .purchaseItems)
        templatePreviews = try container.decode([TemplatePreviewModel].self, forKey: .templatePreviews)
        communityPosts = try container.decode([CommunityPostModel].self, forKey: .communityPosts)
        almanacRecommendations = try container.decode([AlmanacRecommendationModel].self, forKey: .almanacRecommendations)
        privateRecords = try container.decodeIfPresent([String].self, forKey: .privateRecords) ?? []
        savedAt = try container.decode(Date.self, forKey: .savedAt)
    }
}

struct LocalWeddingPersistence {
    private let fileManager: FileManager
    private let encoder: JSONEncoder
    private let decoder: JSONDecoder

    init(fileManager: FileManager = .default) {
        self.fileManager = fileManager

        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        self.encoder = encoder

        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        self.decoder = decoder
    }

    func loadSnapshot() throws -> WeddingStoreSnapshot? {
        let url = try snapshotURL()
        guard fileManager.fileExists(atPath: url.path) else { return nil }
        let data = try Data(contentsOf: url)
        return try decoder.decode(WeddingStoreSnapshot.self, from: data)
    }

    func saveSnapshot(_ snapshot: WeddingStoreSnapshot) throws {
        let url = try snapshotURL()
        try fileManager.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
        let data = try encoder.encode(snapshot)
        try data.write(to: url, options: [.atomic])
    }

    func clearSnapshot() throws {
        let url = try snapshotURL()
        guard fileManager.fileExists(atPath: url.path) else { return }
        try fileManager.removeItem(at: url)
    }

    private func snapshotURL() throws -> URL {
        let baseURL = try fileManager.url(
            for: .applicationSupportDirectory,
            in: .userDomainMask,
            appropriateFor: nil,
            create: true
        )

        return baseURL
            .appendingPathComponent("XichouApp", isDirectory: true)
            .appendingPathComponent("wedding-store-snapshot.json")
    }
}
