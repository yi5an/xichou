import SwiftUI

struct BudgetCenterView: View {
    @EnvironmentObject private var appModel: AppModel
    @EnvironmentObject private var store: WeddingStore
    @State private var selectedFilter: BudgetPurchaseFilter = .all
    @State private var isShowingForkSheet = false

    private var filteredPurchases: [PurchaseItemModel] {
        store.purchaseItems.filter { selectedFilter.matches($0) }
    }

    var body: some View {
        WeddingScreen("预算中心") {
            budgetHero
            filterBar
            purchaseList
            platformSection
            budgetBreakdown
        }
        .sheet(isPresented: $isShowingForkSheet) {
            BudgetForkSuggestionSheet()
                .environmentObject(appModel)
        }
    }

    private var budgetHero: some View {
        let summary = store.planSummary
        let spentRate = summary.budgetTotal > 0 ? summary.budgetSpent.decimalDouble / summary.budgetTotal.decimalDouble : 0

        return WeddingCard {
            VStack(alignment: .leading, spacing: 16) {
                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("把预算和想买的东西放在一起看")
                            .font(.title2.weight(.bold))
                            .foregroundStyle(WeddingPalette.ink)
                        Text("喜筹会把社区灵感、采购链接和预算类目连起来，避免越买越散。")
                            .font(.subheadline)
                            .foregroundStyle(WeddingPalette.muted)
                    }

                    Spacer()

                    Button {
                        isShowingForkSheet = true
                    } label: {
                        Image(systemName: "arrow.triangle.branch")
                            .font(.headline)
                            .foregroundStyle(WeddingPalette.accent)
                            .frame(width: 38, height: 38)
                            .background(WeddingPalette.accentSoft)
                            .clipShape(Circle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("套用预算方案")
                }

                VStack(alignment: .leading, spacing: 10) {
                    HStack(alignment: .firstTextBaseline) {
                        Text(summary.budgetSpentText)
                            .font(.largeTitle.weight(.bold))
                            .foregroundStyle(WeddingPalette.ink)
                        Text("/ \(summary.budgetTotal.currencyDisplay)")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(WeddingPalette.muted)
                    }

                    ProgressView(value: min(max(spentRate, 0), 1))
                        .tint(spentRate > 0.85 ? WeddingPalette.warning : WeddingPalette.accent)

                    HStack {
                        budgetMiniStat(title: "剩余预算", value: summary.budgetRemaining.currencyDisplay)
                        budgetMiniStat(title: "采购项", value: "\(store.totalPurchaseCount) 件")
                        budgetMiniStat(title: "待购买", value: "\(store.purchaseItems.filter { $0.status == .readyToBuy }.count) 件")
                    }
                }

                Button {
                    appModel.statusBanner = "正在检查预算风险和可替代采购"
                    appModel.statusTint = WeddingPalette.accent
                } label: {
                    Label("检查预算风险", systemImage: "sparkles")
                        .font(.headline.weight(.semibold))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                }
                .buttonStyle(.plain)
                .foregroundStyle(.white)
                .background(WeddingPalette.accent, in: Capsule())
            }
        }
    }

