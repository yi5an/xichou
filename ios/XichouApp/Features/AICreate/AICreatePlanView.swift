import SwiftUI

struct AICreatePlanView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var appModel: AppModel
    @State private var prompt = "例如：我们想在上海办一场 15 万左右、100 人的草坪婚礼"
    @State private var selectedInputMode: AICreateInputMode = .form
    @State private var isGenerating = false
    @State private var generatedDraft: GeneratedPlanDraft?

    var body: some View {
        WeddingScreen("创建婚礼计划") {
            heroSection
            inputModeSelector
            promptCard
            inspirationSection
            communityReferenceSection
            if let generatedDraft {
                draftPreview(generatedDraft)
            }
            generateButton
        }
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

    private var heroSection: some View {
        SectionHeader(
            eyebrow: "Planner",
            title: "告诉我们想办怎样的婚礼",
            subtitle: "一句话、一段语音，或一份文件，都可以生成第一版备婚计划。"
        )
    }

    private var inputModeSelector: some View {
        HStack(spacing: 10) {
            ForEach(AICreateInputMode.allCases) { mode in
                Button {
                    selectedInputMode = mode
                } label: {
                    Label(mode.title, systemImage: mode.icon)
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(selectedInputMode == mode ? .white : WeddingPalette.muted)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 10)
                        .background(selectedInputMode == mode ? WeddingPalette.accent : WeddingPalette.surface)
                        .clipShape(Capsule())
                }
                .buttonStyle(.plain)
            }
        }
    }

    private var promptCard: some View {
        WeddingCard(title: selectedInputMode.cardTitle, subtitle: selectedInputMode.cardSubtitle) {
            VStack(alignment: .leading, spacing: 14) {
                TextEditor(text: $prompt)
                    .font(.subheadline)
                    .foregroundStyle(WeddingPalette.ink)
                    .frame(minHeight: 138)
                    .scrollContentBackground(.hidden)
                    .padding(12)
                    .background(WeddingPalette.card)
                    .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))

                Label("生成后可以继续修改，不会直接覆盖现有计划。", systemImage: "checkmark.seal")
                    .font(.caption)
                    .foregroundStyle(WeddingPalette.muted)
            }
        }
    }

    private var inspirationSection: some View {
        WeddingCard(title: "灵感要素", subtitle: "先选几个关键词，生成时会放进计划结构里") {
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                inspirationChip("小型户外", icon: "leaf")
                inspirationChip("即时现代", icon: "camera.aperture")
                inspirationChip("长辈友好", icon: "person.2")
            }
        }
    }

    private var communityReferenceSection: some View {
        WeddingCard(title: "新人正在参考", subtitle: "先看看同预算、同城市的人怎么筹备") {
            VStack(spacing: 12) {
                referenceRow(
                    author: "新人晓棠",
                    text: "刚套用了「草坪婚礼计划」",
                    meta: "上海 · 15万 · 100人",
                    action: "查看计划"
                )
                referenceRow(
                    author: "新人阿聪",
                    text: "发布了草坪婚礼场地试踩经验",
                    meta: "收藏 136 · 评论 50",
                    action: "加入灵感"
                )
            }
        }
    }

    private var generateButton: some View {
        Button {
            handlePrimaryAction()
        } label: {
            HStack(spacing: 10) {
                if isGenerating {
                    ProgressView()
                        .controlSize(.small)
                        .tint(.white)
                }
                Text(primaryButtonTitle)
                    .font(.headline.weight(.semibold))
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 15)
        }
        .buttonStyle(.plain)
        .foregroundStyle(.white)
        .background(
            LinearGradient(
                colors: [WeddingPalette.gold, WeddingPalette.accent],
                startPoint: .leading,
                endPoint: .trailing
            )
        )
        .clipShape(Capsule())
        .shadow(color: WeddingPalette.accent.opacity(0.22), radius: 16, y: 8)
        .disabled(isGenerating)
    }

    private var primaryButtonTitle: String {
        if isGenerating { return "正在生成计划..." }
        return generatedDraft == nil ? "生成我的婚礼计划" : "应用草案到我的计划"
    }

    private func draftPreview(_ draft: GeneratedPlanDraft) -> some View {
        WeddingCard(title: "生成的计划草案", subtitle: "先预览结构，再决定是否应用到当前计划") {
            VStack(alignment: .leading, spacing: 14) {
                HStack {
                    draftMetric(title: "阶段", value: "\(draft.stageCount)")
                    draftMetric(title: "任务", value: "\(draft.taskCount)")
                    draftMetric(title: "预算", value: draft.budgetText)
                }

                VStack(alignment: .leading, spacing: 10) {
                    Text("阶段路线")
                        .font(.headline)
                        .foregroundStyle(WeddingPalette.ink)

                    ForEach(draft.stages, id: \.self) { stage in
                        Label(stage, systemImage: "checkmark.circle")
                            .font(.subheadline)
                            .foregroundStyle(WeddingPalette.ink)
                    }
                }

                VStack(alignment: .leading, spacing: 10) {
                    Text("风险提示")
                        .font(.headline)
                        .foregroundStyle(WeddingPalette.ink)

                    ForEach(draft.risks, id: \.self) { risk in
                        Label(risk, systemImage: "exclamationmark.triangle")
                            .font(.subheadline)
                            .foregroundStyle(WeddingPalette.warning)
                    }
                }
            }
        }
    }

    private func draftMetric(title: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 5) {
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

    private func handlePrimaryAction() {
        if generatedDraft != nil {
            isGenerating = true
            Task { @MainActor in
                let didCreate = await appModel.createGeneratedPlan(prompt: prompt, sourceLabel: selectedInputMode.title)
                isGenerating = false
                if didCreate {
                    dismiss()
                }
            }
            return
        }

        isGenerating = true
        appModel.statusBanner = "正在读取需求并生成计划"
        appModel.statusTint = WeddingPalette.accent

        Task { @MainActor in
            do {
                generatedDraft = try await appModel.generatePlanDraft(prompt: prompt, sourceLabel: selectedInputMode.title)
                isGenerating = false
                appModel.statusBanner = "计划草案已生成，可先预览"
                appModel.statusTint = WeddingPalette.sage
            } catch {
                isGenerating = false
                appModel.statusBanner = "生成草案失败：\(error.localizedDescription)"
                appModel.statusTint = WeddingPalette.warning
            }
        }
    }

    private func inspirationChip(_ title: String, icon: String) -> some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.headline)
                .foregroundStyle(WeddingPalette.accent)
                .frame(width: 42, height: 42)
                .background(WeddingPalette.accentSoft)
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))

            Text(title)
                .font(.caption.weight(.semibold))
                .foregroundStyle(WeddingPalette.ink)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(WeddingPalette.card)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
    }

    private func referenceRow(author: String, text: String, meta: String, action: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Circle()
                .fill(WeddingPalette.accentSoft)
                .frame(width: 34, height: 34)
                .overlay(Text(String(author.suffix(1))).font(.caption.weight(.bold)).foregroundStyle(WeddingPalette.accent))

            VStack(alignment: .leading, spacing: 4) {
                Text(author)
                    .font(.caption.weight(.bold))
                    .foregroundStyle(WeddingPalette.ink)
                Text(text)
                    .font(.subheadline)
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
                .background(WeddingPalette.accent, in: Capsule())
        }
        .padding(12)
        .background(WeddingPalette.card)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
    }
}

