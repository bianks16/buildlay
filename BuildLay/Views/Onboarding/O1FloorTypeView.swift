//
//  O1FloorTypeView.swift
//  BuildLay
//
//  Onboarding 1 — Floor Type. Interactive: tap-to-burst particle selection.
//

import SwiftUI

struct O1FloorTypeView: View {
    @Environment(\.colorScheme) private var scheme
    @Binding var selection: FloorType

    @State private var burstTrigger = 0
    @State private var isVisible = true

    private let columns = [GridItem(.flexible(), spacing: 14), GridItem(.flexible(), spacing: 14)]

    var body: some View {
        VStack(spacing: 18) {
            VStack(spacing: 6) {
                Text("Floor Type")
                    .font(AppFont.title())
                    .foregroundColor(AppColors.primaryText(scheme))
                Text("Sets the gap, underlay and method rules.")
                    .font(AppFont.callout())
                    .foregroundColor(AppColors.secondaryText(scheme))
                    .multilineTextAlignment(.center)
            }
            .padding(.top, 8)

            ZStack {
                Circle()
                    .fill(AppColors.primary.opacity(0.10))
                    .frame(width: 130, height: 130)
                Image(systemName: selection.iconName)
                    .font(.system(size: 50, weight: .semibold))
                    .foregroundColor(AppColors.primary)
                    .scaleEffect(isVisible ? 1 : 0.8)
                BurstView(trigger: burstTrigger)
            }
            .frame(height: 150)

            LazyVGrid(columns: columns, spacing: 14) {
                ForEach(FloorType.allCases) { type in
                    floorCard(type)
                }
            }
            .padding(.horizontal, 22)

            Spacer(minLength: 0)
        }
        .onDisappear { isVisible = false }
    }

    private func floorCard(_ type: FloorType) -> some View {
        let isSel = type == selection
        return Button {
            withAnimation(.spring(response: 0.35, dampingFraction: 0.6)) {
                selection = type
                burstTrigger += 1
            }
        } label: {
            VStack(alignment: .leading, spacing: 8) {
                Image(systemName: type.iconName)
                    .font(.system(size: 22, weight: .semibold))
                    .foregroundColor(isSel ? .white : AppColors.primary)
                Text(type.title)
                    .font(AppFont.bodyMedium())
                    .foregroundColor(isSel ? .white : AppColors.primaryText(scheme))
                Text(type.blurb)
                    .font(AppFont.micro())
                    .foregroundColor(isSel ? Color.white.opacity(0.85) : AppColors.secondaryText(scheme))
                    .lineLimit(2)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, minHeight: 96, alignment: .topLeading)
            .padding(12)
            .background(isSel ? AppColors.primary : AppColors.surface(scheme))
            .cornerRadius(14)
            .overlay(RoundedRectangle(cornerRadius: 14)
                        .stroke(isSel ? Color.clear : AppColors.cardBorder(scheme), lineWidth: 1))
            .scaleEffect(isSel ? 1.03 : 1.0)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

/// Particle burst that re-fires whenever `trigger` changes.
struct BurstView: View {
    let trigger: Int
    @State private var animate = false

    private let count = 10

    var body: some View {
        ZStack {
            ForEach(0..<count, id: \.self) { i in
                Circle()
                    .fill(i % 2 == 0 ? AppColors.gap : AppColors.woodLight)
                    .frame(width: 8, height: 8)
                    .offset(offset(for: i))
                    .opacity(animate ? 0 : 1)
                    .scaleEffect(animate ? 0.2 : 1)
            }
        }
        .onChange(of: trigger) { _ in
            animate = false
            withAnimation(.easeOut(duration: 0.6)) { animate = true }
        }
    }

    private func offset(for i: Int) -> CGSize {
        let angle = Double(i) / Double(count) * 2 * .pi
        let r: CGFloat = animate ? 70 : 0
        return CGSize(width: cos(angle) * Double(r), height: sin(angle) * Double(r))
    }
}
