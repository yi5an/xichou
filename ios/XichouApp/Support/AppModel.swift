import Foundation
import SwiftUI

enum AppTab: Hashable {
    case home
    case plan
    case budget
    case community
    case profile
}

enum CommunityPostReaction {
    case like
    case comment
    case save
}

@MainActor
final class AppModel: ObservableObject {
    enum LoadState: Equatable {
        case idle
        case loading
        case loaded
        case failed(String)
    }

    @Published var loadState: LoadState = .idle
    @Published var statusBanner: String?
    @Published var statusTint: Color = WeddingPalette.sage
    @Published var selectedTab: AppTab = .home
    @Published var activeDataSourceMode: AppDataSourceMode = .live
    @Published var lastLoadedAt: Date?
    @Published private(set) var mutatingTaskIDs: Set<UUID> = []
    @Published private(set) var mutatingPurchaseIDs: Set<UUID> = []
    @Published private(set) var mutatingTemplateIDs: Set<UUID> = []
    @Published private(set) var isUpdatingWeddingDate = false

    let configuration: AppConfiguration
    let store: WeddingStore

    private let liveRepository: WeddingRepository?
    private let mockRepository: WeddingRepository
    private let localPersistence: LocalWeddingPersistence
    private var hasBootstrapped = false

    init(
        configuration: AppConfiguration = .current(),
        store: WeddingStore? = nil,
        mockRepository: WeddingRepository? = nil,
        liveRepository: WeddingRepository? = nil,
        localPersistence: LocalWeddingPersistence = LocalWeddingPersistence()
    ) {
        self.configuration = configuration
        self.store = store ?? .empty
        self.mockRepository = mockRepository ?? MockWeddingRepository()
        self.localPersistence = localPersistence

        if let liveRepository {
            self.liveRepository = liveRepository
        } else if let baseURL = configuration.apiBaseURL {
            self.liveRepository = LiveWeddingRepository(client: APIClient(baseURL: baseURL))
        } else {
            self.liveRepository = nil
        }
    }

    func bootstrapIfNeeded() async {
        guard !hasBootstrapped else { return }
        hasBootstrapped = true
        await bootstrap()
    }

    func refresh() async {
        await bootstrap()
    }

    private var activeRepository: WeddingRepository {
        switch configuration.dataSourceMode {
        case .mock:
            return mockRepository
        case .live:
            return liveRepository ?? mockRepository
        }
    }

    func bootstrap() async {
        loadState = .loading

        switch configuration.dataSourceMode {
        case .mock:
            await loadFromMock()
        case .live:
            if let liveRepository {
                let repository = liveRepository
                do {
                    let bootstrapData = try await repository.fetchBootstrapData()
                    store.apply(bootstrapData)
                    loadState = .loaded
                    activeDataSourceMode = .live
                    lastLoadedAt = .now
                    statusBanner = "已连接实时接口"
                    statusTint = WeddingPalette.success
                } catch {
                    loadState = .failed(error.localizedDescription)
                    activeDataSourceMode = .live
                    statusBanner = "实时接口暂不可用"
                    statusTint = WeddingPalette.warning
                }
            } else {
                loadState = .failed("未配置可用的接口地址")
                activeDataSourceMode = .live
                statusBanner = "未配置接口地址"
                statusTint = WeddingPalette.warning
            }
        }
    }

    private func loadFromMock() async {
        let repository = mockRepository
        do {
            let bootstrapData = configuration.shouldUseEmptyPlanDemo
                ? WeddingPreviewData.emptyUserBootstrapData
                : try await repository.fetchBootstrapData()

            if !configuration.shouldUseEmptyPlanDemo, let snapshot = try localPersistence.loadSnapshot() {
                store.apply(snapshot)
                statusBanner = "已载入本地调试数据"
                statusTint = WeddingPalette.sage
            } else {
                store.apply(bootstrapData)
                statusBanner = configuration.shouldUseEmptyPlanDemo ? "当前是新用户空计划演示" : "当前是本地调试模式"
                statusTint = WeddingPalette.gold
                if !configuration.shouldUseEmptyPlanDemo {
                    saveLocalSnapshot()
                }
            }
            loadState = .loaded
            activeDataSourceMode = .mock
            lastLoadedAt = .now
            if configuration.shouldUseEmptyPlanDemo {
                selectedTab = .plan
            }
        } catch {
            loadState = .failed(error.localizedDescription)
            statusBanner = "数据加载失败"
            statusTint = WeddingPalette.warning
        }
    }

