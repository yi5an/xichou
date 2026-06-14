import SwiftUI

struct CommunityHubView: View {
    @EnvironmentObject private var appModel: AppModel
    @EnvironmentObject private var store: WeddingStore
    @StateObject private var viewModel = CommunityViewModel()

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    heroHeader
                    composerEntry
                    categoryTabs
                    switch viewModel.selectedCategory {
                    case .activity:
                        activitySection
                    case .plans:
                        templateSection
                    case .experience:
                        postSection
                    case .questions:
                        questionSection
                    }
                    mixedPreviewSection
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 18)
            }
            .background(communityBackground.ignoresSafeArea())
            .navigationTitle("社区")
            .searchable(text: $viewModel.searchText, prompt: "搜索模板、帖子、城市")
            .refreshable {
                await appModel.refresh()
            }
            .sheet(isPresented: $viewModel.isShowingForkSheet) {
                if let template = viewModel.forkSourceTemplate {
                    CommunityForkSheet(template: template) { options in
                        appModel.applyFork(from: template, options: options)
                        viewModel.completeFork()
                    }
                }
            }
            .sheet(item: $viewModel.selectedTemplate) { template in
                CommunityTemplateDetailView(template: template) {
                    viewModel.promptFork(for: template)
                }
            }
            .sheet(isPresented: $viewModel.isShowingComposer) {
                CommunityComposerSheet()
                    .environmentObject(appModel)
            }
        }
    }

    private var heroHeader: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("婚礼筹备社区")
                        .font(.largeTitle.bold())
                    Text("很多新人正在一起备婚，计划可套用，经验能反哺你的清单。")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                Spacer(minLength: 12)
                VStack(alignment: .trailing, spacing: 6) {
                    Text("P0")
                        .font(.headline.bold())
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(.white.opacity(0.7), in: Capsule())
                    Text("计划驱动")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }

            HStack(spacing: 10) {
                ActionPill(title: "生成计划", symbol: "sparkles") {
                    appModel.selectedTab = .plan
                    appModel.statusBanner = "会参考社区经验优化你的计划"
                    appModel.statusTint = WeddingPalette.accent
                }
                ActionPill(title: "语音发帖", symbol: "mic.fill") {
                    viewModel.isShowingComposer = true
                }
                ActionPill(title: "文件复盘", symbol: "doc.fill") {
                    viewModel.isShowingComposer = true
                }
            }
        }
        .padding(18)
        .background(.white.opacity(0.88), in: RoundedRectangle(cornerRadius: 28, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .strokeBorder(.white.opacity(0.65), lineWidth: 1)
        )
        .shadow(color: .black.opacity(0.06), radius: 24, x: 0, y: 12)
    }

    private var composerEntry: some View {
        HStack(alignment: .center, spacing: 12) {
            ZStack(alignment: .bottomTrailing) {
                Circle()
                    .fill(WeddingPalette.accentSoft)
                    .frame(width: 46, height: 46)
                    .overlay(Text("我").font(.headline.weight(.bold)).foregroundStyle(WeddingPalette.accent))
                Circle()
                    .fill(WeddingPalette.sage)
                    .frame(width: 15, height: 15)
                    .overlay(Image(systemName: "plus").font(.system(size: 8, weight: .bold)).foregroundStyle(.white))
            }

            VStack(alignment: .leading, spacing: 4) {
                Text("记录一下今天的备婚进展")
                    .font(.headline.weight(.semibold))
                    .foregroundStyle(WeddingPalette.ink)
                Text("完成任务、问个问题、发一篇复盘，都能反哺你的计划。")
                    .font(.caption)
                    .foregroundStyle(WeddingPalette.muted)
            }

            Spacer()

            Button {
                viewModel.isShowingComposer = true
            } label: {
                Text("发布")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 9)
                    .background(WeddingPalette.accent, in: Capsule())
            }
            .buttonStyle(.plain)
        }
        .padding(14)
        .background(.white.opacity(0.9), in: RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .strokeBorder(.white.opacity(0.7), lineWidth: 1)
        )
        .shadow(color: .black.opacity(0.04), radius: 14, x: 0, y: 8)
    }

    private var categoryTabs: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                ForEach(CommunityFeedCategory.allCases) { category in
                    Button {
                        viewModel.selectedCategory = category
                    } label: {
                        Text(category.rawValue)
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(viewModel.selectedCategory == category ? .white : .primary)
                            .padding(.vertical, 10)
                            .padding(.horizontal, 16)
                            .background(
                                Capsule()
                                    .fill(viewModel.selectedCategory == category ? Color(red: 0.72, green: 0.46, blue: 0.43) : Color.white.opacity(0.9))
                            )
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private var templateSection: some View {
        let templates = viewModel.filteredTemplates(from: store.templatePreviews)

        return VStack(alignment: .leading, spacing: 14) {
            sectionHeader(title: "可套用计划", subtitle: "别人跑通过的筹备路径，可以直接生成你的版本")

            if templates.isEmpty {
                CommunityEmptyState(message: "还没有可展示的模板，稍后会从社区接口同步进来。")
            }

            ForEach(templates) { template in
                CommunityTemplateCard(template: template) {
                    viewModel.openTemplate(template)
                } onFork: {
                    viewModel.promptFork(for: template)
                }
            }
        }
    }

    private var postSection: some View {
        let posts = viewModel.filteredPosts(from: store.communityPosts)

        return VStack(alignment: .leading, spacing: 14) {
            sectionHeader(title: "经验内容", subtitle: "真实筹备过程、避坑记录和灵感沉淀")

            if posts.isEmpty {
                CommunityEmptyState(message: "还没有可展示的经验内容，稍后会从社区接口同步进来。")
            }

            ForEach(posts) { post in
                CommunityPostCard(post: post, relatedTemplateTitle: viewModel.templateTitle(for: post.relatedTemplateID, in: store.templatePreviews))
            }
        }
    }

    private var activitySection: some View {
        VStack(alignment: .leading, spacing: 14) {
            sectionHeader(title: "同路新人动态", subtitle: "让你感觉不是一个人在备婚")

            CommunityActivityCard(
                avatar: "木",
                title: "@木木备婚 完成了「场地雨备方案确认」",
                detail: "上海 · 草坪婚礼 · 预算 15 万",
                stats: "12 位同城新人正在关注",
                action: "查看计划",
                tint: WeddingPalette.sage
            )

            if let template = store.templatePreviews.first {
                CommunityActivityCard(
                    avatar: "晓",
                    title: "@新人晓棠 套用了「\(template.title)」",
                    detail: "\(template.city) · \(template.budgetRange) · \(template.styleTags.joined(separator: " / "))",
                    stats: "\(template.forkCount) 人已套用 · 382 条讨论",
                    action: "套用同款",
                    tint: WeddingPalette.accent
                )
            }

            if let post = store.communityPosts.first {
                CommunityPostCard(post: post, relatedTemplateTitle: viewModel.templateTitle(for: post.relatedTemplateID, in: store.templatePreviews))
            }
        }
    }

    private var questionSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            sectionHeader(title: "新人问答", subtitle: "同城、同预算、同风格的问题优先出现")

            CommunityQuestionCard(
                title: "问题：怎么应对草坪婚礼下雨？",
                detail: "发布了草坪婚礼场地雨备方案，正在收集同城酒店经验。",
                tag: "上海 · 草坪婚礼",
                answers: "8 条回答"
            )
            CommunityQuestionCard(
                title: "同城讨论：上海户外婚礼摄影团队怎么选？",
                detail: "大家正在对比纪实感、交付周期和双机位套餐。",
                tag: "摄影摄像",
                answers: "16 条回答"
            )
        }
    }

    private var mixedPreviewSection: some View {
        let featuredTemplate = viewModel.featuredTemplate(from: store.templatePreviews)
        let featuredPost = viewModel.featuredPost(from: store.communityPosts)

        return VStack(alignment: .leading, spacing: 14) {
            sectionHeader(title: "推荐给你", subtitle: "模板和帖子混合展示，支持快速进入计划")

            if let featuredTemplate {
                CommunityTemplateCard(template: featuredTemplate) {
                    viewModel.openTemplate(featuredTemplate)
                } onFork: {
                    viewModel.promptFork(for: featuredTemplate)
                }
            }

            if let featuredPost {
                CommunityPostCard(post: featuredPost, relatedTemplateTitle: viewModel.templateTitle(for: featuredPost.relatedTemplateID, in: store.templatePreviews))
            }
        }
    }

    private func sectionHeader(title: String, subtitle: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.headline.bold())
            Text(subtitle)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }

    private var communityBackground: LinearGradient {
        LinearGradient(
            colors: [
                Color(red: 0.99, green: 0.95, blue: 0.92),
                Color(red: 0.96, green: 0.88, blue: 0.85),
                Color(red: 0.99, green: 0.98, blue: 0.97)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
}

private struct ActionPill: View {
    let title: String
    let symbol: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Image(systemName: symbol)
                    .font(.caption.weight(.bold))
                Text(title)
                    .font(.caption.weight(.semibold))
            }
            .foregroundStyle(Color(red: 0.52, green: 0.31, blue: 0.28))
            .padding(.vertical, 10)
            .padding(.horizontal, 12)
            .background(Color.white.opacity(0.8), in: Capsule())
        }
        .buttonStyle(.plain)
    }
}