extension GeneratedPlanDraft {
    static func sample(modeTitle: String, prompt: String) -> GeneratedPlanDraft {
        let hasShanghai = prompt.localizedCaseInsensitiveContains("上海")
        let cityNote = hasShanghai ? "上海同城档期竞争高，场地和摄影建议优先锁定。" : "城市档期和交通条件需要在场地阶段补充确认。"
        let sourceNote: String

        switch modeTitle {
        case AICreateInputMode.form.title:
            sourceNote = "输入信息较完整，适合直接生成 5 阶段计划。"
        case AICreateInputMode.voice.title:
            sourceNote = "语音需求已整理为任务，建议后续补充预算上限。"
        case AICreateInputMode.file.title:
            sourceNote = "文件内容已抽取报价项，建议重点核对服务边界。"
        default:
            sourceNote = "需求已整理成计划草案，建议先确认预算和婚期约束。"
        }

        return GeneratedPlanDraft(
            stageCount: 5,
            taskCount: 38,
            budgetText: "约 ¥150k",
            stages: [
                "择日定档：黄历、八字、家人意见和场地档期一起筛选",
                "场地与团队：先锁场地，再定摄影、主持、化妆和策划",
                "礼服与影像：试纱、婚纱照、妆造灵感同步推进",
                "宾客与纸品：名单、请柬、座位表和长辈沟通集中处理",
                "婚礼冲刺：彩排、物料、付款和当天流程最终确认"
            ],
            risks: [sourceNote, cityNote, "采购项会先进入预算中心，不会自动下单。"]
        )
    }
}

enum AICreateInputMode: String, CaseIterable, Identifiable {
    case form
    case voice
    case file

    var id: String { rawValue }

    var title: String {
        switch self {
        case .form: return "表单输入"
        case .voice: return "语音导入"
        case .file: return "文件上传"
        }
    }

    var icon: String {
        switch self {
        case .form: return "text.alignleft"
        case .voice: return "mic.fill"
        case .file: return "doc.fill"
        }
    }

    var cardTitle: String {
        switch self {
        case .form: return "输入一段婚礼想法"
        case .voice: return "说出你们想要的婚礼"
        case .file: return "上传方案或报价单"
        }
    }

    var cardSubtitle: String {
        switch self {
        case .form: return "城市、预算、人数、风格说得越具体，计划越贴近。"
        case .voice: return "适合边聊边整理需求，后续可以自动转成任务。"
        case .file: return "支持从酒店报价、聊天纪要和婚礼方案里抽取计划。"
        }
    }
}