    private var filterBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                ForEach(BudgetPurchaseFilter.allCases) { filter in
                    Button {
                        selectedFilter = filter
                    } label: {
                        Text(filter.rawValue)
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(selectedFilter == filter ? Color.white : WeddingPalette.muted)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 10)
                            .background(selectedFilter == filter ? WeddingPalette.accent : WeddingPalette.surface)
                            .clipShape(Capsule())
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private var purchaseList: some View {
        WeddingCard(title: "我的采购清单", subtitle: "每个物品都可以跟预算类目、平台和计划任务绑定") {
            VStack(spacing: 12) {
                if filteredPurchases.isEmpty {
                    ContentUnavailableView("没有匹配的采购项", systemImage: "cart", description: Text("换个筛选条件看看，或者从社区计划里套用一份采购清单。"))
                        .foregroundStyle(WeddingPalette.muted)
                } else {
                    ForEach(filteredPurchases) { item in
                        purchaseRow(item)
                    }
                }
            }
        }
    }

    private var platformSection: some View {
        WeddingCard(title: "平台推荐", subtitle: "先保存候选，再决定在哪里买") {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    platformCard(name: "小红书", role: "找真实备婚经验", icon: "heart.text.square", tint: WeddingPalette.accent)
                    platformCard(name: "淘宝", role: "纸品与小物比价", icon: "shippingbox", tint: WeddingPalette.gold)
                    platformCard(name: "天猫", role: "品牌伴手礼采购", icon: "bag", tint: WeddingPalette.sage)
                    platformCard(name: "京东", role: "应急包与家电", icon: "bolt.heart", tint: WeddingPalette.warning)
                }
            }
        }
    }

    private var budgetBreakdown: some View {
        WeddingCard(title: "预算分类", subtitle: "预算类目会随着模板套用和采购状态持续更新") {
            VStack(spacing: 12) {
                ForEach(store.budgetCategories) { item in
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text(item.name)
                                .font(.headline)
                                .foregroundStyle(WeddingPalette.ink)
                            Spacer()
                            Text(item.usageText)
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(item.isOverBudget ? WeddingPalette.warning : WeddingPalette.ink)
                        }

                        ProgressView(value: item.progressValue)
                            .tint(item.isOverBudget ? WeddingPalette.warning : item.accentColor)

                        HStack {
                            Text(item.note)
                            Spacer()
                            Text("剩余 \(item.remainingAmount.currencyDisplay)")
                        }
                        .font(.caption)
                        .foregroundStyle(WeddingPalette.muted)
                    }
                    .padding(14)
                    .background(WeddingPalette.card)
                    .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                }
            }
        }
    }

    private func budgetMiniStat(title: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.caption.weight(.medium))
                .foregroundStyle(WeddingPalette.muted)
            Text(value)
                .font(.headline.weight(.bold))
                .foregroundStyle(WeddingPalette.ink)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(WeddingPalette.card)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    private func purchaseRow(_ item: PurchaseItemModel) -> some View {
        HStack(alignment: .top, spacing: 12) {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(item.statusTint.opacity(0.16))
                .frame(width: 54, height: 54)
                .overlay(
                    Image(systemName: item.categoryIcon)
                        .font(.title3)
                        .foregroundStyle(item.statusTint)
                )

            VStack(alignment: .leading, spacing: 6) {
                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(item.name)
                            .font(.headline)
                            .foregroundStyle(WeddingPalette.ink)
                        Text(item.platformHint)
                            .font(.caption)
                            .foregroundStyle(WeddingPalette.muted)
                    }

                    Spacer()

                    Text(item.totalPrice.currencyDisplay)
                        .font(.subheadline.weight(.bold))
                        .foregroundStyle(WeddingPalette.ink)
                }

                if let notes = item.notes {
                    Text(notes)
                        .font(.caption)
                        .foregroundStyle(WeddingPalette.muted)
                }

                HStack(spacing: 8) {
                    BadgeChip(title: item.statusDisplayName, tint: item.statusTint)
                    BadgeChip(title: "x\(item.quantity)", tint: WeddingPalette.sage)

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
                            Text("更新")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(.white)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 7)
                                .background(WeddingPalette.accent, in: Capsule())
                        }
                    }
                    .disabled(appModel.mutatingPurchaseIDs.contains(item.id))
                }
            }
        }
        .padding(14)
        .background(WeddingPalette.card)
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
    }

    private func platformCard(name: String, role: String, icon: String, tint: Color) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Image(systemName: icon)
                .font(.headline)
                .foregroundStyle(tint)
                .frame(width: 36, height: 36)
                .background(tint.opacity(0.14))
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))

            VStack(alignment: .leading, spacing: 4) {
                Text(name)
                    .font(.headline)
                    .foregroundStyle(WeddingPalette.ink)
                Text(role)
                    .font(.caption)
                    .foregroundStyle(WeddingPalette.muted)
                    .lineLimit(2)
            }

            Text("保存到清单")
                .font(.caption.weight(.semibold))
                .foregroundStyle(tint)
        }
        .frame(width: 132, alignment: .leading)
        .padding(14)
        .background(WeddingPalette.card)
        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
    }
}