struct CommunityTemplateCard: View {
    let template: TemplatePreviewModel
    let onOpen: () -> Void
    let onFork: () -> Void

    var body: some View {
        Button(action: onOpen) {
            VStack(alignment: .leading, spacing: 14) {
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: template.coverColors,
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(height: 150)
                    .overlay(alignment: .topLeading) {
                        VStack(alignment: .leading, spacing: 10) {
                            Text(template.title)
                                .font(.headline.bold())
                                .foregroundStyle(.white)
                            Text(template.subtitle)
                                .font(.caption)
                                .foregroundStyle(.white.opacity(0.9))
                                .lineLimit(3)
                        }
                        .padding(16)
                    }
                    .overlay(alignment: .bottomTrailing) {
                        VStack(alignment: .trailing, spacing: 4) {
                            Text(template.budgetText)
                                .font(.caption.weight(.semibold))
                            Text(template.styleText)
                                .font(.caption2)
                        }
                        .foregroundStyle(.white.opacity(0.95))
                        .padding(16)
                    }

                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        Text(template.authorName)
                            .font(.subheadline.weight(.semibold))
                        Spacer()
                        Text("\(template.forkCount) 人套用")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(.secondary)
                    }

                    HStack {
                        Text(template.city)
                        Text("·")
                        Text("\(template.taskCount) 项任务")
                        Text("·")
                        Text("382 条评论")
                    }
                    .font(.caption)
                    .foregroundStyle(.secondary)

                    FlowTags(tags: template.tags)

                    HStack(spacing: -6) {
                        ForEach(["木", "棠", "晓"], id: \.self) { name in
                            Circle()
                                .fill(WeddingPalette.accentSoft)
                                .frame(width: 24, height: 24)
                                .overlay(Text(name).font(.caption2.weight(.bold)).foregroundStyle(WeddingPalette.accent))
                                .overlay(Circle().stroke(.white, lineWidth: 2))
                        }
                        Text(" 86 位同城新人正在用")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }

                    HStack(spacing: 10) {
                        SocialActionButton(title: "讨论", symbol: "bubble.right", tint: WeddingPalette.sage)
                        Button("套用模板", action: onFork)
                            .buttonStyle(CommunityPrimaryButtonStyle())
                        Spacer()
                        SocialActionButton(title: "详情", symbol: "chevron.right.circle", tint: WeddingPalette.muted)
                    }
                }
                .padding(.horizontal, 2)
            }
            .padding(14)
            .background(.white.opacity(0.9), in: RoundedRectangle(cornerRadius: 26, style: .continuous))
            .shadow(color: .black.opacity(0.05), radius: 16, x: 0, y: 8)
        }
        .buttonStyle(.plain)
    }
}

