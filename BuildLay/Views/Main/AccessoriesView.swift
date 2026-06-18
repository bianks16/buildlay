//
//  AccessoriesView.swift
//  BuildLay
//
//  Screen 07 — Underlay & Accessories take-off.
//

import SwiftUI

struct AccessoriesView: View {
    @EnvironmentObject private var store: AppStore
    @Environment(\.colorScheme) private var scheme
    let roomID: UUID

    var body: some View {
        ZStack {
            AppColors.appBackground(scheme).edgesIgnoringSafeArea(.all)
            if let room = store.room(id: roomID) { content(room) }
            else { Text("Room not found").foregroundColor(AppColors.secondaryText(scheme)) }
        }
        .navigationTitle("Underlay & Accessories")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func content(_ room: Room) -> some View {
        let a = AccessoryEngine.compute(for: room)
        return ScrollView {
            VStack(spacing: 16) {
                AppCard {
                    VStack(alignment: .leading, spacing: 12) {
                        SectionHeader(title: "Underlay", systemImage: "rectangle.stack")
                        accRow(icon: "rectangle.stack", title: a.underlayType.title,
                               detail: a.underlayAreaM2 > 0 ? "\(store.formatter.area(m2: a.underlayAreaM2)) incl. 5% overlap" : "Not required (glued floor)")
                        if a.needsVaporBarrier {
                            Divider().background(AppColors.dividerColor(scheme))
                            accRow(icon: "drop.fill", title: "Vapor barrier",
                                   detail: "\(store.formatter.area(m2: a.vaporBarrierAreaM2)) — \(room.subfloor.title)")
                        }
                    }
                }

                AppCard {
                    VStack(alignment: .leading, spacing: 12) {
                        SectionHeader(title: "Trim & transitions", systemImage: "ruler")
                        accRow(icon: "square.righthalf.filled", title: "Skirting / baseboard",
                               detail: String(format: "%.1f m (%d pcs @ 2.5 m)", a.skirtingLengthM, a.skirtingPieces))
                        Divider().background(AppColors.dividerColor(scheme))
                        accRow(icon: "door.left.hand.open", title: "Transition strips",
                               detail: "\(a.transitionStripCount) — from thresholds")
                        if a.clipsCount > 0 {
                            Divider().background(AppColors.dividerColor(scheme))
                            accRow(icon: "link", title: "Clips", detail: "\(a.clipsCount)")
                        }
                    }
                }

                NavigationLink(destination: TransitionsView(roomID: room.id).environmentObject(store)) {
                    HStack {
                        Image(systemName: "plus.rectangle.on.rectangle")
                        Text("Manage thresholds & transitions").font(AppFont.bodyMedium())
                        Spacer()
                        Image(systemName: "chevron.right")
                    }
                    .padding(14)
                    .background(AppColors.primary.opacity(0.12))
                    .foregroundColor(AppColors.primary)
                    .cornerRadius(14)
                }

                Text("Underlay type follows the floor: \(room.floorType.title) → \(room.floorType.rules.underlay.title).")
                    .font(AppFont.micro()).foregroundColor(AppColors.mutedText(scheme))
                    .padding(.horizontal, 4)
            }
            .padding(16)
        }
    }

    private func accRow(icon: String, title: String, detail: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon).foregroundColor(AppColors.primary).frame(width: 24)
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(AppFont.body()).foregroundColor(AppColors.primaryText(scheme))
                Text(detail).font(AppFont.micro()).foregroundColor(AppColors.secondaryText(scheme))
            }
            Spacer()
        }
    }
}
