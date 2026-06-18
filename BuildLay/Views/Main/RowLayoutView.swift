//
//  RowLayoutView.swift
//  BuildLay
//
//  Screen 03 — Row Layout. First/last row width, stagger, narrow-row fix.
//

import SwiftUI

struct RowLayoutView: View {
    @EnvironmentObject private var store: AppStore
    @Environment(\.colorScheme) private var scheme
    let roomID: UUID

    var body: some View {
        ZStack {
            AppColors.appBackground(scheme).edgesIgnoringSafeArea(.all)
            if let room = store.room(id: roomID) {
                content(room)
            } else {
                Text("Room not found").foregroundColor(AppColors.secondaryText(scheme))
            }
        }
        .navigationTitle("Row Layout")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func content(_ room: Room) -> some View {
        let calc = RoomCalc(room: room)
        return ScrollView {
            VStack(spacing: 16) {
                AppCard(padding: 8) {
                    RoomPlanView(calc: calc).frame(height: 240)
                }

                // Row widths
                AppCard {
                    VStack(alignment: .leading, spacing: 14) {
                        SectionHeader(title: "Row widths", systemImage: "ruler")
                        HStack {
                            MiniStat(label: "First row", value: "\(Int(calc.layout.firstRowWidthMM)) mm", accent: AppColors.primary)
                            Divider().frame(height: 36)
                            MiniStat(label: "Rows", value: "\(calc.layout.rowCount)", accent: AppColors.wood)
                            Divider().frame(height: 36)
                            MiniStat(label: "Last row", value: "\(Int(calc.layout.lastRowWidthMM)) mm",
                                     accent: calc.layout.isNarrowLastRow ? AppColors.statusWarn : AppColors.statusOK)
                        }
                    }
                }

                // First-row shift control
                AppCard {
                    VStack(alignment: .leading, spacing: 12) {
                        SectionHeader(title: "Shift first row", systemImage: "slider.horizontal.3")
                        Text("Adjust the starting row width so the last row isn't a thin sliver.")
                            .font(AppFont.caption()).foregroundColor(AppColors.secondaryText(scheme))

                        let plankW = room.plank.widthMM
                        Slider(value: firstRowBinding(room), in: (plankW / 3)...plankW, step: 1)
                            .accentColor(AppColors.primary)
                        HStack {
                            Text("\(Int(plankW / 3)) mm").font(AppFont.micro()).foregroundColor(AppColors.mutedText(scheme))
                            Spacer()
                            Text("Start: \(Int(calc.layout.firstRowWidthMM)) mm")
                                .font(AppFont.caption()).foregroundColor(AppColors.primary)
                            Spacer()
                            Text("\(Int(plankW)) mm").font(AppFont.micro()).foregroundColor(AppColors.mutedText(scheme))
                        }

                        HStack(spacing: 10) {
                            if let suggested = calc.layout.suggestedFirstRowWidthMM {
                                WoodButton(title: "Auto-balance", systemImage: "wand.and.stars") {
                                    setFirstRow(suggested, room: room)
                                }
                            }
                            SecondaryButton(title: "Full plank", systemImage: "arrow.uturn.backward") {
                                setFirstRow(nil, room: room)
                            }
                        }
                    }
                }

                // Stagger
                AppCard {
                    VStack(alignment: .leading, spacing: 12) {
                        SectionHeader(title: "End-joint stagger", systemImage: "square.stack.3d.forward.dottedline")
                        HStack {
                            MiniStat(label: "Offset", value: "\(Int(calc.layout.staggerOffsetMM)) mm",
                                     accent: calc.layout.staggerOK ? AppColors.statusOK : AppColors.statusWarn)
                            Divider().frame(height: 36)
                            MiniStat(label: "Minimum", value: "\(Int(calc.layout.minStaggerMM)) mm", accent: AppColors.textMuted)
                            Divider().frame(height: 36)
                            MiniStat(label: "Cut end", value: "\(Int(calc.layout.lastPlankLengthMM)) mm", accent: AppColors.wood)
                        }
                        statusPill(ok: calc.layout.staggerOK,
                                   okText: "Joints staggered correctly",
                                   badText: "Stagger too small — offset adjacent rows")
                    }
                }

                ForEach(calc.layout.warnings) { w in
                    if case .narrowLastRow = w {
                        WarningBanner(warning: w, actionTitle: "Shift start") {
                            setFirstRow(calc.layout.suggestedFirstRowWidthMM, room: room)
                        }
                    } else {
                        WarningBanner(warning: w)
                    }
                }
            }
            .padding(16)
        }
    }

    private func statusPill(ok: Bool, okText: String, badText: String) -> some View {
        HStack(spacing: 8) {
            Image(systemName: ok ? "checkmark.circle.fill" : "exclamationmark.triangle.fill")
            Text(ok ? okText : badText).font(AppFont.caption())
        }
        .padding(.horizontal, 12).padding(.vertical, 8)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background((ok ? AppColors.statusOK : AppColors.statusWarn).opacity(0.14))
        .foregroundColor(ok ? AppColors.statusOK : AppColors.statusWarn)
        .cornerRadius(10)
    }

    private func firstRowBinding(_ room: Room) -> Binding<Double> {
        Binding(
            get: { room.firstRowOverrideMM ?? room.plank.widthMM },
            set: { newValue in
                var r = room
                r.firstRowOverrideMM = abs(newValue - r.plank.widthMM) < 1 ? nil : newValue
                store.updateRoom(r)
            }
        )
    }

    private func setFirstRow(_ value: Double?, room: Room) {
        var r = room
        r.firstRowOverrideMM = value
        store.updateRoom(r)
    }
}