struct CommunityPostCard: View {
    let post: CommunityPostModel
    let relatedTemplateTitle: String?
    @EnvironmentObject private var appModel: AppModel

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: post.coverColors,
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(height: 132)
                .overlay(alignment: .bottomLeading) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text(post.postTypeDisplayName)
                            .font(.caption.weight(.semibold))
                            .padding(.horizontal, 10)
                            .padding(.vertical, 5)
                            .background(.white.opacity(0.2), in: Capsule())
                            .foregroundStyle(.white)
                        Text(post.title)
                            .font(.headline.bold())
                            .foregroundStyle(.white)
                            .lineLimit(2)
                    }
                    .padding(16)
                }

            VStack(alignment: .leading, spacing: 10) {
                Text(post.summary)
                    .font(.subheadline)
                    .foregroundStyle(.primary)
                    .lineLimit(3)

                HStack {
                    Label(post.authorName, systemImage: "person.fill")
                    Spacer()
                    Label(post.createdAt.communityDateText, systemImage: "calendar")
                }
                .font(.caption)
                .foregroundStyle(.secondary)

                if let related = relatedTemplateTitle {
                    Text("关联模板: \(related)")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(Color(red: 0.58, green: 0.34, blue: 0.32))
                }

                HStack(spacing: 10) {
                    SocialActionButton(title: "\(post.likeCount)", symbol: "heart", tint: WeddingPalette.accent) {
                        appModel.reactToCommunityPost(postID: post.id, reaction: .like)
                    }
                    SocialActionButton(title: "\(post.commentCount)", symbol: "bubble.right", tint: WeddingPalette.sage) {
                        appModel.reactToCommunityPost(postID: post.id, reaction: .comment)
                    }
                    SocialActionButton(title: "收藏 \(post.saveCount)", symbol: "star", tint: WeddingPalette.gold) {
                        appModel.reactToCommunityPost(postID: post.id, reaction: .save)
                    }
                    Spacer()
                    SocialActionButton(title: "加入计划", symbol: "plus.circle.fill", tint: WeddingPalette.accent) {
                        appModel.addPostToCurrentPlan(post)
                    }
                }
            }
            .padding(.horizontal, 2)
        }
        .padding(14)
        .background(.white.opacity(0.9), in: RoundedRectangle(cornerRadius: 26, style: .continuous))
        .shadow(color: .black.opacity(0.05), radius: 16, x: 0, y: 8)
    }
}

