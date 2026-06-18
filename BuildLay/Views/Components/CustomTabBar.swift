//
//  CustomTabBar.swift
//  BuildLay
//
//  Custom 5-tab bar styled to the app theme.
//

import SwiftUI

enum MainTab: Int, CaseIterable, Identifiable {
    case planner, variants, cost, reports, settings
    var id: Int { rawValue }

    var title: String {
        switch self {
        case .planner: return "Planner"
        case .variants: return "Variants"
        case .cost: return "Cost"
        case .reports: return "Reports"
        case .settings: return "Settings"
        }
    }

    var icon: String {
        switch self {
        case .planner: return "square.grid.3x3.fill"
        case .variants: return "arrow.triangle.2.circlepath"
        case .cost: return "dollarsign.circle.fill"
        case .reports: return "doc.text.fill"
        case .settings: return "gearshape.fill"
        }
    }
}

struct CustomTabBar: View {
    @Environment(\.colorScheme) private var scheme
    @Binding var selection: MainTab

    var body: some View {
        HStack(spacing: 0) {
            ForEach(MainTab.allCases) { tab in
                let isSel = tab == selection
                Button {
                    withAnimation(.spring(response: 0.35, dampingFraction: 0.75)) { selection = tab }
                } label: {
                    VStack(spacing: 4) {
                        Image(systemName: tab.icon)
                            .font(.system(size: 18, weight: .semibold))
                            .scaleEffect(isSel ? 1.12 : 1.0)
                        Text(tab.title)
                            .font(.system(size: 10, weight: isSel ? .bold : .medium))
                    }
                    .foregroundColor(isSel ? AppColors.primary : AppColors.mutedText(scheme))
                    .frame(maxWidth: .infinity)
                    .padding(.top, 10)
                    .contentShape(Rectangle())
                }
                .buttonStyle(PlainButtonStyle())
            }
        }
        .padding(.bottom, 2)
        .background(
            AppColors.surface(scheme)
                .overlay(Rectangle().frame(height: 1).foregroundColor(AppColors.dividerColor(scheme)), alignment: .top)
                .edgesIgnoringSafeArea(.bottom)
        )
    }
}