private struct BudgetForkSuggestionSheet: View {
    @EnvironmentObject private var appModel: AppModel
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 18) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("套用模板")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(WeddingPalette.accent)
                    Text("生成预算草案，也给你一份采购路线")
                        .font(.title2.weight(.bold))
                        .foregroundStyle(WeddingPalette.ink)
                    Text("系统会参考社区里同城、同预算、同风格的新人清单，保留预算比例、采购项和避坑备注。")
                        .font(.subheadline)
                        .foregroundStyle(WeddingPalette.muted)
                }

                WeddingCard {
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Text("总预算：¥200,000")
                                .font(.headline.weight(.bold))
                            Spacer()
                            BadgeChip(title: "社区均值", tint: WeddingPalette.sage)
                        }

                        Label("场地、礼服、花艺、伴手礼会生成初始比例", systemImage: "chart.pie")
                        Label("采购清单默认不自动下单，只保存候选", systemImage: "cart.badge.plus")
                        Label("可发布预算复盘，反哺其他新人", systemImage: "person.3.sequence")
                    }
                    .font(.subheadline)
                    .foregroundStyle(WeddingPalette.ink)
                }

                Button {
                    appModel.statusBanner = "已生成预算草案"
                    appModel.statusTint = WeddingPalette.accent
                    dismiss()
                } label: {
                    Text("套用预算方案")
                        .font(.headline.weight(.semibold))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 15)
                }
                .buttonStyle(.plain)
                .foregroundStyle(.white)
                .background(WeddingPalette.accent, in: Capsule())

                Button {
                    dismiss()
                } label: {
                    Text("先看看现有清单")
                        .font(.subheadline.weight(.semibold))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                }
                .buttonStyle(.plain)
                .foregroundStyle(WeddingPalette.accent)

                Spacer()
            }
            .padding(20)
            .background(WeddingPalette.background.ignoresSafeArea())
            .navigationTitle("预算方案")
#if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
#endif
        }
    }
}

private enum BudgetPurchaseFilter: String, CaseIterable, Identifiable {
    case all = "全部"
    case ready = "待购买"
    case researching = "调研中"
    case done = "已买到"

    var id: String { rawValue }

    func matches(_ item: PurchaseItemModel) -> Bool {
        switch self {
        case .all:
            return true
        case .ready:
            return item.status == .readyToBuy || item.status == .notStarted
        case .researching:
            return item.status == .researching
        case .done:
            return item.status == .purchased || item.status == .delivered
        }
    }
}

private extension BudgetCategoryModel {
    var accentColor: Color {
        switch accentToken {
        case "sage":
            return WeddingPalette.sage
        case "amber", "gold":
            return WeddingPalette.gold
        case "rose":
            return WeddingPalette.accent
        default:
            return WeddingPalette.accentSoft
        }
    }
}

private extension PurchaseItemModel {
    var categoryIcon: String {
        switch categoryName {
        case "礼服":
            return "hanger"
        case "伴手礼", "纸品":
            return "gift"
        case "婚礼物资":
            return "cross.case"
        default:
            return "cart"
        }
    }
}

private extension Decimal {
    var decimalDouble: Double {
        NSDecimalNumber(decimal: self).doubleValue
    }

    var currencyDisplay: String {
        let number = NSDecimalNumber(decimal: self)
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "CNY"
        formatter.maximumFractionDigits = 0
        return formatter.string(from: number) ?? "¥0"
    }
}
