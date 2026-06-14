import SwiftUI

struct PlanWorkspaceView: View {
    @EnvironmentObject private var appModel: AppModel
    @EnvironmentObject private var store: WeddingStore
    @State private var selectedTab: PlanWorkspaceTab = .overview
    @State private var completedTaskForShare: PlanTaskModel?
    @State private var selectedTaskForDetail: PlanTaskModel?
    @State private var isShowingAICreate = false
    @State private var isShowingAlmanac = false

    var body: some View {
        WeddingScreen("我的计划") {
            if store.hasActivePlan {
                planHeader
                tabSelector

                switch selectedTab {
                case .overview:
                    overviewSection
                case .tasks:
                    tasksSection
                case .budget:
                    budgetSection
                case .records:
                    recordSection
                }
            } else {
                emptyPlanLanding
            }
        }
        .sheet(item: $completedTaskForShare) { task in
            TaskCompletionShareSheet(task: task)
        }
        .sheet(item: $selectedTaskForDetail) { task in
            TaskDetailSheet(task: task)
                .environmentObject(appModel)
        }
        .sheet(isPresented: $isShowingAICreate) {
            NavigationStack {
                AICreatePlanView()
            }
            .environmentObject(appModel)
            .environmentObject(store)
        }
        .sheet(isPresented: $isShowingAlmanac) {
            NavigationStack {
                AlmanacPlannerView()
            }
            .environmentObject(appModel)
            .environmentObject(store)
        }
    }

    private var currentPlan: WeddingPlanSummary {
        store.planSummary
    }

