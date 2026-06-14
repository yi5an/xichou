import SwiftUI

struct AlmanacPlannerView: View {
    @EnvironmentObject private var appModel: AppModel
    @EnvironmentObject private var store: WeddingStore
    @State private var calendarMode: BirthCalendarMode = .lunar
    @State private var partnerOneBirth = "农历 1997年八月初六 申时"
    @State private var partnerTwoBirth = "农历 1995年五月廿一 巳时"
    @State private var practicalConstraints = "优先周末、上海、避开工作日和大型考试周"

    var body: some View {
        WeddingScreen("择日") {
            introSection
            birthInputSection
            recommendationSection
            noteSection
        }
    }

    private var introSection: some View {
        WeddingCard(title: "择日助手", subtitle: "结合黄历、生辰八字和现实条件，给出更能执行的婚期建议") {
            VStack(alignment: .leading, spacing: 10) {
                Label("支持公历 / 农历录入出生信息", systemImage: "calendar")
                Label("支持周末、节假日、长辈便利度等现实约束", systemImage: "slider.horizontal.3")
                Label("结果可以直接加入婚礼计划，避免讨论后信息散掉", systemImage: "arrow.triangle.merge")
            }
            .font(.subheadline)
            .foregroundStyle(WeddingPalette.ink)
        }
    }

    private var birthInputSection: some View {
        WeddingCard(title: "双方生辰与现实约束", subtitle: "传统匹配只是第一层，还要和档期、预算、亲友行程一起算") {
            VStack(alignment: .leading, spacing: 14) {
                HStack(spacing: 10) {
                    ForEach(BirthCalendarMode.allCases) { mode in
                        Button {
                            calendarMode = mode
                        } label: {
                            Text(mode.rawValue)
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(calendarMode == mode ? .white : WeddingPalette.accent)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 9)
                                .background(calendarMode == mode ? WeddingPalette.accent : WeddingPalette.accentSoft, in: Capsule())
                        }
                        .buttonStyle(.plain)
                    }
                }

                birthField(title: "新人 A", text: $partnerOneBirth)
                birthField(title: "新人 B", text: $partnerTwoBirth)

                VStack(alignment: .leading, spacing: 8) {
                    Text("现实约束")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(WeddingPalette.muted)
                    TextField("例如：优先周末、避开雨季、长辈方便到场", text: $practicalConstraints, axis: .vertical)
                        .font(.subheadline)
                        .padding(12)
                        .background(WeddingPalette.card, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                }

                Button {
                    appModel.statusBanner = "已重新计算黄历与八字候选婚期"
                    appModel.statusTint = WeddingPalette.accent
                } label: {
                    Label("重新计算候选婚期", systemImage: "sparkles")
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

    private func birthField(title: String, text: Binding<String>) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.caption.weight(.semibold))
                .foregroundStyle(WeddingPalette.muted)
            HStack(spacing: 10) {
                Image(systemName: "person.text.rectangle")
                    .foregroundStyle(WeddingPalette.accent)
                TextField("输入出生日期和时辰", text: text)
                    .font(.subheadline)
            }
            .padding(12)
            .background(WeddingPalette.card, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
    }

    private var recommendationSection: some View {
        WeddingCard(title: "候选婚期", subtitle: "传统匹配结果与现实执行条件双轨输出") {
            VStack(spacing: 14) {
                ForEach(store.almanacRecommendations) { recommendation in
                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(recommendation.dateText)
                                    .font(.headline)
                                Text(recommendation.scoreSummary)
                                    .font(.caption)
                                    .foregroundStyle(WeddingPalette.muted)
                            }
                            Spacer()
                            BadgeChip(title: recommendation.rankLabel, tint: WeddingPalette.accent)
                        }

                        Text(recommendation.explanation)
                            .font(.subheadline)
                            .foregroundStyle(WeddingPalette.muted)

                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                ForEach(recommendation.tags, id: \.self) { tag in
                                    BadgeChip(title: tag, tint: WeddingPalette.sage)
                                }
                            }
                        }

                        Button {
                            appModel.applyRecommendedWeddingDate(recommendation)
                        } label: {
                            if appModel.isUpdatingWeddingDate {
                                HStack(spacing: 10) {
                                    ProgressView()
                                        .controlSize(.small)
                                    Text("正在更新婚期")
                                        .font(.subheadline.weight(.semibold))
                                }
                                .frame(maxWidth: .infinity)
                            } else {
                                Label("应用到我的计划", systemImage: "arrow.triangle.merge")
                                    .font(.subheadline.weight(.semibold))
                                    .frame(maxWidth: .infinity)
                            }
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(WeddingPalette.accent)
                        .disabled(appModel.isUpdatingWeddingDate)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(14)
                    .background(WeddingPalette.card)
                    .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                }
            }
        }
    }

    private var noteSection: some View {
        WeddingCard(title: "结果说明", subtitle: "把传统文化建议变成可讨论、可解释、可执行的候选清单") {
            VStack(alignment: .leading, spacing: 10) {
                ForEach(store.almanacNotes, id: \.self) { note in
                    Label(note, systemImage: "info.circle")
                        .font(.subheadline)
                        .foregroundStyle(WeddingPalette.ink)
                }
            }
        }
    }
}

private enum BirthCalendarMode: String, CaseIterable, Identifiable {
    case lunar = "农历"
    case gregorian = "公历"

    var id: String { rawValue }
}
