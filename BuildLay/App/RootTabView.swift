//
//  RootTabView.swift
//  BuildLay
//
//  Custom 5-tab host. Each tab carries its own NavigationView.
//

import SwiftUI

struct RootTabView: View {
    @Environment(\.colorScheme) private var scheme
    @State private var tab: MainTab = .planner

    var body: some View {
        VStack(spacing: 0) {
            ZStack {
                AppColors.appBackground(scheme).edgesIgnoringSafeArea(.all)

                Group {
                    switch tab {
                    case .planner: PlannerView()
                    case .variants: LayoutVariantsView()
                    case .cost: CostEstimateView()
                    case .reports: ReportsView()
                    case .settings: SettingsView()
                    }
                }
            }
            CustomTabBar(selection: $tab)
        }
        .edgesIgnoringSafeArea(.bottom)
    }
}