    private var planHeader: some View {
        WeddingCard {
            VStack(alignment: .leading, spacing: 12) {
                Text(currentPlan.planName)
                    .font(.title2.weight(.bold))
                    .foregroundStyle(WeddingPalette.ink)

                Text(currentPlan.headerMeta)
                    .font(.subheadline)
                    .foregroundStyle(WeddingPalette.muted)

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        BadgeChip(title: currentPlan.stageName, tint: WeddingPalette.accent)
                        BadgeChip(title: currentPlan.budgetBand, tint: WeddingPalette.gold)
                        BadgeChip(title: currentPlan.styleLabel, tint: WeddingPalette.sage)
                    }
                }
            }
        }
    }

    private var emptyPlanLanding: some View {
        VStack(spacing: 18) {
            WeddingCard {
                VStack(alignment: .leading, spacing: 16) {
                    HStack {
                        Circle()
                            .fill(WeddingPalette.accentSoft)
                            .frame(width: 52, height: 52)
                            .overlay(Image(systemName: "sparkles").font(.title3.weight(.bold)).foregroundStyle(WeddingPalette.accent))

                        Spacer()

                        BadgeChip(title: "还没有计划", tint: WeddingPalette.gold)
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        Text("先不用从空白开始")
                            .font(.largeTitle.weight(.bold))
                            .foregroundStyle(WeddingPalette.ink)
                        Text("告诉喜筹你们想办怎样的婚礼，或者直接套用一份社区计划，我们会自动生成阶段、任务、预算和采购清单。")
                            .font(.subheadline)
                            .foregroundStyle(WeddingPalette.muted)
                    }

                    Button {
                        isShowingAICreate = true
                    } label: {
                        Label("创建我的婚礼计划", systemImage: "sparkles")
                            .font(.headline.weight(.semibold))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 15)
                    }
                    .buttonStyle(.plain)
                    .foregroundStyle(.white)
                    .background(WeddingPalette.accent, in: Capsule())
                }
            }

            WeddingCard(title: "你可以这样开始", subtitle: "三条路径都能生成自己的婚礼计划") {
                VStack(spacing: 12) {
                    emptyStartOption(
                        icon: "mic.fill",
                        title: "说出你们的想法",
                        subtitle: "例如：上海、15 万、100 人、草坪婚礼。",
                        tint: WeddingPalette.accent
                    ) {
                        isShowingAICreate = true
                    }

                    emptyStartOption(
                        icon: "arrow.triangle.branch",
                        title: "套用社区计划",
                        subtitle: "从同城、同预算、同风格新人的成熟计划开始改。",
                        tint: WeddingPalette.sage
                    ) {
                        appModel.selectedTab = .community
                    }

                    emptyStartOption(
                        icon: "calendar.badge.clock",
                        title: "先选婚期",
                        subtitle: "用黄历和生辰八字生成候选日期，再倒排计划。",
                        tint: WeddingPalette.gold
                    ) {
                        isShowingAlmanac = true
                    }
                }
            }

            if !store.templatePreviews.isEmpty {
                WeddingCard(title: "推荐先套用的计划", subtitle: "新用户最容易从这些模板起步") {
                    VStack(spacing: 12) {
                        ForEach(store.templatePreviews.prefix(2)) { template in
                            HStack(alignment: .top, spacing: 12) {
                                RoundedRectangle(cornerRadius: 16, style: .continuous)
                                    .fill(LinearGradient(colors: template.coverColors, startPoint: .topLeading, endPoint: .bottomTrailing))
                                    .frame(width: 58, height: 58)

                                VStack(alignment: .leading, spacing: 5) {
                                    Text(template.title)
                                        .font(.headline)
                                        .foregroundStyle(WeddingPalette.ink)
                                    Text("\(template.city) · \(template.budgetRange) · \(template.forkCount) 人套用")
                                        .font(.caption)
                                        .foregroundStyle(WeddingPalette.muted)
                                }

                                Spacer()

                                Button("套用") {
                                    appModel.applyFork(from: template, options: .default)
                                }
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(.white)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 8)
                                .background(WeddingPalette.accent, in: Capsule())
                            }
                            .padding(12)
                            .background(WeddingPalette.card)
                            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                        }
                    }
                }
            }
        }
    }

    private func emptyStartOption(
        icon: String,
        title: String,
        subtitle: String,
        tint: Color,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            HStack(alignment: .top, spacing: 12) {
                Image(systemName: icon)
                    .font(.headline)
                    .foregroundStyle(tint)
                    .frame(width: 38, height: 38)
                    .background(tint.opacity(0.14))
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))

                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.headline)
                        .foregroundStyle(WeddingPalette.ink)
                    Text(subtitle)
                        .font(.caption)
                        .foregroundStyle(WeddingPalette.muted)
                }

                Spacer()
            }
            .padding(14)
            .background(WeddingPalette.card)
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        }
        .buttonStyle(.plain)
    }

    private var tabSelector: some View {
        HStack(spacing: 10) {
            ForEach(PlanWorkspaceTab.allCases) { tab in
                Button {
                    selectedTab = tab
                } label: {
                    Text(tab.rawValue)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(selectedTab == tab ? Color.white : WeddingPalette.muted)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 10)
                        .background(selectedTab == tab ? WeddingPalette.accent : WeddingPalette.surface)
                        .clipShape(Capsule())
                }
                .buttonStyle(.plain)
            }
        }
    }

    private var overviewSection: some View {
        VStack(spacing: 18) {
            WeddingCard(title: "阶段路线", subtitle: "按婚期倒排，随执行情况持续优化") {
                VStack(spacing: 12) {
                    ForEach(store.stages) { stage in
                        HStack(alignment: .top, spacing: 12) {
                            Circle()
                                .fill(stage.isCurrent ? WeddingPalette.accent : WeddingPalette.accentSoft)
                                .frame(width: 12, height: 12)
                                .padding(.top, 5)

                            VStack(alignment: .leading, spacing: 6) {
                                HStack {
                                    Text(stage.title)
                                        .font(.headline)
                                    Spacer()
                                    Text(stage.windowLabel)
                                        .font(.caption)
                                        .foregroundStyle(WeddingPalette.muted)
                                }

                                Text(stage.summary)
                                    .font(.subheadline)
                                    .foregroundStyle(WeddingPalette.muted)
                            }
                        }
                    }
                }
            }

            WeddingCard(title: "当前阶段建议", subtitle: "基于进度和风险整理出的本周动作建议") {
                VStack(alignment: .leading, spacing: 10) {
                    ForEach(store.planSummary.focusNotes, id: \.self) { note in
                        Label(note, systemImage: "sparkles")
                            .font(.subheadline)
                            .foregroundStyle(WeddingPalette.ink)
                    }

                    Button {
                        appModel.statusBanner = "正在检查计划遗漏"
                        appModel.statusTint = WeddingPalette.accent
                    } label: {
                        Label("补全缺项", systemImage: "wand.and.stars")
                            .font(.subheadline.weight(.semibold))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                    }
                    .buttonStyle(.plain)
                    .foregroundStyle(.white)
                    .background(WeddingPalette.accent, in: Capsule())
                }
            }
        }
    }

    private var tasksSection: some View {
        WeddingCard(title: "任务清单", subtitle: "系统任务 + 自定义任务，子任务默认轻量折叠") {
            VStack(spacing: 12) {
                ForEach(store.prioritizedTasks) { task in
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(task.title)
                                    .font(.headline)
                                Text(task.stageTitle)
                                    .font(.caption)
                                    .foregroundStyle(WeddingPalette.muted)
                            }

                            Spacer()

                            Menu {
                                ForEach(TaskStatus.allCases) { status in
                                    Button(status.displayName) {
                                        appModel.updateTaskStatus(taskID: task.id, status: status)
                                        if status == .done {
                                            completedTaskForShare = task
                                        }
                                    }
                                }
                            } label: {
                                if appModel.mutatingTaskIDs.contains(task.id) {
                                    ProgressView()
                                        .controlSize(.small)
                                } else {
                                    Image(systemName: "ellipsis.circle")
                                        .font(.title3)
                                        .foregroundStyle(WeddingPalette.muted)
                                }
                            }
                            .disabled(appModel.mutatingTaskIDs.contains(task.id))

                            BadgeChip(title: task.statusDisplayName, tint: task.statusTint)
                        }

                        Text(task.executionHint)
                            .font(.subheadline)
                            .foregroundStyle(WeddingPalette.muted)

                        HStack(spacing: 8) {
                            BadgeChip(title: task.priorityDisplayName, tint: WeddingPalette.gold)
                            BadgeChip(title: task.dueDateText, tint: WeddingPalette.sage)
                        }

                        HStack(spacing: 10) {
                            Button {
                                selectedTaskForDetail = task
                            } label: {
                                Label("查看拆解", systemImage: "list.bullet.rectangle")
                                    .font(.caption.weight(.semibold))
                                    .foregroundStyle(WeddingPalette.accent)
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 8)
                                    .background(WeddingPalette.accentSoft, in: Capsule())
                            }
                            .buttonStyle(.plain)

                            Button {
                                appModel.statusBanner = "已生成下一层子任务建议"
                                appModel.statusTint = WeddingPalette.sage
                            } label: {
                                Label("继续深拆", systemImage: "wand.and.stars")
                                    .font(.caption.weight(.semibold))
                                    .foregroundStyle(WeddingPalette.sage)
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 8)
                                    .background(WeddingPalette.sage.opacity(0.12), in: Capsule())
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(14)
                    .background(WeddingPalette.card)
                    .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                }
            }
        }
    }

    private var budgetSection: some View {
        WeddingCard(title: "预算与采购", subtitle: "按类目管理支出，把灵感直接落到待采购") {
            VStack(spacing: 14) {
                ForEach(store.budgetCategories) { item in
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text(item.name)
                                .font(.headline)
                            Spacer()
                            Text(item.usageText)
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(item.isOverBudget ? WeddingPalette.warning : WeddingPalette.ink)
                        }

                        ProgressView(value: item.progressValue)
                            .tint(item.isOverBudget ? WeddingPalette.warning : WeddingPalette.accent)

                        Text(item.note)
                            .font(.caption)
                            .foregroundStyle(WeddingPalette.muted)
                    }
                }

                Divider()

                ForEach(store.purchaseHighlights) { item in
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(item.name)
                                .font(.headline)
                            Text(item.platformHint)
                                .font(.caption)
                                .foregroundStyle(WeddingPalette.muted)
                        }
                        Spacer()
                        Menu {
                            ForEach(PurchaseItemStatus.allCases) { status in
                                Button(status.displayName) {
                                    appModel.updatePurchaseStatus(itemID: item.id, status: status)
                                }
                            }
                        } label: {
                            if appModel.mutatingPurchaseIDs.contains(item.id) {
                                ProgressView()
                                    .controlSize(.small)
                            } else {
                                Image(systemName: "slider.horizontal.3")
                                    .font(.headline)
                                    .foregroundStyle(WeddingPalette.muted)
                            }
                        }
                        .disabled(appModel.mutatingPurchaseIDs.contains(item.id))
                        BadgeChip(title: item.statusDisplayName, tint: item.statusTint)
                    }
                }

                Button {
                    appModel.selectedTab = .budget
                } label: {
                    Label("打开完整预算中心", systemImage: "cart")
                        .font(.subheadline.weight(.semibold))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                }
                .buttonStyle(.plain)
                .foregroundStyle(.white)
                .background(WeddingPalette.accent, in: Capsule())
            }
        }
    }

    private var recordSection: some View {
        WeddingCard(title: "记录与文件", subtitle: "把决策、会议纪要和备婚日记沉淀成可分享资产") {
            VStack(alignment: .leading, spacing: 12) {
                ForEach(store.recordHighlights, id: \.self) { item in
                    VStack(alignment: .leading, spacing: 10) {
                        Label(item, systemImage: "note.text")
                            .font(.subheadline)
                            .foregroundStyle(WeddingPalette.ink)

                        HStack(spacing: 10) {
                            Button {
                                appModel.publishCommunityPost(content: item, type: .review)
                            } label: {
                                Label("发布复盘", systemImage: "person.3.sequence")
                                    .font(.caption.weight(.semibold))
                                    .foregroundStyle(WeddingPalette.accent)
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 8)
                                    .background(WeddingPalette.accentSoft, in: Capsule())
                            }
                            .buttonStyle(.plain)

                            Button {
                                appModel.statusBanner = "已加入当前计划灵感"
                                appModel.statusTint = WeddingPalette.sage
                            } label: {
                                Label("加入灵感", systemImage: "star")
                                    .font(.caption.weight(.semibold))
                                    .foregroundStyle(WeddingPalette.sage)
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 8)
                                    .background(WeddingPalette.sage.opacity(0.12), in: Capsule())
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(12)
                    .background(WeddingPalette.card)
                    .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                }
            }
        }
    }
}

