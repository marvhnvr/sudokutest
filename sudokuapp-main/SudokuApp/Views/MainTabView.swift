import SwiftUI

/// Root bottom-tab navigation shown outside of an active game: the home screen,
/// score/time statistics, and the house-style Feedback and About tabs.
struct MainTabView: View {
    var body: some View {
        TabView {
            HomeView()
                .tabItem { Label(L10n.t("tab.home"), systemImage: "house.fill") }
            LevelsView()
                .tabItem { Label(L10n.t("tab.levels"), systemImage: "flag.checkered") }
            StatsView()
                .tabItem { Label(L10n.t("tab.stats"), systemImage: "chart.bar.fill") }
            FeedbackView()
                .tabItem { Label(L10n.t("tab.feedback"), systemImage: "bubble.left.and.bubble.right.fill") }
            AboutView()
                .tabItem { Label(L10n.t("tab.about"), systemImage: "info.circle.fill") }
        }
    }
}
