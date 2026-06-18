//
//  O4SubfloorView.swift
//  BuildLay
//
//  Onboarding 4 — Subfloor. Interactive: long-press to "drill a core sample"
//  revealing the cross-section.
//

import SwiftUI

struct O4SubfloorView: View {
    @Environment(\.colorScheme) private var scheme
    @Binding var selection: Subfloor

    @State private var revealAmount: CGFloat = 0
    @State private var hint = true

    var body: some View {
        VStack(spacing: 18) {
            VStack(spacing: 6) {
                Text("Subfloor")
                    .font(AppFont.title())
                    .foregroundColor(AppColors.primaryText(scheme))
                Text("Press & hold to drill a core sample.")
                    .font(AppFont.callout())
                    .foregroundColor(AppColors.secondaryText(scheme))
                    .multilineTextAlignment(.center)
            }
            .padding(.top, 8)

            // Core-sample reveal
            ZStack {
                RoundedRectangle(cornerRadius: 18)
                    .fill(AppColors.surface(scheme))
                    .overlay(RoundedRectangle(cornerRadius: 18).stroke(AppColors.cardBorder(scheme), lineWidth: 1))

                // Top "floor" cover
                RoundedRectangle(cornerRadius: 14)
                    .fill(LinearGradient.woodPlank)
                    .padding(24)

                // Revealed cross-section, masked by an expanding circle
                crossSection
                    .padding(24)
                    .mask(
                        Circle()
                            .frame(width: 240 * revealAmount, height: 240 * revealAmount)
                    )

                if revealAmount < 0.1 {
                    VStack(spacing: 6) {
                        Image(systemName: "hand.tap.fill")
                            .font(.system(size: 26))
                            .foregroundColor(AppColors.onWood.opacity(hint ? 0.9 : 0.4))
                        Text("Hold").font(AppFont.caption()).foregroundColor(AppColors.onWood.opacity(0.8))
                    }
                    .animation(.easeInOut(duration: 0.8).repeatForever(autoreverses: true))
                    .onAppear { hint.toggle() }
                }
            }
            .frame(height: 220)
            .padding(.horizontal, 30)
            .onLongPressGesture(minimumDuration: 0.5, maximumDistance: 40,
                                pressing: { pressing in
                                    withAnimation(.easeOut(duration: pressing ? 0.6 : 0.3)) {
                                        revealAmount = pressing ? 1 : 0.0
                                    }
                                }, perform: {})

            // Subfloor picker
            HStack(spacing: 10) {
                ForEach(Subfloor.allCases) { sub in
                    subfloorChip(sub)
                }
            }
            .padding(.horizontal, 22)

            if selection.isUnderfloorHeating {
                Text("Tip: choose a low-tog underlay and cap the surface temperature.")
                    .font(AppFont.micro())
                    .foregroundColor(AppColors.orange)
                    .padding(.horizontal, 24)
                    .multilineTextAlignment(.center)
            }

            Spacer(minLength: 0)
        }
        .onDisappear { revealAmount = 0 }
    }

    private var crossSection: some View {
        VStack(spacing: 0) {
            layer(color: AppColors.woodLight, label: "Floor", h: 0.18)
            layer(color: AppColors.gap.opacity(0.6), label: "Underlay", h: 0.16)
            switch selection {
            case .concrete:
                layer(color: Color(hex: 0x9AA3AD), label: "Vapor barrier", h: 0.12)
                layer(color: Color(hex: 0x6B7280), label: "Concrete slab", h: 0.54)
            case .wood:
                layer(color: Color(hex: 0xB98A4E), label: "OSB / boards", h: 0.30)
                layer(color: Color(hex: 0x8C6239), label: "Joists", h: 0.36)
            case .underfloorHeating:
                layer(color: AppColors.orange.opacity(0.7), label: "Heating loops", h: 0.22)
                layer(color: Color(hex: 0x6B7280), label: "Screed", h: 0.44)
            }
        }
        .cornerRadius(12)
    }

    private func layer(color: Color, label: String, h: CGFloat) -> some View {
        GeometryReader { geo in
            ZStack {
                color
                Text(label)
                    .font(AppFont.micro())
                    .foregroundColor(.white)
                    .padding(.leading, 8)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .frame(height: 170 * h)
    }

    private func subfloorChip(_ sub: Subfloor) -> some View {
        let isSel = sub == selection
        return Button {
            withAnimation(.spring(response: 0.35, dampingFraction: 0.75)) { selection = sub }
        } label: {
            VStack(spacing: 6) {
                Image(systemName: sub.iconName)
                    .font(.system(size: 18, weight: .semibold))
                Text(sub.title).font(AppFont.micro()).lineLimit(1).minimumScaleFactor(0.7)
            }
            .frame(maxWidth: .infinity, minHeight: 64)
            .padding(8)
            .background(isSel ? AppColors.primary : AppColors.surface(scheme))
            .foregroundColor(isSel ? .white : AppColors.primaryText(scheme))
            .cornerRadius(12)
            .overlay(RoundedRectangle(cornerRadius: 12)
                        .stroke(isSel ? Color.clear : AppColors.cardBorder(scheme), lineWidth: 1))
        }
        .buttonStyle(PlainButtonStyle())
    }
}