private struct TaskCompletionShareSheet: View {
    let task: PlanTaskModel
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 20) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("你完成了「\(task.title)」")
                        .font(.title2.weight(.bold))
                        .foregroundStyle(WeddingPalette.ink)
                    Text("要把这次经验沉淀下来吗？可以先生成一篇复盘草稿。")
                        .font(.subheadline)
                        .foregroundStyle(WeddingPalette.muted)
                }

                VStack(spacing: 12) {
                    shareAction(title: "私密记录", subtitle: "只保存到你们的婚礼计划里", icon: "lock.doc")
                    shareAction(title: "发布到社区", subtitle: "让同路新人也能参考你的经验", icon: "person.3.sequence")
                    shareAction(title: "稍后再说", subtitle: "继续回到计划页推进下一件事", icon: "clock")
                }

                Spacer()
            }
            .padding(20)
            .background(WeddingPalette.background.ignoresSafeArea())
            .navigationTitle("完成记录")
#if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
#endif
            .toolbar {
#if os(iOS)
                ToolbarItem(placement: .topBarTrailing) {
                    Button("关闭") { dismiss() }
                }
#else
                ToolbarItem(placement: .confirmationAction) {
                    Button("关闭") { dismiss() }
                }
#endif
            }
        }
    }

    private func shareAction(title: String, subtitle: String, icon: String) -> some View {
        Button {
            dismiss()
        } label: {
            HStack(spacing: 12) {
                Image(systemName: icon)
                    .font(.headline)
                    .foregroundStyle(WeddingPalette.accent)
                    .frame(width: 38, height: 38)
                    .background(WeddingPalette.accentSoft)
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))

                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.headline)
                        .foregroundStyle(WeddingPalette.ink)
                    Text(subtitle)
                        .font(.caption)
                        .foregroundStyle(WeddingPalette.muted)
                }

                Spacer()
            }
            .padding(14)
            .background(WeddingPalette.surface)
            .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        }
        .buttonStyle(.plain)
    }
}

