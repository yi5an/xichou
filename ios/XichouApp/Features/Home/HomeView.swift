import SwiftUI

struct HomeView: View {
    @EnvironmentObject private var appModel: AppModel
    @EnvironmentObject private var store: WeddingStore
    @State private var isShowingAICreate = false
    @State private var isShowingAlmanac = false

    var body: some View {
        WeddingScreen("首页总控台") {
            heroSection
            journeyPathSection
            aiQuickActions
            planSnapshot
            fellowTravelerSection
            recommendedTemplates
            trendPosts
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

    private var heroSection: some View {
        let summary = store.planSummary

        return WeddingCard {
            VStack(alignment: .leading, spacing: 16) {
                HStack {
                    Circle()
                        .fill(WeddingPalette.accentSoft)
                        .frame(width: 42, height: 42)
                        .overlay(Text("喜").font(.headline.weight(.bold)).foregroundStyle(WeddingPalette.accent))

                    Spacer()

                    Label("助手在线", systemImage: "sparkles")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(WeddingPalette.accent)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 7)
                        .background(WeddingPalette.accentSoft, in: Capsule())
                }

                SectionHeader(
                    eyebrow: "Wedding OS",
                    title: "今天，我们先把最重要的三件事做好",
                    subtitle: "喜筹会根据你们的婚期、预算和当前进度，整理出现在最值得推进的事项。"
                )

                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                    MetricTile(
                        title: "距离婚礼",
                        value: summary.daysToWeddingText,
                        footnote: summary.stageName
                    )
                    MetricTile(
                        title: "计划推进",
                        value: summary.progressText,
                        footnote: summary.taskProgressNote
                    )
                    MetricTile(
                        title: "预算使用",
                        value: summary.budgetSpentText,
                        footnote: summary.budgetNote
                    )
                    MetricTile(
                        title: "社区资产",
                        value: summary.communityText,
                        footnote: "模板、笔记与灵感都能反哺计划"
                    )
                }

                Button {
                    appModel.statusBanner = "已开始检查本周计划"
                    appModel.statusTint = WeddingPalette.accent
                } label: {
                    Label("优化本周计划", systemImage: "sparkles")
                        .font(.headline.weight(.semibold))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 15)
                }
                .buttonStyle(.plain)
                .foregroundStyle(.white)
                .background(WeddingPalette.accent, in: Capsule())
            }
        }
    }

    private var journeyPathSection: some View {
        WeddingCard(title: "从现在到婚礼完成", subtitle: "喜筹会把计划、预算和社区复盘串成一条连续路径") {
            VStack(spacing: 12) {
                journeyStep(
                    index: "1",
                    title: "生成计划",
                    detail: "用一句话、语音或文件生成阶段、任务、预算和采购清单。",
                    actionTitle: "去生成",
                    icon: "sparkles",
                    tint: WeddingPalette.accent
                ) {
                    isShowingAICreate = true
                }

                journeyStep(
                    index: "2",
                    title: "执行本周重点",
                    detail: "进入计划工作台，完成任务、查看子清单，并继续细化执行动作。",
                    actionTitle: "看任务",
                    icon: "checklist",
                    tint: WeddingPalette.sage
                ) {
                    appModel.selectedTab = .plan
                }

                journeyStep(
                    index: "3",
                    title: "预算采购收口",
                    detail: "把社区种草和采购平台统一放进预算中心，状态会自动保存。",
                    actionTitle: "管预算",
                    icon: "cart",
                    tint: WeddingPalette.gold
                ) {
                    appModel.selectedTab = .budget
                }

                journeyStep(
                    index: "4",
                    title: "复盘并分享",
                    detail: "完成任务后沉淀记录，可私密保存，也可发布给同路新人。",
                    actionTitle: "去社区",
                    icon: "person.3.sequence",
                    tint: WeddingPalette.accent
                ) {
                    appModel.selectedTab = .community
                }
            }
        }
    }

    private var integrationStatusSection: some View {
        WeddingCard(title: "联调状态", subtitle: "当前应用已切到真实接口模式") {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 8) {
                    Label(appModel.dataSourceSummary, systemImage: "dot.radiowaves.left.and.right")
                        .font(.headline)
                        .foregroundStyle(WeddingPalette.ink)

                    Text(lastLoadedText)
                        .font(.subheadline)
                        .foregroundStyle(WeddingPalette.muted)
                }

                Spacer()

                Button("重新同步") {
                    Task {
                        await appModel.refresh()
                    }
                }
                .buttonStyle(.borderedProminent)
                .tint(WeddingPalette.accent)
                .disabled(appModel.loadState == .loading)
            }
        }
    }

    private var aiQuickActions: some View {
        WeddingCard(title: "不知道从哪里开始？", subtitle: "说一句你们想办的婚礼，先生成一版完整计划。") {
            VStack(spacing: 12) {
                Button {
                    isShowingAICreate = true
                } label: {
                    actionRow(icon: "sparkles", title: "创建婚礼计划", detail: "从城市、预算和婚期范围生成完整筹备框架")
                }
                .buttonStyle(.plain)

                Button {
                    isShowingAICreate = true
                } label: {
                    actionRow(icon: "mic.fill", title: "语音生成", detail: "说出需求，自动转写并生成任务和预算")
                }
                .buttonStyle(.plain)

                Button {
                    isShowingAICreate = true
                } label: {
                    actionRow(icon: "doc.text.fill", title: "文件生成", detail: "从报价单、需求表和聊天纪要中抽取结构化计划")
                }
                .buttonStyle(.plain)

                Button {
                    appModel.selectedTab = .budget
                } label: {
                    actionRow(icon: "cart.fill", title: "预算与采购工作台", detail: "把预算、采购平台和社区内容统一收口")
                }
                .buttonStyle(.plain)

                Button {
                    isShowingAlmanac = true
                } label: {
                    actionRow(icon: "calendar.badge.clock", title: "黄历与八字择日", detail: "结合黄历、八字与现实约束输出候选婚期")
                }
                .buttonStyle(.plain)
            }
        }
    }

    private var planSnapshot: some View {
        WeddingCard(title: "本周最重要的 3 件事", subtitle: "聚焦当前阶段，减少备婚内耗") {
            VStack(alignment: .leading, spacing: 14) {
                ForEach(store.prioritizedTasks.prefix(3)) { task in
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text(task.title)
                                .font(.headline)
                                .foregroundStyle(WeddingPalette.ink)
                            Spacer()
                            BadgeChip(title: task.statusDisplayName, tint: task.statusTint)
                        }

                        Text(task.executionHint)
                            .font(.subheadline)
                            .foregroundStyle(WeddingPalette.muted)
                    }

                    if task.id != store.prioritizedTasks.prefix(3).last?.id {
                        Divider()
                    }
                }
            }
        }
    }

    private var fellowTravelerSection: some View {
        WeddingCard(title: "和你相似的新人正在这样筹备", subtitle: "不是你一个人在备婚，看看同路人的进展和经验") {
            VStack(spacing: 12) {
                socialActivityRow(
                    avatar: "木",
                    title: "@木木备婚 刚完成「场地雨备方案确认」",
                    meta: "上海 · 草坪婚礼 · 预算 15 万",
                    action: "查看她的计划"
                )
                socialActivityRow(
                    avatar: "棠",
                    title: "@棠棠 发布了「草坪婚礼主纱怎么选」",
                    meta: "收藏 622 · 评论 91",
                    action: "加入灵感板"
                )
            }
        }
    }

    private var recommendedTemplates: some View {
        WeddingCard(title: "推荐可套用计划", subtitle: "你不用从空白开始，成熟模板可以直接变成自己的计划") {
            VStack(spacing: 12) {
                ForEach(store.featuredTemplates.prefix(3)) { template in
                    VStack(alignment: .leading, spacing: 8) {
                        HStack(alignment: .top) {
                            VStack(alignment: .leading, spacing: 6) {
                                Text(template.title)
                                    .font(.headline)
                                    .foregroundStyle(WeddingPalette.ink)
                                Text(template.summary)
                                    .font(.subheadline)
                                    .foregroundStyle(WeddingPalette.muted)
                            }
                            Spacer()
                            BadgeChip(title: "\(template.forkCount) 人套用", tint: WeddingPalette.accent)
                        }

                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                BadgeChip(title: template.city, tint: WeddingPalette.sage)
                                BadgeChip(title: template.budgetBand, tint: WeddingPalette.gold)
                                BadgeChip(title: template.styleLabel, tint: WeddingPalette.accent)
                            }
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

    private var trendPosts: some View {
        WeddingCard(title: "热门经验内容", subtitle: "把别人的经验，转成自己的判断和清单") {
            VStack(spacing: 12) {
                ForEach(store.highlightPosts.prefix(2)) { post in
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text(post.title)
                                .font(.headline)
                            Spacer()
                            BadgeChip(title: post.postTypeDisplayName, tint: WeddingPalette.sage)
                        }
                        Text(post.summary)
                            .font(.subheadline)
                            .foregroundStyle(WeddingPalette.muted)
                        HStack(spacing: 10) {
                            Text("收藏 \(post.favoriteCount)")
                            Text("点赞 \(post.likeCount)")
                        }
                        .font(.caption)
                        .foregroundStyle(WeddingPalette.muted)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(14)
                    .background(WeddingPalette.card)
                    .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                }
            }
        }
    }

    private func actionRow(icon: String, title: String, detail: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: icon)
                .font(.headline)
                .foregroundStyle(WeddingPalette.accent)
                .frame(width: 28, height: 28)
                .background(WeddingPalette.accentSoft)
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.headline)
                    .foregroundStyle(WeddingPalette.ink)
                Text(detail)
                    .font(.subheadline)
                    .foregroundStyle(WeddingPalette.muted)
            }

            Spacer()
        }
    }

    private func socialActivityRow(avatar: String, title: String, meta: String, action: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Circle()
                .fill(WeddingPalette.accentSoft)
                .frame(width: 38, height: 38)
                .overlay(Text(avatar).font(.caption.weight(.bold)).foregroundStyle(WeddingPalette.accent))

            VStack(alignment: .leading, spacing: 5) {
                Text(title)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(WeddingPalette.ink)
                Text(meta)
                    .font(.caption)
                    .foregroundStyle(WeddingPalette.muted)
            }

            Spacer()

            Text(action)
                .font(.caption.weight(.semibold))
                .foregroundStyle(.white)
                .padding(.horizontal, 10)
                .padding(.vertical, 7)
                .background(WeddingPalette.sage, in: Capsule())
        }
        .padding(12)
        .background(WeddingPalette.card)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
    }

    private func journeyStep(
        index: String,
        title: String,
        detail: String,
        actionTitle: String,
        icon: String,
        tint: Color,
        action: @escaping () -> Void
    ) -> some View {
        HStack(alignment: .top, spacing: 12) {
            ZStack {
                Circle()
                    .fill(tint.opacity(0.16))
                    .frame(width: 42, height: 42)
                Text(index)
                    .font(.headline.weight(.bold))
                    .foregroundStyle(tint)
            }

            VStack(alignment: .leading, spacing: 5) {
                HStack(spacing: 6) {
                    Image(systemName: icon)
                        .foregroundStyle(tint)
                    Text(title)
                        .font(.headline)
                        .foregroundStyle(WeddingPalette.ink)
                }
                Text(detail)
                    .font(.caption)
                    .foregroundStyle(WeddingPalette.muted)
            }

            Spacer()

            Button(action: action) {
                Text(actionTitle)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 11)
                    .padding(.vertical, 8)
                    .background(tint, in: Capsule())
            }
            .buttonStyle(.plain)
        }
        .padding(12)
        .background(WeddingPalette.card)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
    }

    private var lastLoadedText: String {
        guard let lastLoadedAt = appModel.lastLoadedAt else {
            return "尚未完成首次同步"
        }

        return "最近同步：\(lastLoadedAt.homeTimestampText)"
    }
}