private struct CommunityActivityCard: View {
    let avatar: String
    let title: String
    let detail: String
    let stats: String
    let action: String
    let tint: Color

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Circle()
                .fill(tint.opacity(0.16))
                .frame(width: 40, height: 40)
                .overlay(Text(avatar).font(.caption.weight(.bold)).foregroundStyle(tint))

            VStack(alignment: .leading, spacing: 7) {
                Text(title)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.primary)
                Text(detail)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Text(stats)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(tint)

                HStack(spacing: 10) {
                    SocialActionButton(title: "赞同", symbol: "hand.thumbsup", tint: tint)
                    SocialActionButton(title: "评论", symbol: "bubble.right", tint: WeddingPalette.muted)
                    SocialActionButton(title: "收藏", symbol: "star", tint: WeddingPalette.gold)
                }
            }

            Spacer()

            Text(action)
                .font(.caption.weight(.semibold))
                .foregroundStyle(.white)
                .padding(.horizontal, 10)
                .padding(.vertical, 8)
                .background(tint, in: Capsule())
        }
        .padding(14)
        .background(.white.opacity(0.9), in: RoundedRectangle(cornerRadius: 24, style: .continuous))
        .shadow(color: .black.opacity(0.04), radius: 12, x: 0, y: 8)
    }
}

private struct CommunityQuestionCard: View {
    let title: String
    let detail: String
    let tag: String
    let answers: String

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(.headline.weight(.semibold))
                .foregroundStyle(.primary)
            Text(detail)
                .font(.subheadline)
                .foregroundStyle(.secondary)
            HStack {
                Text(tag)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(WeddingPalette.accent)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(WeddingPalette.accentSoft, in: Capsule())
                Spacer()
                Text(answers)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
            }

            HStack(spacing: 10) {
                SocialActionButton(title: "我也想问", symbol: "person.2.wave.2", tint: WeddingPalette.accent)
                SocialActionButton(title: "回答", symbol: "square.and.pencil", tint: WeddingPalette.sage)
                Spacer()
            }
        }
        .padding(14)
        .background(.white.opacity(0.9), in: RoundedRectangle(cornerRadius: 24, style: .continuous))
        .shadow(color: .black.opacity(0.04), radius: 12, x: 0, y: 8)
    }
}

private struct SocialActionButton: View {
    let title: String
    let symbol: String
    let tint: Color
    var action: () -> Void = {}