    func applyFork(from template: TemplatePreviewModel, options: TemplateForkOptions) {
        Task { @MainActor in
            mutatingTemplateIDs.insert(template.id)
            defer { mutatingTemplateIDs.remove(template.id) }

            do {
                try await activeRepository.forkTemplate(templateID: template.id, options: options)
                if isUsingLiveRepository, let liveRepository {
                    let bootstrapData = try await liveRepository.fetchBootstrapData()
                    store.apply(bootstrapData)
                } else {
                    statusBanner = "请先连接真实后端服务"
                    statusTint = WeddingPalette.warning
                    return
                }
                selectedTab = .plan
                statusBanner = "模板已套用到你的婚礼计划"
                statusTint = WeddingPalette.accent
            } catch {
                statusBanner = "套用模板失败：\(error.localizedDescription)"
                statusTint = WeddingPalette.warning
            }
        }
    }

    func generatePlanDraft(prompt: String, sourceLabel: String) async throws -> GeneratedPlanDraft {
        if isUsingLiveRepository, let liveRepository {
            return try await liveRepository.generatePlanDraft(prompt: prompt, sourceLabel: sourceLabel)
        }
        throw AppModelError.liveAPIUnavailable
    }

    func createGeneratedPlan(prompt: String, sourceLabel: String) async -> Bool {
        do {
            if isUsingLiveRepository, let liveRepository {
                let bootstrapData = try await liveRepository.createGeneratedPlan(prompt: prompt, sourceLabel: sourceLabel)
                store.apply(bootstrapData)
            } else {
                throw AppModelError.liveAPIUnavailable
            }
            selectedTab = .plan
            statusBanner = "计划已生成并保存"
            statusTint = WeddingPalette.accent
            return true
        } catch {
            statusBanner = "生成计划失败：\(error.localizedDescription)"
            statusTint = WeddingPalette.warning
            return false
        }
    }

    func applyRecommendedWeddingDate(_ recommendation: AlmanacRecommendationModel) {
        Task { @MainActor in
            guard !isUpdatingWeddingDate else { return }
            isUpdatingWeddingDate = true
            defer { isUpdatingWeddingDate = false }

            let previousDate = store.planSummary.weddingDate
            store.applyWeddingDate(recommendation.weddingDate)

            do {
                try await activeRepository.updateWeddingDate(planID: store.planSummary.id, weddingDate: recommendation.weddingDate)
                saveLocalSnapshot()
                selectedTab = .plan
                statusBanner = "候选婚期已加入当前计划"
                statusTint = WeddingPalette.sage
            } catch {
                if let previousDate {
                    store.applyWeddingDate(previousDate)
                }
                statusBanner = "婚期更新失败：\(error.localizedDescription)"
                statusTint = WeddingPalette.warning
            }
        }
    }

    func updateTaskStatus(taskID: UUID, status: TaskStatus) {
        Task { @MainActor in
            guard !mutatingTaskIDs.contains(taskID) else { return }
            guard let previousStatus = store.taskStatus(for: taskID) else { return }
            mutatingTaskIDs.insert(taskID)
            defer { mutatingTaskIDs.remove(taskID) }
            store.updateTaskStatus(taskID: taskID, status: status)

            do {
                try await activeRepository.updateTaskStatus(planID: store.planSummary.id, taskID: taskID, status: status)
                saveLocalSnapshot()
                statusBanner = "任务状态已更新"
                statusTint = taskStatusTint(status)
            } catch {
                store.updateTaskStatus(taskID: taskID, status: previousStatus)
                statusBanner = "任务状态更新失败：\(error.localizedDescription)"
                statusTint = WeddingPalette.warning
            }
        }
    }