private struct TaskDetailSheet: View {
    let task: PlanTaskModel
    @EnvironmentObject private var appModel: AppModel
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    header
                    checklistSection
                    aiBreakdownSection
                    actionSection
                }
                .padding(20)
            }
            .background(WeddingPalette.backgroundGradient.ignoresSafeArea())
            .navigationTitle("任务详情")
#if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
#endif
            .toolbar {
#if os(iOS)
                ToolbarItem(placement: .topBarTrailing) {
                    Button("关闭") { dismiss() }
                }
#else
                ToolbarItem(placement: .confirmationAction) {
                    Button("关闭") { dismiss() }
                }
#endif
            }
        }
    }

    private var header: some View {
        WeddingCard {
            VStack(alignment: .leading, spacing: 12) {
                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text(task.title)
                            .font(.title2.weight(.bold))
                            .foregroundStyle(WeddingPalette.ink)
                        Text(task.detail)
                            .font(.subheadline)
                            .foregroundStyle(WeddingPalette.muted)
                    }

                    Spacer()

                    BadgeChip(title: task.statusDisplayName, tint: task.statusTint)
                }

                HStack(spacing: 8) {
                    BadgeChip(title: task.priorityDisplayName, tint: WeddingPalette.gold)
                    BadgeChip(title: task.dueDateText, tint: WeddingPalette.sage)
                    BadgeChip(title: task.stageTitle, tint: WeddingPalette.accent)
                }
            }
        }
    }

    private var checklistSection: some View {
        WeddingCard(title: "子清单", subtitle: "计划深度默认到任务下一级，必要时可以继续深拆") {
            VStack(alignment: .leading, spacing: 12) {
                ForEach(Array(task.checklist.enumerated()), id: \.offset) { index, item in
                    HStack(alignment: .top, spacing: 10) {
                        Image(systemName: index == 0 ? "checkmark.circle.fill" : "circle")
                            .foregroundStyle(index == 0 ? WeddingPalette.success : WeddingPalette.muted)
                            .padding(.top, 2)
                        Text(item)
                            .font(.subheadline)
                            .foregroundStyle(WeddingPalette.ink)
                    }
                }
            }
        }
    }

    private var aiBreakdownSection: some View {
        WeddingCard(title: "深拆建议", subtitle: "继续往下会变成可执行动作，不把计划拆到过度复杂") {
            VStack(alignment: .leading, spacing: 12) {
                ForEach(task.aiBreakdownSuggestions, id: \.self) { suggestion in
                    Label(suggestion, systemImage: "sparkles")
                        .font(.subheadline)
                        .foregroundStyle(WeddingPalette.ink)
                }

                Button {
                    appModel.statusBanner = "已把建议加入任务草稿"
                    appModel.statusTint = WeddingPalette.accent
                } label: {
                    Label("加入到子清单", systemImage: "plus.circle.fill")
                        .font(.subheadline.weight(.semibold))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                }
                .buttonStyle(.plain)
                .foregroundStyle(.white)
                .background(WeddingPalette.accent, in: Capsule())
            }
        }
    }

    private var actionSection: some View {
        WeddingCard(title: "协作与沉淀", subtitle: "任务不只是完成，也可以变成记录、经验和社区资产") {
            VStack(spacing: 12) {
                detailAction(title: "生成沟通话术", subtitle: "给供应商或家人的沟通模板", icon: "text.bubble")
                detailAction(title: "生成复盘草稿", subtitle: "完成后可私密保存或发布到社区", icon: "doc.text")
                detailAction(title: "关联预算采购", subtitle: "把任务里的物品加入预算中心", icon: "cart")
            }
        }
    }

    private func detailAction(title: String, subtitle: String, icon: String) -> some View {
        Button {
            appModel.statusBanner = "\(title) 已生成"
            appModel.statusTint = WeddingPalette.sage
        } label: {
            HStack(spacing: 12) {
                Image(systemName: icon)
                    .font(.headline)
                    .foregroundStyle(WeddingPalette.accent)
                    .frame(width: 38, height: 38)
                    .background(WeddingPalette.accentSoft)
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))

                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.headline)
                        .foregroundStyle(WeddingPalette.ink)
                    Text(subtitle)
                        .font(.caption)
                        .foregroundStyle(WeddingPalette.muted)
                }

                Spacer()
            }
            .padding(14)
            .background(WeddingPalette.card)
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        }
        .buttonStyle(.plain)
    }
}

enum PlanWorkspaceTab: String, CaseIterable, Identifiable {
    case overview = "总览"
    case tasks = "阶段任务"
    case budget = "预算采购"
    case records = "记录文件"

    var id: String { rawValue }
}
