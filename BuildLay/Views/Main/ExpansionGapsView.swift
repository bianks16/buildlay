//
//  ExpansionGapsView.swift
//  BuildLay
//
//  Screen 04 — Expansion Gaps. Perimeter, pipe and threshold gaps on the contour.
//

import SwiftUI

struct ExpansionGapsView: View {
    @EnvironmentObject private var store: AppStore
    @Environment(\.colorScheme) private var scheme
    let roomID: UUID

    var body: some View {
        ZStack {
            AppColors.appBackground(scheme).edgesIgnoringSafeArea(.all)
            if let room = store.room(id: roomID) { content(room) }
            else { Text("Room not found").foregroundColor(AppColors.secondaryText(scheme)) }
        }
        .navigationTitle("Expansion Gaps")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func content(_ room: Room) -> some View {
        let calc = RoomCalc(room: room)
        let gap = calc.gap
        return ScrollView {
            VStack(spacing: 16) {
                AppCard(padding: 8) {
                    RoomPlanView(calc: calc, showArrow: false, showJoints: false).frame(height: 220)
                }

                AppCard {
                    VStack(alignment: .leading, spacing: 12) {
                        SectionHeader(title: "Perimeter gap", systemImage: "arrow.left.and.right.square")
                        Text("\(room.floorType.title) needs \(Int(gap.minGapMM))–\(Int(gap.maxGapMM)) mm. Recommended for this room: \(Int(gap.suggestedGapMM)) mm.")
                            .font(AppFont.caption()).foregroundColor(AppColors.secondaryText(scheme))

                        Slider(value: gapBinding(room), in: 3...30, step: 1)
                            .accentColor(AppColors.gap)
                        HStack {
                            Text("3 mm").font(AppFont.micro()).foregroundColor(AppColors.mutedText(scheme))
                            Spacer()
                            Text("\(Int(gap.perimeterGapMM)) mm")
                                .font(AppFont.title2()).foregroundColor(AppColors.gap)
                            Spacer()
                            Text("30 mm").font(AppFont.micro()).foregroundColor(AppColors.mutedText(scheme))
                        }
                        SecondaryButton(title: "Use recommended (\(Int(gap.suggestedGapMM)) mm)", systemImage: "checkmark") {
                            var r = room; r.gapOverrideMM = nil; store.updateRoom(r)
                        }
                    }
                }

                AppCard {
                    VStack(alignment: .leading, spacing: 12) {
                        SectionHeader(title: "Gaps everywhere", systemImage: "scope")
                        gapRow(icon: "rectangle.dashed", label: "Around perimeter", value: gap.perimeterGapMM)
                        Divider().background(AppColors.dividerColor(scheme))
                        gapRow(icon: "pipe.and.drop", label: "Around pipes", value: gap.pipeGapMM)
                        Divider().background(AppColors.dividerColor(scheme))
                        gapRow(icon: "door.left.hand.open", label: "At thresholds / door frames", value: gap.thresholdGapMM)
                        Divider().background(AppColors.dividerColor(scheme))
                        gapRow(icon: "ruler", label: "Perimeter run", value: nil,
                               text: String(format: "%.1f m", gap.perimeterRunMeters))
                    }
                }

                ForEach(gap.warnings) { WarningBanner(warning: $0) }
            }
            .padding(16)
        }
    }

    private func gapRow(icon: String, label: String, value: Double?, text: String? = nil) -> some View {
        HStack {
            Image(systemName: icon).foregroundColor(AppColors.gap).frame(width: 24)
            Text(label).font(AppFont.body()).foregroundColor(AppColors.primaryText(scheme))
            Spacer()
            Text(text ?? "\(Int(value ?? 0)) mm").font(AppFont.bodyMedium()).foregroundColor(AppColors.primaryText(scheme))
        }
    }

    private func gapBinding(_ room: Room) -> Binding<Double> {
        Binding(
            get: { GapEngine.resolvedGap(for: room) },
            set: { var r = room; r.gapOverrideMM = $0; store.updateRoom(r) }
        )
    }
}