    func updatePurchaseStatus(itemID: UUID, status: PurchaseItemStatus) {
        Task { @MainActor in
            guard !mutatingPurchaseIDs.contains(itemID) else { return }
            guard let previousStatus = store.purchaseStatus(for: itemID) else { return }
            mutatingPurchaseIDs.insert(itemID)
            defer { mutatingPurchaseIDs.remove(itemID) }
            store.updatePurchaseItemStatus(itemID: itemID, status: status)

            do {
                try await activeRepository.updatePurchaseItemStatus(planID: store.planSummary.id, itemID: itemID, status: status)
                saveLocalSnapshot()
                statusBanner = "采购状态已更新"
                statusTint = purchaseStatusTint(status)
            } catch {
                store.updatePurchaseItemStatus(itemID: itemID, status: previousStatus)
                statusBanner = "采购状态更新失败：\(error.localizedDescription)"
                statusTint = WeddingPalette.warning
            }
        }
    }

    func publishCommunityPost(content: String, type: CommunityPostType) {
        guard !content.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            statusBanner = "先写一点内容再发布"
            statusTint = WeddingPalette.warning
            return
        }

        statusBanner = "社区发布功能正在接入真实服务"
        statusTint = WeddingPalette.warning
    }

    func reactToCommunityPost(postID: UUID, reaction: CommunityPostReaction) {
        statusBanner = "社区互动功能正在接入真实服务"
        statusTint = WeddingPalette.warning
    }

    func addPostToCurrentPlan(_ post: CommunityPostModel) {
        statusBanner = "加入计划功能正在接入真实服务"
        statusTint = WeddingPalette.warning
    }

    func savePrivateCommunityDraft(content: String) {
        guard !content.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            statusBanner = "先写一点内容再保存"
            statusTint = WeddingPalette.warning
            return
        }

        statusBanner = "私密记录功能正在接入真实服务"
        statusTint = WeddingPalette.warning
    }

    func resetLocalProgress() {
        Task { @MainActor in
            do {
                try localPersistence.clearSnapshot()
                statusBanner = "本地缓存已清除"
                statusTint = WeddingPalette.sage
            } catch {
                statusBanner = "重置失败：\(error.localizedDescription)"
                statusTint = WeddingPalette.warning
            }
        }
    }

    var dataSourceSummary: String {
        activeDataSourceMode == .live ? "实时接口" : "本地调试"
    }

    private func saveLocalSnapshot() {
        do {
            try localPersistence.saveSnapshot(store.makeSnapshot())
        } catch {
            statusBanner = "本地保存失败：\(error.localizedDescription)"
            statusTint = WeddingPalette.warning
        }
    }

    private func makeCommunityPostTitle(from content: String, type: CommunityPostType) -> String {
        let firstLine = content
            .split(whereSeparator: \.isNewline)
            .first
            .map(String.init) ?? content
        let shortTitle = String(firstLine.prefix(22))

        switch type {
        case .note:
            return shortTitle.isEmpty ? "我的备婚进展" : shortTitle
        case .planTemplate:
            return "计划分享：\(shortTitle)"
        case .review:
            return "复盘：\(shortTitle)"
        case .checklist:
            return "清单：\(shortTitle)"
        case .question:
            return "问题：\(shortTitle)"
        }
    }

    private func makeCommunityPostTags(for type: CommunityPostType) -> [String] {
        switch type {
        case .note:
            return ["备婚进展", store.planSummary.city]
        case .planTemplate:
            return ["计划分享", "可套用", store.planSummary.city]
        case .review:
            return ["复盘", "避坑", store.planSummary.theme]
        case .checklist:
            return ["清单", "可加入计划"]
        case .question:
            return ["问答", store.planSummary.city, store.planSummary.theme]
        }
    }

    private func taskStatusTint(_ status: TaskStatus) -> Color {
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

    private func purchaseStatusTint(_ status: PurchaseItemStatus) -> Color {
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

    private var isUsingLiveRepository: Bool {
        configuration.dataSourceMode == .live && liveRepository != nil
    }
}

extension AppModel {
    enum AppModelError: LocalizedError {
        case liveAPIUnavailable

        var errorDescription: String? {
            switch self {
            case .liveAPIUnavailable:
                return "真实后端服务不可用，请先启动接口服务。"
            }
        }
    }
}
