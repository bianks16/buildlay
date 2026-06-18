//
//  DefectNoteView.swift
//  BuildLay
//
//  Screen 12 — Defect Note. Log defects with cause and photo.
//

import SwiftUI

struct DefectNoteView: View {
    @EnvironmentObject private var store: AppStore
    @Environment(\.colorScheme) private var scheme
    let roomID: UUID

    @State private var title = ""
    @State private var cause = DefectNote.commonCauses[0]
    @State private var detail = ""
    @State private var pickedImageName: String?
    @State private var showPicker = false

    var body: some View {
        ZStack {
            AppColors.appBackground(scheme).edgesIgnoringSafeArea(.all)
            if let room = store.room(id: roomID) { content(room) }
            else { Text("Room not found").foregroundColor(AppColors.secondaryText(scheme)) }
        }
        .navigationTitle("Defect Notes")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showPicker) {
            ImagePicker { image in
                if let name = ImageStore.save(image) { pickedImageName = name }
            }
        }
    }

    private func content(_ room: Room) -> some View {
        ScrollView {
            VStack(spacing: 16) {
                AppCard {
                    VStack(alignment: .leading, spacing: 12) {
                        SectionHeader(title: "New defect", systemImage: "exclamationmark.triangle")
                        TextFieldRow(label: "What's wrong?", text: $title, placeholder: "Gap, squeak, buckling…")
                        Text("Likely cause").font(AppFont.caption()).foregroundColor(AppColors.secondaryText(scheme))
                        Picker("", selection: $cause) {
                            ForEach(DefectNote.commonCauses, id: \.self) { Text($0).tag($0) }
                        }
                        .pickerStyle(WheelPickerStyle())
                        .frame(height: 96)
                        .clipped()
                        TextFieldRow(label: "Notes", text: $detail, placeholder: "Where, how bad…")

                        if pickedImageName != nil {
                            StoredImageView(name: pickedImageName, height: 140)
                        }
                        SecondaryButton(title: pickedImageName == nil ? "Attach photo" : "Replace photo",
                                        systemImage: "camera") { showPicker = true }

                        PrimaryButton(title: "Save defect", systemImage: "checkmark",
                                      enabled: !title.trimmingCharacters(in: .whitespaces).isEmpty) {
                            save(room)
                        }
                    }
                }

                AppCard {
                    VStack(alignment: .leading, spacing: 10) {
                        SectionHeader(title: "Logged (\(room.defects.count))", systemImage: "list.bullet.clipboard")
                        if room.defects.isEmpty {
                            Text("No defects logged.").font(AppFont.caption()).foregroundColor(AppColors.mutedText(scheme))
                        } else {
                            ForEach(room.defects) { d in
                                defectRow(d, room: room)
                            }
                        }
                    }
                }
            }
            .padding(16)
        }
    }

    private func defectRow(_ d: DefectNote, room: Room) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Image(systemName: "exclamationmark.octagon.fill").foregroundColor(AppColors.statusDefect)
                Text(d.title).font(AppFont.bodyMedium()).foregroundColor(AppColors.primaryText(scheme))
                Spacer()
                Button { remove(d, room: room) } label: {
                    Image(systemName: "trash").foregroundColor(AppColors.statusDefect)
                }
            }
            Text(d.cause).font(AppFont.micro()).foregroundColor(AppColors.orange)
            if !d.detail.isEmpty {
                Text(d.detail).font(AppFont.caption()).foregroundColor(AppColors.secondaryText(scheme))
            }
            if d.imageName != nil { StoredImageView(name: d.imageName, height: 120) }
            Divider().background(AppColors.dividerColor(scheme))
        }
        .padding(.vertical, 4)
    }

    private func save(_ room: Room) {
        var r = room
        r.defects.insert(DefectNote(title: title, cause: cause, detail: detail, imageName: pickedImageName), at: 0)
        store.updateRoom(r)
        store.log(roomName: r.name, action: "Defect Logged", detail: title)
        title = ""; detail = ""; pickedImageName = nil; cause = DefectNote.commonCauses[0]
    }

    private func remove(_ d: DefectNote, room: Room) {
        ImageStore.delete(d.imageName)
        var r = room
        r.defects.removeAll { $0.id == d.id }
        store.updateRoom(r)
    }
}
