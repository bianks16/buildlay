//
//  StatCard.swift
//  BuildLay
//
//  Compact metric tile used on Planner, Cost, Room Detail.
//

import SwiftUI

struct StatCard: View {
    @Environment(\.colorScheme) private var scheme
    let title: String
    let value: String
    var subtitle: String? = nil
    var systemImage: String
    var accent: Color = AppColors.primary

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: systemImage)
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(accent)
                Spacer()
            }
            Text(value)
                .font(AppFont.metric())
                .foregroundColor(AppColors.primaryText(scheme))
                .lineLimit(1)
                .minimumScaleFactor(0.6)
            Text(title)
                .font(AppFont.caption())
                .foregroundColor(AppColors.secondaryText(scheme))
            if let sub = subtitle {
                Text(sub)
                    .font(AppFont.micro())
                    .foregroundColor(accent)
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(AppColors.surface(scheme))
        .cornerRadius(14)
        .overlay(RoundedRectangle(cornerRadius: 14).stroke(AppColors.cardBorder(scheme), lineWidth: 1))
    }
}

struct MiniStat: View {
    @Environment(\.colorScheme) private var scheme
    let label: String
    let value: String
    var accent: Color = AppColors.primary

    var body: some View {
        VStack(spacing: 3) {
            Text(value).font(AppFont.title2()).foregroundColor(accent)
            Text(label).font(AppFont.micro()).foregroundColor(AppColors.secondaryText(scheme))
        }
        .frame(maxWidth: .infinity)
    }
}
