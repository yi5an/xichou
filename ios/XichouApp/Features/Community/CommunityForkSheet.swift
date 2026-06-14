import SwiftUI

struct CommunityForkSheet: View {
    let template: TemplatePreviewModel
    let onConfirm: (TemplateForkOptions) -> Void

    @EnvironmentObject private var appModel: AppModel
    @Environment(\.dismiss) private var dismiss
    @State private var keepPhases = true
    @State private var keepTasks = true
    @State private var keepBudgetCategories = true
    @State private var keepShoppingList = true

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    Text("套用到我的计划")
                        .font(.title.bold())
                    Text("保留模板结构，生成一个完全独立的新婚礼筹备计划。")
                        .foregroundStyle(.secondary)

                    summaryCard
                    optionCard
                    privacyCard
                }
                .padding(16)
            }
            .background(sheetBackground.ignoresSafeArea())
            .navigationTitle("套用模板")
#if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("取消") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("生成我的计划") {
                        onConfirm(
                            TemplateForkOptions(
                                keepPhases: keepPhases,
                                keepTasks: keepTasks,
                                keepBudgetCategories: keepBudgetCategories,
                                keepShoppingList: keepShoppingList
                            )
                        )
                        dismiss()
                    }
                    .fontWeight(.semibold)
                    .disabled(appModel.mutatingTemplateIDs.contains(template.id))
                }
            }
#else
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("生成我的计划") {
                        onConfirm(
                            TemplateForkOptions(
                                keepPhases: keepPhases,
                                keepTasks: keepTasks,
                                keepBudgetCategories: keepBudgetCategories,
                                keepShoppingList: keepShoppingList
                            )
                        )
                        dismiss()
                    }
                    .fontWeight(.semibold)
                    .disabled(appModel.mutatingTemplateIDs.contains(template.id))
                }
            }
#endif
        }
    }

    private var summaryCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(template.title)
                .font(.headline.bold())
            Text("\(template.city) · \(template.budgetRange) · \(template.styleTags.joined(separator: " / "))")
                .font(.caption)
                .foregroundStyle(.secondary)
            Text("套用后会生成独立副本，后续修改不会影响原模板。")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.white.opacity(0.92), in: RoundedRectangle(cornerRadius: 24, style: .continuous))
    }

    private var optionCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("保留内容")
                .font(.headline.bold())

            Toggle("阶段结构", isOn: $keepPhases)
            Toggle("任务模板", isOn: $keepTasks)
                .disabled(!keepPhases)
            Toggle("预算分类", isOn: $keepBudgetCategories)
            Toggle("采购清单", isOn: $keepShoppingList)
        }
        .padding(16)
        .background(.white.opacity(0.92), in: RoundedRectangle(cornerRadius: 24, style: .continuous))
        .onChange(of: keepPhases) { _, newValue in
            if !newValue {
                keepTasks = false
            }
        }
    }

    private var privacyCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("默认不复制")
                .font(.headline.bold())
            Text("生辰信息、宾客名单、实际支出、联系方式和私密笔记不会进入套用副本。")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.white.opacity(0.92), in: RoundedRectangle(cornerRadius: 24, style: .continuous))
    }

    private var sheetBackground: LinearGradient {
        LinearGradient(
            colors: [
                Color(red: 0.99, green: 0.96, blue: 0.94),
                Color(red: 0.98, green: 0.91, blue: 0.88)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
}
