import SwiftUI

struct ProfileView: View {
    @EnvironmentObject private var appModel: AppModel
    @EnvironmentObject private var store: WeddingStore

    var body: some View {
        WeddingScreen("我的") {
            profileHeader
            quickStats
            privacyCard
            dataManagementCard
            forkRecordCard
        }
    }

    private var profileHeader: some View {
        WeddingCard {
            HStack(spacing: 14) {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [WeddingPalette.accentSoft, WeddingPalette.gold.opacity(0.45)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 64, height: 64)
                    .overlay(Text("喜").font(.title2.weight(.bold)).foregroundStyle(WeddingPalette.accent))

                VStack(alignment: .leading, spacing: 6) {
                    Text("林初 & 周叙")
                        .font(.title3.weight(.bold))
                        .foregroundStyle(WeddingPalette.ink)
                    Text("\(store.planSummary.city) · \(store.planSummary.theme)")
                        .font(.subheadline)
                        .foregroundStyle(WeddingPalette.muted)
                }

                Spacer()

                Button("编辑") {}
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 9)
                    .background(WeddingPalette.accent, in: Capsule())
            }
        }
    }

    private var quickStats: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
            MetricTile(title: "当前计划", value: store.planSummary.progressText, footnote: store.planSummary.taskProgressNote)
            MetricTile(title: "收藏灵感", value: "\(store.communityPosts.reduce(0) { $0 + $1.saveCount })", footnote: "帖子、模板和采购灵感")
            MetricTile(title: "套用记录", value: "\(store.templatePreviews.count)", footnote: "可继续调整为自己的版本")
            MetricTile(title: "数据模式", value: appModel.dataSourceSummary, footnote: "当前应用只展示真实接口数据")
        }
    }

    private var privacyCard: some View {
        WeddingCard(title: "隐私与分享", subtitle: "分享计划时默认保护敏感信息") {
            VStack(alignment: .leading, spacing: 10) {
                Label("生辰八字、宾客名单、支出明细不会被套用复制", systemImage: "lock.shield")
                Label("公开内容前可以选择私密记录、协作分享或发布到社区", systemImage: "person.2")
                Label("社区互动会优先围绕计划、经验和同城讨论展开", systemImage: "bubble.left.and.bubble.right")
            }
            .font(.subheadline)
            .foregroundStyle(WeddingPalette.ink)
        }
    }

    private var dataManagementCard: some View {
        WeddingCard(title: "本地缓存管理", subtitle: "用于清理设备上的缓存快照，不再恢复样例数据") {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    VStack(alignment: .leading, spacing: 5) {
                        Text(appModel.dataSourceSummary)
                            .font(.headline)
                            .foregroundStyle(WeddingPalette.ink)
                        Text("已加载的数据会短暂保存在设备本地，方便重新打开时恢复界面。")
                            .font(.caption)
                            .foregroundStyle(WeddingPalette.muted)
                    }

                    Spacer()

                    BadgeChip(title: "自动保存", tint: WeddingPalette.sage)
                }

                Button {
                    appModel.resetLocalProgress()
                } label: {
                    Label("清除本地缓存", systemImage: "trash")
                        .font(.subheadline.weight(.semibold))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                }
                .buttonStyle(.plain)
                .foregroundStyle(WeddingPalette.accent)
                .background(WeddingPalette.accentSoft, in: Capsule())
            }
        }
    }

    private var forkRecordCard: some View {
        WeddingCard(title: "我的套用与收藏", subtitle: "从别人的经验里，沉淀适合你们的方案") {
            VStack(spacing: 12) {
                ForEach(store.templatePreviews.prefix(2)) { template in
                    HStack(spacing: 12) {
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .fill(LinearGradient(colors: template.coverColors, startPoint: .topLeading, endPoint: .bottomTrailing))
                            .frame(width: 56, height: 56)

                        VStack(alignment: .leading, spacing: 4) {
                            Text(template.title)
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(WeddingPalette.ink)
                            Text("\(template.city) · \(template.budgetRange) · \(template.forkCount) 人套用")
                                .font(.caption)
                                .foregroundStyle(WeddingPalette.muted)
                        }

                        Spacer()
                    }
                    .padding(12)
                    .background(WeddingPalette.card)
                    .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                }
            }
        }
    }
}
