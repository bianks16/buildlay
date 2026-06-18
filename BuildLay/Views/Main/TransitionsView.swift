//
//  TransitionsView.swift
//  BuildLay
//
//  Screen 10 — Threshold & Transitions. Door openings and flooring changes.
//

import SwiftUI

struct TransitionsView: View {
    @EnvironmentObject private var store: AppStore
    @Environment(\.colorScheme) private var scheme
    let roomID: UUID

    @State private var newName = ""
    @State private var newWidth: Double = 800
    @State private var newType: TransitionType = .doorway

    var body: some View {
        ZStack {
            AppColors.appBackground(scheme).edgesIgnoringSafeArea(.all)
            if let room = store.room(id: roomID) { content(room) }
            else { Text("Room not found").foregroundColor(AppColors.secondaryText(scheme)) }
        }
        .navigationTitle("Thresholds")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func content(_ room: Room) -> some View {
        ScrollView {
            VStack(spacing: 16) {
                AppCard {
                    VStack(alignment: .leading, spacing: 12) {
                        SectionHeader(title: "Add transition", systemImage: "plus.rectangle.on.rectangle")
                        TextFieldRow(label: "Name", text: $newName, placeholder: "e.g. Kitchen doorway")
                        MMField(label: "Opening width", value: $newWidth, step: 50, range: 100...3000)
                        Text("Type").font(AppFont.caption()).foregroundColor(AppColors.secondaryText(scheme))
                        SegmentedPicker(options: TransitionType.allCases, selection: $newType) { $0.title }
                        PrimaryButton(title: "Add transition", systemImage: "plus",
                                      enabled: !newName.trimmingCharacters(in: .whitespaces).isEmpty) {
                            add(room)
                        }
                    }
                }

                AppCard {
                    VStack(alignment: .leading, spacing: 10) {
                        SectionHeader(title: "Transitions (\(room.thresholds.count))", systemImage: "door.left.hand.open")
                        if room.thresholds.isEmpty {
                            Text("No transitions yet. Large areas (>8 m run) also need an expansion break.")
                                .font(AppFont.caption()).foregroundColor(AppColors.mutedText(scheme))
                        } else {
                            ForEach(room.thresholds) { t in
                                HStack {
                                    Image(systemName: "door.left.hand.open").foregroundColor(AppColors.primary).frame(width: 24)
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(t.name).font(AppFont.body()).foregroundColor(AppColors.primaryText(scheme))
                                        Text("\(t.type.title) · \(Int(t.widthMM)) mm")
                                            .font(AppFont.micro()).foregroundColor(AppColors.secondaryText(scheme))
                                    }
                                    Spacer()
                                    Button { remove(t, room: room) } label: {
                                        Image(systemName: "trash").foregroundColor(AppColors.statusDefect)
                                    }
                                }
                                .padding(.vertical, 4)
                                Divider().background(AppColors.dividerColor(scheme))
                            }
                        }
                    }
                }

                if max(room.widthMM, room.lengthMM) > 8000 {
                    AppCard {
                        HStack(spacing: 10) {
                            Image(systemName: "arrow.left.and.right").foregroundColor(AppColors.orange)
                            Text("This run exceeds 8 m — add an expansion break / T-bar to avoid buckling.")
                                .font(AppFont.caption()).foregroundColor(AppColors.secondaryText(scheme))
                        }
                    }
                }
            }
            .padding(16)
        }
    }

    private func add(_ room: Room) {
        var r = room
        r.thresholds.append(Threshold(name: newName, widthMM: newWidth, type: newType))
        store.updateRoom(r)
        newName = ""; newWidth = 800; newType = .doorway
    }

    private func remove(_ t: Threshold, room: Room) {
        var r = room
        r.thresholds.removeAll { $0.id == t.id }
        store.updateRoom(r)
    }
}
