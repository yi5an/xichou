import SwiftUI

struct CommunityTemplateDetailView: View {
    let template: TemplatePreviewModel
    let onFork: () -> Void

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    heroCard
                    infoGrid
                    phaseList
                    assetList
                    noteList
                }
                .padding(16)
            }
            .background(detailBackground.ignoresSafeArea())
            .navigationTitle("模板详情")
#if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("关闭") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("套用") { onFork() }
                    .fontWeight(.semibold)
                }
            }
#else
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("关闭") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("套用") { onFork() }
                        .fontWeight(.semibold)
                }
            }
#endif
        }
    }

    private var heroCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: template.coverColors,
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(height: 220)
                .overlay(alignment: .bottomLeading) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text(template.title)
                            .font(.title.bold())
                            .foregroundStyle(.white)
                        Text(template.subtitle)
                            .font(.subheadline)
                            .foregroundStyle(.white.opacity(0.92))
                            .lineLimit(3)
                    }
                    .padding(18)
                }

            HStack {
                Label(template.authorName, systemImage: "person.crop.circle")
                Spacer()
                Text(template.city)
                Text("·")
                Text(template.budgetText)
            }
            .font(.caption.weight(.semibold))
            .foregroundStyle(.secondary)

            HStack(spacing: 10) {
                ForEach(template.tags, id: \.self) { tag in
                    Text(tag)
                        .font(.caption.weight(.semibold))
                        .padding(.vertical, 6)
                        .padding(.horizontal, 10)
                        .background(.white, in: Capsule())
                }
            }
        }
        .padding(16)
        .background(.white.opacity(0.9), in: RoundedRectangle(cornerRadius: 28, style: .continuous))
        .shadow(color: .black.opacity(0.05), radius: 16, x: 0, y: 8)
    }

    private var infoGrid: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
            infoCell(title: "套用人数", value: "\(template.forkCount)")
            infoCell(title: "阶段", value: "\(template.stageCount)")
            infoCell(title: "任务", value: "\(template.taskCount)")
            infoCell(title: "风格标签", value: "\(template.styleTags.count)")
        }
    }

    private func infoCell(title: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
            Text(value)
                .font(.headline.bold())
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .background(.white.opacity(0.92), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
    }

    private var phaseList: some View {
        sectionCard(title: "筹备阶段") {
            ForEach(template.generatedPhases.indices, id: \.self) { index in
                let phase = template.generatedPhases[index]
                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        Text(phase.title)
                            .font(.subheadline.bold())
                        Spacer()
                        Text("\(phase.taskCount) 项任务")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    Text(phase.summary)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                if index != template.generatedPhases.indices.last {
                    Divider()
                }
            }
        }
    }

    private var assetList: some View {
        sectionCard(title: "模板包含内容") {
            FlowRow(items: template.includedAssets)
        }
    }

    private var noteList: some View {
        sectionCard(title: "套用说明") {
            ForEach(template.notes, id: \.self) { note in
                Text("• \(note)")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
    }

    private func sectionCard<Content: View>(title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(.headline.bold())
            content()
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.white.opacity(0.92), in: RoundedRectangle(cornerRadius: 24, style: .continuous))
    }

    private var detailBackground: LinearGradient {
        LinearGradient(
            colors: [
                Color(red: 0.99, green: 0.96, blue: 0.94),
                Color(red: 0.96, green: 0.90, blue: 0.87)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
}

private struct TemplatePhaseDetail {
    let title: String
    let taskCount: Int
    let summary: String
}

private extension TemplatePreviewModel {
    var generatedPhases: [TemplatePhaseDetail] {
        [
            TemplatePhaseDetail(title: "择日定档", taskCount: max(taskCount / 6, 3), summary: "先生成候选婚期，再锁定整体倒排节奏。"),
            TemplatePhaseDetail(title: "场地与团队", taskCount: max(taskCount / 4, 6), summary: "场地、策划、摄影、主持与妆造同步推进。"),
            TemplatePhaseDetail(title: "礼服与影像", taskCount: max(taskCount / 4, 5), summary: "试纱、婚纱照和婚礼当天影像资源成套确认。"),
            TemplatePhaseDetail(title: "婚礼冲刺", taskCount: max(taskCount / 5, 4), summary: "采购补齐、流程彩排与应急物资收口。")
        ]
    }

    var includedAssets: [String] {
        ["阶段路线", "任务模板", "预算分类", "采购清单", "套用说明"]
    }

    var notes: [String] {
        [
            "套用后默认不复制实际支出、宾客名单和联系方式。",
            "模板适合作为起点，生成后仍建议按婚期和预算继续优化。",
            "生辰信息和择日结果需要在自己的计划里单独生成。"
        ]
    }
}

private struct FlowRow: View {
    let items: [String]

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            ForEach(items, id: \.self) { item in
                Text(item)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Color(red: 0.57, green: 0.33, blue: 0.31))
                    .padding(.vertical, 8)
                    .padding(.horizontal, 12)
                    .background(Color(red: 0.99, green: 0.94, blue: 0.93), in: Capsule())
            }
        }
    }
}
