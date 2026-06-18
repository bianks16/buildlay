//
//  WarningBanner.swift
//  BuildLay
//
//  Renders an EngineWarning with an optional fix action ("Shift start").
//

import SwiftUI

struct WarningBanner: View {
    @Environment(\.colorScheme) private var scheme
    let warning: EngineWarning
    var actionTitle: String? = nil
    var action: (() -> Void)? = nil

    private var accent: Color { warning.isCritical ? AppColors.statusDefect : AppColors.statusWarn }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .top, spacing: 10) {
                Image(systemName: warning.isCritical ? "exclamationmark.octagon.fill" : "exclamationmark.triangle.fill")
                    .foregroundColor(accent)
                    .font(.system(size: 16, weight: .bold))
                VStack(alignment: .leading, spacing: 3) {
                    Text(warning.title)
                        .font(AppFont.bodyMedium())
                        .foregroundColor(AppColors.primaryText(scheme))
                    Text(warning.message)
                        .font(AppFont.caption())
                        .foregroundColor(AppColors.secondaryText(scheme))
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 0)
            }
            if let title = actionTitle, let act = action {
                Button(action: act) {
                    HStack(spacing: 6) {
                        Image(systemName: "wand.and.stars")
                        Text(title).font(AppFont.caption())
                    }
                    .padding(.horizontal, 12).padding(.vertical, 7)
                    .background(accent)
                    .foregroundColor(.white)
                    .cornerRadius(9)
                }
                .buttonStyle(PressableStyle())
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(accent.opacity(scheme == .dark ? 0.16 : 0.10))
        .cornerRadius(14)
        .overlay(RoundedRectangle(cornerRadius: 14).stroke(accent.opacity(0.45), lineWidth: 1))
    }
}