    var body: some View {
        Button(action: action) {
            HStack(spacing: 5) {
                Image(systemName: symbol)
                Text(title)
            }
            .font(.caption.weight(.semibold))
            .foregroundStyle(tint)
            .padding(.horizontal, 10)
            .padding(.vertical, 7)
            .background(tint.opacity(0.11), in: Capsule())
        }
        .buttonStyle(.plain)
    }
}

private struct CommunityComposerSheet: View {
    @EnvironmentObject private var appModel: AppModel
    @Environment(\.dismiss) private var dismiss
    @State private var selectedIntent: CommunityComposerIntent = .progress
    @State private var content = "今天完成了场地雨备方案确认，顺手整理了供应商沟通清单。"

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 18) {
                VStack(alignment: .leading, spacing: 7) {
                    Text("发布到社区")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(WeddingPalette.accent)
                    Text("把备婚过程变成可复用资产")
                        .font(.title2.weight(.bold))
                        .foregroundStyle(WeddingPalette.ink)
                    Text("可以公开分享，也可以先存为私密记录。喜筹会帮你把碎片内容整理成计划、经验或问答。")
                        .font(.subheadline)
                        .foregroundStyle(WeddingPalette.muted)
                }

                HStack(spacing: 10) {
                    ForEach(CommunityComposerIntent.allCases) { intent in
                        Button {
                            selectedIntent = intent
                            content = intent.placeholder
                        } label: {
                            VStack(spacing: 7) {
                                Image(systemName: intent.symbol)
                                    .font(.headline)
                                Text(intent.rawValue)
                                    .font(.caption.weight(.semibold))
                            }
                            .foregroundStyle(selectedIntent == intent ? .white : WeddingPalette.accent)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .background(selectedIntent == intent ? WeddingPalette.accent : WeddingPalette.accentSoft, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                        }
                        .buttonStyle(.plain)
                    }
                }

                VStack(alignment: .leading, spacing: 10) {
                    Text(selectedIntent.guidance)
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(WeddingPalette.muted)

                    TextEditor(text: $content)
                        .font(.body)
                        .scrollContentBackground(.hidden)
                        .padding(12)
                        .frame(minHeight: 170)
                        .background(WeddingPalette.card, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 22, style: .continuous)
                                .stroke(WeddingPalette.accentSoft, lineWidth: 1)
                        )
                }

                WeddingCard {
                    VStack(alignment: .leading, spacing: 10) {
                        Label("自动提炼标题、标签和可加入计划的任务", systemImage: "sparkles")
                        Label("可选择关联当前阶段、预算类目或采购清单", systemImage: "link")
                        Label("公开内容不会带出生辰八字等私密信息", systemImage: "lock.shield")
                    }
                    .font(.subheadline)
                    .foregroundStyle(WeddingPalette.ink)
                }

                HStack(spacing: 12) {
                    Button {
                        appModel.savePrivateCommunityDraft(content: content)
                        dismiss()
                    } label: {
                        Text("私密保存")
                            .font(.subheadline.weight(.semibold))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 13)
                    }
                    .buttonStyle(.plain)
                    .foregroundStyle(WeddingPalette.accent)
                    .background(WeddingPalette.accentSoft, in: Capsule())

                    Button {
                        appModel.publishCommunityPost(content: content, type: selectedIntent.postType)
                        dismiss()
                    } label: {
                        Text("润色后发布")
                            .font(.subheadline.weight(.semibold))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 13)
                    }
                    .buttonStyle(.plain)
                    .foregroundStyle(.white)
                    .background(WeddingPalette.accent, in: Capsule())
                }

                Spacer()
            }
            .padding(20)
            .background(WeddingPalette.background.ignoresSafeArea())
            .navigationTitle("发动态")
#if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("关闭") { dismiss() }
                }
            }
#endif
        }
    }
}

private enum CommunityComposerIntent: String, CaseIterable, Identifiable {
    case progress = "进展"
    case question = "提问"
    case review = "复盘"

    var id: String { rawValue }

    var symbol: String {
        switch self {
        case .progress:
            return "checkmark.seal"
        case .question:
            return "questionmark.bubble"
        case .review:
            return "doc.text.magnifyingglass"
        }
    }

