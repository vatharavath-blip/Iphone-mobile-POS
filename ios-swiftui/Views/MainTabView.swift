import SwiftUI

struct MainTabView: View {
    @State private var selectedTab = 0

    init() {
        // Customize UITabBar appearance for Dark Gold Design System
        let appearance = UITabBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = UIColor(AppColors.bgSurface)
        
        appearance.stackedLayoutAppearance.selected.iconColor = UIColor(AppColors.accentGold)
        appearance.stackedLayoutAppearance.selected.titleTextAttributes = [.foregroundColor: UIColor(AppColors.accentGold)]
        
        appearance.stackedLayoutAppearance.unselected.iconColor = UIColor.gray
        appearance.stackedLayoutAppearance.unselected.titleTextAttributes = [.foregroundColor: UIColor.gray]

        UITabBar.appearance().standardAppearance = appearance
        UITabBar.appearance().scrollEdgeAppearance = appearance
    }

    var body: some View {
        TabView(selection: $selectedTab) {
            TablesView()
                .tabItem {
                    Label("គ្រប់គ្រងតុ", systemImage: "square.grid.2x2.fill")
                }
                .tag(0)

            MenuView()
                .tabItem {
                    Label("គ្រប់គ្រងម្ហូប", systemImage: "fork.knife")
                }
                .tag(1)

            ReportsView()
                .tabItem {
                    Label("របាយការណ៍", systemImage: "chart.bar.doc.horizontal.fill")
                }
                .tag(2)
        }
        .accentColor(AppColors.accentGold)
    }
}
