import Foundation

struct WeddingBootstrapData: Sendable {
    let planSummary: WeddingPlanSummary
    let stages: [PlanStageModel]
    let budgetCategories: [BudgetCategoryModel]
    let purchaseItems: [PurchaseItemModel]
    let templatePreviews: [TemplatePreviewModel]
    let communityPosts: [CommunityPostModel]
    let almanacRecommendations: [AlmanacRecommendationModel]
}

struct GeneratedPlanDraft: Identifiable, Sendable {
    let id = UUID()
    let stageCount: Int
    let taskCount: Int
    let budgetText: String
    let stages: [String]
    let risks: [String]
}

@MainActor
protocol WeddingRepository {
    func fetchBootstrapData() async throws -> WeddingBootstrapData
    func generatePlanDraft(prompt: String, sourceLabel: String) async throws -> GeneratedPlanDraft
    func createGeneratedPlan(prompt: String, sourceLabel: String) async throws -> WeddingBootstrapData
    func updateTaskStatus(planID: UUID, taskID: UUID, status: TaskStatus) async throws
    func updatePurchaseItemStatus(planID: UUID, itemID: UUID, status: PurchaseItemStatus) async throws
    func updateWeddingDate(planID: UUID, weddingDate: Date) async throws
    func forkTemplate(templateID: UUID, options: TemplateForkOptions) async throws
}

struct MockWeddingRepository: WeddingRepository {
    func fetchBootstrapData() async throws -> WeddingBootstrapData {
        WeddingPreviewData.bootstrapData
    }

    func generatePlanDraft(prompt: String, sourceLabel: String) async throws -> GeneratedPlanDraft {
        GeneratedPlanDraft.sample(modeTitle: sourceLabel, prompt: prompt)
    }

    func createGeneratedPlan(prompt: String, sourceLabel: String) async throws -> WeddingBootstrapData {
        WeddingPreviewData.bootstrapData
    }

    func updateTaskStatus(planID: UUID, taskID: UUID, status: TaskStatus) async throws {}

    func updatePurchaseItemStatus(planID: UUID, itemID: UUID, status: PurchaseItemStatus) async throws {}

    func updateWeddingDate(planID: UUID, weddingDate: Date) async throws {}

    func forkTemplate(templateID: UUID, options: TemplateForkOptions) async throws {}
}

struct LiveWeddingRepository: WeddingRepository {
    let client: APIClient

    func fetchBootstrapData() async throws -> WeddingBootstrapData {
        let response: WeddingBootstrapResponseDTO = try await client.send(.bootstrap)
        return response.toDomain()
    }

    func generatePlanDraft(prompt: String, sourceLabel: String) async throws -> GeneratedPlanDraft {
        let body = try client.jsonBody(GeneratedPlanRequestDTO(prompt: prompt, sourceLabel: sourceLabel))
        let response: GeneratedPlanDraftDTO = try await client.send(.previewGeneratedPlan(body: body))
        return response.toDomain()
    }

    func createGeneratedPlan(prompt: String, sourceLabel: String) async throws -> WeddingBootstrapData {
        let body = try client.jsonBody(GeneratedPlanRequestDTO(prompt: prompt, sourceLabel: sourceLabel))
        let response: WeddingBootstrapResponseDTO = try await client.send(.createGeneratedPlan(body: body))
        return response.toDomain()
    }

    func updateTaskStatus(planID: UUID, taskID: UUID, status: TaskStatus) async throws {
        let body = try client.jsonBody(TaskStatusUpdateRequestDTO(status: status))
        try await client.send(.updateTaskStatus(planID: planID, taskID: taskID, body: body))
    }

    func updatePurchaseItemStatus(planID: UUID, itemID: UUID, status: PurchaseItemStatus) async throws {
        let body = try client.jsonBody(PurchaseStatusUpdateRequestDTO(status: status))
        try await client.send(.updatePurchaseStatus(planID: planID, itemID: itemID, body: body))
    }

    func updateWeddingDate(planID: UUID, weddingDate: Date) async throws {
        let body = try client.jsonBody(WeddingDateUpdateRequestDTO(weddingDate: weddingDate))
        try await client.send(.updateWeddingDate(planID: planID, body: body))
    }

    func forkTemplate(templateID: UUID, options: TemplateForkOptions) async throws {
        let body = try client.jsonBody(TemplateForkRequestDTO(options: options))
        try await client.send(.forkTemplate(templateID: templateID, body: body))
    }
}

enum AppDataSourceMode: String {
    case mock
    case live
}

struct AppConfiguration {
    let dataSourceMode: AppDataSourceMode
    let apiBaseURL: URL?
    let shouldUseEmptyPlanDemo: Bool

    static func current() -> AppConfiguration {
        let environment = ProcessInfo.processInfo.environment
        if environment["XICHOU_USE_MOCK_DATA"] == "1" {
            return AppConfiguration(
                dataSourceMode: .mock,
                apiBaseURL: nil,
                shouldUseEmptyPlanDemo: environment["XICHOU_EMPTY_PLAN_DEMO"] == "1"
            )
        }

        let rawURL = environment["XICHOU_API_BASE_URL"] ?? "http://127.0.0.1:3002"
        if let url = URL(string: rawURL) {
            return AppConfiguration(
                dataSourceMode: .live,
                apiBaseURL: url,
                shouldUseEmptyPlanDemo: environment["XICHOU_EMPTY_PLAN_DEMO"] == "1"
            )
        }

        return AppConfiguration(
            dataSourceMode: .live,
            apiBaseURL: nil,
            shouldUseEmptyPlanDemo: environment["XICHOU_EMPTY_PLAN_DEMO"] == "1"
        )
    }
}
