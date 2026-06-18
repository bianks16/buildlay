//
//  RoomDetailView.swift
//  BuildLay
//
//  Screen 13 — Room Detail hub. Summary + links to every planning screen.
//

import SwiftUI

struct RoomDetailView: View {
    @EnvironmentObject private var store: AppStore
    @Environment(\.colorScheme) private var scheme
    @Environment(\.presentationMode) private var presentation
    let roomID: UUID

    @State private var showEdit = false
    @State private var showDeleteAlert = false

    var body: some View {
        ZStack {
            AppColors.appBackground(scheme).edgesIgnoringSafeArea(.all)
            if let room = store.room(id: roomID) { content(room) }
            else { Text("Room not found").foregroundColor(AppColors.secondaryText(scheme)) }
        }
        .navigationTitle(store.room(id: roomID)?.name ?? "Room")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button { showEdit = true } label: { Image(systemName: "square.and.pencil").foregroundColor(AppColors.primary) }
            }
        }
        .sheet(isPresented: $showEdit) {
            AddRoomView(editingRoom: store.room(id: roomID)).environmentObject(store)
        }
        .alert(isPresented: $showDeleteAlert) {
            Alert(title: Text("Delete room?"),
                  message: Text("This removes the room and its layout. This can't be undone."),
                  primaryButton: .destructive(Text("Delete")) {
                    store.deleteRoom(id: roomID)
                    presentation.wrappedValue.dismiss()
                  },
                  secondaryButton: .cancel())
        }
    }

    private func content(_ room: Room) -> some View {
        let calc = RoomCalc(room: room)
        return ScrollView {
            VStack(spacing: 16) {
                AppCard(padding: 8) {
                    RoomPlanView(calc: calc).frame(height: 210)
                }

                statusCard(room)

                // Quick stats
                LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)], spacing: 12) {
                    StatCard(title: "Area", value: store.formatter.area(m2: calc.quantity.floorAreaM2), systemImage: "square.dashed", accent: AppColors.primary)
                    StatCard(title: "Packs", value: "\(calc.quantity.packsNeeded)", systemImage: "shippingbox.fill", accent: AppColors.wood)
                    StatCard(title: "Rows", value: "\(calc.layout.rowCount)", systemImage: "square.grid.3x1.below.line.grid.1x2", accent: AppColors.primary)
                    StatCard(title: "Health", value: "\(calc.healthScore)", systemImage: "heart.fill",
                             accent: calc.healthScore >= 80 ? AppColors.statusOK : AppColors.statusWarn)
                }

                // Hub links
                AppCard {
                    VStack(spacing: 0) {
                        hubLink("Row Layout", "square.grid.3x3", AnyView(RowLayoutView(roomID: roomID).environmentObject(store)))
                        divider
                        hubLink("Expansion Gaps", "arrow.left.and.right.square", AnyView(ExpansionGapsView(roomID: roomID).environmentObject(store)))
                        divider
                        hubLink("Obstacles & Pipes", "pipe.and.drop", AnyView(ObstaclesView(roomID: roomID).environmentObject(store)))
                        divider
                        hubLink("Quantity & Waste", "shippingbox", AnyView(QuantityWasteView(roomID: roomID).environmentObject(store)))
                        divider
                        hubLink("Underlay & Accessories", "rectangle.stack", AnyView(AccessoriesView(roomID: roomID).environmentObject(store)))
                        divider
                        hubLink("Acclimation & Subfloor", "clock", AnyView(AcclimationView(roomID: roomID).environmentObject(store)))
                        divider
                        hubLink("Thresholds", "door.left.hand.open", AnyView(TransitionsView(roomID: roomID).environmentObject(store)))
                        divider
                        hubLink("Defect Notes", "exclamationmark.triangle", AnyView(DefectNoteView(roomID: roomID).environmentObject(store)))
                        divider
                        hubLink("Photo Progress", "camera", AnyView(PhotoProgressView(roomID: roomID).environmentObject(store)))
                    }
                }

                Button { showDeleteAlert = true } label: {
                    HStack { Image(systemName: "trash"); Text("Delete room").font(AppFont.bodyMedium()) }
                        .frame(maxWidth: .infinity).padding(.vertical, 13)
                        .background(AppColors.statusDefect.opacity(0.12))
                        .foregroundColor(AppColors.statusDefect)
                        .cornerRadius(14)
                }
            }
            .padding(16)
        }
    }

    private func statusCard(_ room: Room) -> some View {
        AppCard {
            VStack(alignment: .leading, spacing: 10) {
                SectionHeader(title: "Status", systemImage: "flag")
                SegmentedPicker(options: RoomStatus.allCases,
                                selection: Binding(get: { room.status },
                                                   set: { store.setStatus($0, for: room.id) })) { $0.title }
            }
        }
    }

    private var divider: some View { Divider().background(AppColors.dividerColor(scheme)) }

    private func hubLink(_ title: String, _ icon: String, _ dest: AnyView) -> some View {
        NavigationLink(destination: dest) {
            HStack(spacing: 12) {
                Image(systemName: icon).foregroundColor(AppColors.primary).frame(width: 26)
                Text(title).font(AppFont.body()).foregroundColor(AppColors.primaryText(scheme))
                Spacer()
                Image(systemName: "chevron.right").font(.system(size: 13)).foregroundColor(AppColors.mutedText(scheme))
            }
            .padding(.vertical, 13)
        }
        .buttonStyle(PlainButtonStyle())
    }
}
