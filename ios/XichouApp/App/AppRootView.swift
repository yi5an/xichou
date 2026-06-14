import SwiftUI

struct AppRootView: View {
    @EnvironmentObject private var appModel: AppModel

    var body: some View {
        TabView(selection: $appModel.selectedTab) {
            NavigationStack {
                HomeView()
            }
            .tag(AppTab.home)
            .tabItem {
                Label("首页", systemImage: "sparkles.rectangle.stack")
            }

            NavigationStack {
                PlanWorkspaceView()
            }
            .tag(AppTab.plan)
            .tabItem {
                Label("计划", systemImage: "checklist")
            }

            NavigationStack {
                BudgetCenterView()
            }
            .tag(AppTab.budget)
            .tabItem {
                Label("预算", systemImage: "cart")
            }

            NavigationStack {
                CommunityHubView()
            }
            .tag(AppTab.community)
            .tabItem {
                Label("社区", systemImage: "person.3.sequence")
            }

            NavigationStack {
                ProfileView()
            }
            .tag(AppTab.profile)
            .tabItem {
                Label("我的", systemImage: "person.crop.circle")
            }
        }
        .tint(WeddingPalette.accent)
        .overlay(alignment: .top) {
            if let statusBanner = appModel.statusBanner {
                Text(statusBanner)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 10)
                    .background(appModel.statusTint)
                    .clipShape(Capsule())
                    .padding(.top, 8)
                    .transition(.move(edge: .top).combined(with: .opacity))
            }
        }
        .animation(.spring(response: 0.28, dampingFraction: 0.86), value: appModel.statusBanner)
        .overlay {
            if appModel.loadState == .loading {
                ZStack {
                    Color.black.opacity(0.12).ignoresSafeArea()
                    ProgressView("正在加载婚礼计划...")
                        .padding(20)
                        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                }
            }
        }
        .overlay {
            if case let .failed(message) = appModel.loadState {
                ZStack {
                    Color.black.opacity(0.12).ignoresSafeArea()
                    VStack(spacing: 14) {
                        Text("数据加载失败")
                            .font(.headline.weight(.semibold))
                        Text(message)
                            .font(.subheadline)
                            .foregroundStyle(WeddingPalette.muted)
                            .multilineTextAlignment(.center)
                        Button("重新加载") {
                            Task {
                                await appModel.refresh()
                            }
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(WeddingPalette.accent)
                    }
                    .padding(24)
                    .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
                    .padding(28)
                }
            }
        }
        .task {
            await appModel.bootstrapIfNeeded()
        }
        .onChange(of: appModel.statusBanner) { _, newValue in
            guard let newValue else { return }
            Task { @MainActor in
                try? await Task.sleep(for: .seconds(2))
                if appModel.statusBanner == newValue {
                    appModel.statusBanner = nil
                }
            }
        }
    }
}
