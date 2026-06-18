//
//  AddRoomView.swift
//  BuildLay
//
//  Screen 02 — Add Room. Validates and saves a new room to the store.
//

import SwiftUI

struct AddRoomView: View {
    @EnvironmentObject private var store: AppStore
    @Environment(\.colorScheme) private var scheme
    @Environment(\.presentationMode) private var presentation

    var editingRoom: Room? = nil

    @State private var name = ""
    @State private var widthMM: Double = 3200
    @State private var lengthMM: Double = 4100
    @State private var shape: RoomShape = .rectangular
    @State private var notchWidthMM: Double = 1000
    @State private var notchLengthMM: Double = 1000
    @State private var floorType: FloorType = .laminate
    @State private var direction: Direction = .towardsWindow
    @State private var subfloor: Subfloor = .concrete
    @State private var plankID: UUID = PlankPreset.default.id
    @State private var showSavedToast = false

    private var canSave: Bool { !name.trimmingCharacters(in: .whitespaces).isEmpty && widthMM > 0 && lengthMM > 0 }

    var body: some View {
        NavigationView {
            ZStack {
                AppColors.appBackground(scheme).edgesIgnoringSafeArea(.all)
                ScrollView {
                    VStack(spacing: 16) {
                        AppCard {
                            VStack(alignment: .leading, spacing: 14) {
                                SectionHeader(title: "Room", systemImage: "house")
                                TextFieldRow(label: "Name", text: $name, placeholder: "e.g. Living Room")
                                MMField(label: "Width", value: $widthMM, step: 50, range: 500...30000)
                                MMField(label: "Length", value: $lengthMM, step: 50, range: 500...30000)
                                Text("Floor area: \(store.formatter.area(m2: previewArea))")
                                    .font(AppFont.caption()).foregroundColor(AppColors.wood)
                            }
                        }

                        AppCard {
                            VStack(alignment: .leading, spacing: 14) {
                                SectionHeader(title: "Shape", systemImage: "square.on.square")
                                SegmentedPicker(options: RoomShape.allCases, selection: $shape) { $0.title }
                                if shape == .lShaped {
                                    MMField(label: "Notch width", value: $notchWidthMM, step: 50, range: 100...20000)
                                    MMField(label: "Notch length", value: $notchLengthMM, step: 50, range: 100...20000)
                                }
                            }
                        }

                        AppCard {
                            VStack(alignment: .leading, spacing: 14) {
                                SectionHeader(title: "Floor", systemImage: "square.grid.3x1.below.line.grid.1x2")
                                pickerRow(title: "Type") {
                                    Picker("", selection: $floorType) {
                                        ForEach(FloorType.allCases) { Text($0.shortTitle).tag($0) }
                                    }.pickerStyle(MenuPickerStyle())
                                }
                                pickerRow(title: "Plank") {
                                    Picker("", selection: $plankID) {
                                        ForEach(store.allPlanks) { Text("\($0.name) (\($0.dimensionText))").tag($0.id) }
                                    }.pickerStyle(MenuPickerStyle())
                                }
                                Text("Direction").font(AppFont.caption()).foregroundColor(AppColors.secondaryText(scheme))
                                SegmentedPicker(options: Direction.allCases, selection: $direction) { $0.shortTitle }
                                Text("Subfloor").font(AppFont.caption()).foregroundColor(AppColors.secondaryText(scheme))
                                SegmentedPicker(options: Subfloor.allCases, selection: $subfloor) { $0.title }
                            }
                        }

                        PrimaryButton(title: editingRoom == nil ? "Save Room" : "Update Room",
                                      systemImage: "checkmark", enabled: canSave) { save() }
                    }
                    .padding(16)
                }

                if showSavedToast { Toast(text: "Saved") }
            }
            .navigationTitle(editingRoom == nil ? "Add Room" : "Edit Room")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") { presentation.wrappedValue.dismiss() }
                        .foregroundColor(AppColors.secondaryText(scheme))
                }
            }
            .onAppear(perform: loadIfEditing)
        }
        .navigationViewStyle(StackNavigationViewStyle())
    }

    private var previewArea: Double {
        let a = (widthMM / 1000) * (lengthMM / 1000)
        guard shape == .lShaped else { return a }
        return max(a - (min(notchWidthMM, widthMM) / 1000) * (min(notchLengthMM, lengthMM) / 1000), 0.1)
    }

    private func pickerRow<Content: View>(title: String, @ViewBuilder content: () -> Content) -> some View {
        HStack {
            Text(title).font(AppFont.body()).foregroundColor(AppColors.primaryText(scheme))
            Spacer()
            content().foregroundColor(AppColors.primary)
        }
    }

    private func loadIfEditing() {
        guard let r = editingRoom else { return }
        name = r.name; widthMM = r.widthMM; lengthMM = r.lengthMM
        shape = r.shape; notchWidthMM = r.notchWidthMM; notchLengthMM = r.notchLengthMM
        floorType = r.floorType; direction = r.direction; subfloor = r.subfloor; plankID = r.plank.id
    }

    private func save() {
        let plank = store.allPlanks.first { $0.id == plankID } ?? .default
        if var r = editingRoom {
            r.name = name; r.widthMM = widthMM; r.lengthMM = lengthMM
            r.shape = shape; r.notchWidthMM = notchWidthMM; r.notchLengthMM = notchLengthMM
            r.floorType = floorType; r.direction = direction; r.subfloor = subfloor; r.plank = plank
            store.updateRoom(r)
        } else {
            let r = Room(name: name, widthMM: widthMM, lengthMM: lengthMM, shape: shape,
                         notchWidthMM: notchWidthMM, notchLengthMM: notchLengthMM,
                         floorType: floorType, direction: direction, subfloor: subfloor, plank: plank)
            store.addRoom(r)
        }
        withAnimation { showSavedToast = true }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.7) {
            presentation.wrappedValue.dismiss()
        }
    }
}

struct Toast: View {
    let text: String
    var body: some View {
        VStack {
            Spacer()
            HStack(spacing: 8) {
                Image(systemName: "checkmark.circle.fill")
                Text(text).font(AppFont.bodyMedium())
            }
            .padding(.horizontal, 20).padding(.vertical, 12)
            .background(AppColors.statusOK)
            .foregroundColor(.white)
            .cornerRadius(14)
            .padding(.bottom, 40)
        }
        .transition(.move(edge: .bottom).combined(with: .opacity))
    }
}
