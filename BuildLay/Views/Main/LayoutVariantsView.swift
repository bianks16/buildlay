//
//  LayoutVariantsView.swift
//  BuildLay
//
//  Screen 08 — Layout Variants. Compares direction × start-shift by waste & packs.
//

import SwiftUI

struct LayoutVariantsView: View {
    @EnvironmentObject private var store: AppStore
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        NavigationView {
            ZStack {
                AppColors.appBackground(scheme).edgesIgnoringSafeArea(.all)
                if let room = store.currentRoom { content(room) }
                else { emptyState }
            }
            .navigationTitle("Layout Variants")
            .navigationBarTitleDisplayMode(.inline)
        }
        .navigationViewStyle(StackNavigationViewStyle())
    }

    private func content(_ room: Room) -> some View {
        let variants = VariantEngine.buildVariants(for: room)
        return ScrollView {
            VStack(spacing: 14) {
                Text("For \(room.name) · \(room.plank.dimensionText)")
                    .font(AppFont.caption()).foregroundColor(AppColors.secondaryText(scheme))
                    .frame(maxWidth: .infinity, alignment: .leading)

                ForEach(variants) { v in
                    variantCard(v, room: room)
                }

                Text("Lower waste, fewer packs and valid stagger score best. Tap to apply.")
                    .font(AppFont.micro()).foregroundColor(AppColors.mutedText(scheme))
                    .multilineTextAlignment(.center)
                    .padding(.top, 4)
            }
            .padding(16)
        }
    }

    private func variantCard(_ v: VariantResult, room: Room) -> some View {
        let isActive = room.direction == v.direction &&
            ((v.useBalancedShift && room.firstRowOverrideMM != nil) ||
             (!v.useBalancedShift && room.firstRowOverrideMM == nil))
        return Button {
            apply(v, room: room)
        } label: {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Image(systemName: v.direction.iconName).foregroundColor(AppColors.primary)
                    Text(v.title).font(AppFont.headline()).foregroundColor(AppColors.primaryText(scheme))
                    Spacer()
                    if v.isRecommended { Chip(text: "Best", color: AppColors.statusOK) }
                    if isActive { Chip(text: "Active", color: AppColors.primary) }
                }
                HStack(spacing: 0) {
                    MiniStat(label: "Packs", value: "\(v.packsNeeded)", accent: AppColors.wood)
                    MiniStat(label: "Waste", value: store.formatter.percent(v.wastePercent), accent: AppColors.orange)
                    MiniStat(label: "Cuts", value: "\(v.totalCuts)", accent: AppColors.primary)
                    MiniStat(label: "Last row", value: "\(Int(v.lastRowWidthMM))", accent:
                                v.lastRowWidthMM < room.plank.widthMM / 3 ? AppColors.statusWarn : AppColors.statusOK)
                }
                HStack(spacing: 6) {
                    Image(systemName: v.staggerOK ? "checkmark.circle.fill" : "exclamationmark.triangle.fill")
                        .foregroundColor(v.staggerOK ? AppColors.statusOK : AppColors.statusWarn)
                        .font(.system(size: 12))
                    Text(v.staggerOK ? "Stagger ok" : "Stagger low")
                        .font(AppFont.micro()).foregroundColor(AppColors.secondaryText(scheme))
                }
            }
            .padding(16)
            .background(AppColors.surface(scheme))
            .cornerRadius(16)
            .overlay(RoundedRectangle(cornerRadius: 16)
                        .stroke(v.isRecommended ? AppColors.statusOK : AppColors.cardBorder(scheme),
                                lineWidth: v.isRecommended ? 1.5 : 1))
        }
        .buttonStyle(PressableStyle())
    }

    private func apply(_ v: VariantResult, room: Room) {
        var r = room
        r.direction = v.direction
        if v.useBalancedShift {
            let base = LayoutEngine.compute(LayoutEngine.input(for: { var t = r; t.firstRowOverrideMM = nil; return t }(),
                                                               gapMM: GapEngine.resolvedGap(for: r), overrideFirstRow: false))
            r.firstRowOverrideMM = base.suggestedFirstRowWidthMM
        } else {
            r.firstRowOverrideMM = nil
        }
        store.updateRoom(r)
        store.log(roomName: r.name, action: "Updated", detail: "Variant: \(v.title)")
    }

    private var emptyState: some View {
        VStack(spacing: 12) {
            Image(systemName: "arrow.triangle.2.circlepath").font(.system(size: 50)).foregroundColor(AppColors.primary.opacity(0.5))
            Text("Add a room first").font(AppFont.title2()).foregroundColor(AppColors.primaryText(scheme))
            Text("Variants compare directions and start-shifts for the selected room.")
                .font(AppFont.callout()).foregroundColor(AppColors.secondaryText(scheme)).multilineTextAlignment(.center)
        }.padding(40)
    }
}