    var guidance: String {
        switch self {
        case .progress:
            return "适合记录完成了什么、遇到什么阻塞、下一步准备做什么。"
        case .question:
            return "适合把城市、预算、风格和卡点说清楚，方便同路新人回答。"
        case .review:
            return "适合沉淀避坑、价格、供应商沟通和最后决策原因。"
        }
    }

    var placeholder: String {
        switch self {
        case .progress:
            return "今天完成了场地雨备方案确认，顺手整理了供应商沟通清单。"
        case .question:
            return "上海 120 人草坪婚礼，如果遇到下雨，大家会优先选室内备选厅还是透明棚？"
        case .review:
            return "我们对比了三家摄影团队，最后选定的原因是交付周期、纪实风格和双机位稳定性。"
        }
    }

    var postType: CommunityPostType {
        switch self {
        case .progress:
            return .note
        case .question:
            return .question
        case .review:
            return .review
        }
    }
}

private struct FlowTags: View {
    let tags: [String]

    var body: some View {
        FlexibleWrapLayout(spacing: 8) {
            ForEach(tags, id: \.self) { tag in
                Text(tag)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(Color(red: 0.55, green: 0.33, blue: 0.30))
                    .padding(.vertical, 6)
                    .padding(.horizontal, 10)
                    .background(Color(red: 0.99, green: 0.94, blue: 0.93), in: Capsule())
            }
        }
    }
}

private struct FlexibleWrapLayout<Content: View>: View {
    let spacing: CGFloat
    @ViewBuilder let content: () -> Content

    var body: some View {
        // Lightweight wrapping layout using a nested VStack/HStack pair.
        VStack(alignment: .leading, spacing: spacing) {
            content()
        }
    }
}

private struct CommunityPrimaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.caption.weight(.semibold))
            .foregroundStyle(.white)
            .padding(.vertical, 9)
            .padding(.horizontal, 14)
            .background(Color(red: 0.72, green: 0.46, blue: 0.43), in: Capsule())
            .scaleEffect(configuration.isPressed ? 0.98 : 1)
    }
}

struct CommunityHomeView: View {
    var body: some View {
        CommunityHubView()
    }
}

private struct CommunityEmptyState: View {
    let message: String

    var body: some View {
        Text(message)
            .font(.subheadline)
            .foregroundStyle(.secondary)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(16)
            .background(.white.opacity(0.85), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
    }
}

struct CommunityHubView_Previews: PreviewProvider {
    static var previews: some View {
        CommunityHubView()
    }
}

extension TemplatePreviewModel {
    var coverColors: [Color] {
        switch city {
        case "上海":
            return [Color(red: 0.97, green: 0.85, blue: 0.77), Color(red: 0.77, green: 0.54, blue: 0.49)]
        case "杭州":
            return [Color(red: 0.94, green: 0.89, blue: 0.82), Color(red: 0.73, green: 0.55, blue: 0.39)]
        default:
            return [Color(red: 0.97, green: 0.87, blue: 0.84), Color(red: 0.82, green: 0.62, blue: 0.57)]
        }
    }

    var budgetText: String { budgetRange }
    var styleText: String { styleTags.joined(separator: " / ") }
    var tags: [String] { Array((["可套用", city] + styleTags).prefix(4)) }
}

extension CommunityPostModel {
    var coverColors: [Color] {
        switch type {
        case .planTemplate:
            return [Color(red: 0.98, green: 0.90, blue: 0.82), Color(red: 0.80, green: 0.58, blue: 0.46)]
        case .note:
            return [Color(red: 0.98, green: 0.91, blue: 0.85), Color(red: 0.86, green: 0.65, blue: 0.61)]
        case .review:
            return [Color(red: 0.94, green: 0.88, blue: 0.82), Color(red: 0.72, green: 0.56, blue: 0.47)]
        case .checklist:
            return [Color(red: 0.90, green: 0.93, blue: 0.86), Color(red: 0.57, green: 0.66, blue: 0.53)]
        case .question:
            return [Color(red: 0.92, green: 0.88, blue: 0.82), Color(red: 0.65, green: 0.55, blue: 0.44)]
        }
    }
}

extension Date {
    var communityDateText: String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "zh_CN")
        formatter.dateFormat = "M月d日"
        return formatter.string(from: self)
    }
}
