//
//  QuantityWasteView.swift
//  BuildLay
//
//  Screen 06 — Quantity & Waste. Area → waste → packs, with offcut reuse.
//

import SwiftUI

struct QuantityWasteView: View {
    @EnvironmentObject private var store: AppStore
    @Environment(\.colorScheme) private var scheme
    let roomID: UUID

    var body: some View {
        ZStack {
            AppColors.appBackground(scheme).edgesIgnoringSafeArea(.all)
            if let room = store.room(id: roomID) { content(room) }
            else { Text("Room not found").foregroundColor(AppColors.secondaryText(scheme)) }
        }
        .navigationTitle("Quantity & Waste")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func content(_ room: Room) -> some View {
        let q = QuantityEngine.compute(for: room)
        return ScrollView {
            VStack(spacing: 16) {
                // Big pack count
                AppCard {
                    VStack(spacing: 8) {
                        Text("\(q.packsNeeded)")
                            .font(AppFont.metricLarge())
                            .foregroundColor(AppColors.wood)
                        Text("packs of \(room.plank.name)")
                            .font(AppFont.callout()).foregroundColor(AppColors.secondaryText(scheme))
                        Text("\(store.formatter.area(m2: q.packsAreaM2)) coverage · \(store.formatter.area(m2: q.surplusM2)) surplus (\(store.formatter.percent(q.surplusPercent)))")
                            .font(AppFont.micro()).foregroundColor(AppColors.mutedText(scheme))
                            .multilineTextAlignment(.center)
                    }
                    .frame(maxWidth: .infinity)
                }

                AppCard {
                    VStack(alignment: .leading, spacing: 12) {
                        SectionHeader(title: "Breakdown", systemImage: "function")
                        breakdownRow("Floor area", store.formatter.area(m2: q.floorAreaM2))
                        breakdownRow("Direction", room.direction.title + (room.direction == .diagonal ? " (×\(String(format: "%.2f", q.layoutCoefficient)))" : ""))
                        breakdownRow("Base waste", store.formatter.percent(q.baseWastePercent))
                        breakdownRow("Effective waste", store.formatter.percent(q.effectiveWastePercent))
                        breakdownRow("Area incl. waste", store.formatter.area(m2: q.areaWithWasteM2))
                        breakdownRow("Pack coverage", store.formatter.area(m2: q.areaPerPackM2))
                    }
                }

                AppCard {
                    VStack(alignment: .leading, spacing: 10) {
                        Toggle(isOn: reuseBinding(room)) {
                            VStack(alignment: .leading, spacing: 3) {
                                Text("Reuse offcuts").font(AppFont.bodyMedium()).foregroundColor(AppColors.primaryText(scheme))
                                Text("Start each new row with the previous row's cut piece (~2% less waste).")
                                    .font(AppFont.micro()).foregroundColor(AppColors.secondaryText(scheme))
                            }
                        }
                        .toggleStyle(SwitchToggleStyle(tint: AppColors.primary))
                    }
                }

                ForEach(q.warnings) { WarningBanner(warning: $0) }
            }
            .padding(16)
        }
    }

    private func breakdownRow(_ label: String, _ value: String) -> some View {
        HStack {
            Text(label).font(AppFont.body()).foregroundColor(AppColors.secondaryText(scheme))
            Spacer()
            Text(value).font(AppFont.bodyMedium()).foregroundColor(AppColors.primaryText(scheme))
        }
    }

    private func reuseBinding(_ room: Room) -> Binding<Bool> {
        Binding(
            get: { room.offcutReuseEnabled },
            set: { var r = room; r.offcutReuseEnabled = $0; store.updateRoom(r) }
        )
    }
}
