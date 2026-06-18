//
//  PhotoProgressView.swift
//  BuildLay
//
//  Screen 14 — Photo Progress. Capture by stage: subfloor → underlay → rows → finished.
//

import SwiftUI

struct PhotoProgressView: View {
    @EnvironmentObject private var store: AppStore
    @Environment(\.colorScheme) private var scheme
    let roomID: UUID

    @State private var stage = PhotoRef.stages[0]
    @State private var showPicker = false

    var body: some View {
        ZStack {
            AppColors.appBackground(scheme).edgesIgnoringSafeArea(.all)
            if let room = store.room(id: roomID) { content(room) }
            else { Text("Room not found").foregroundColor(AppColors.secondaryText(scheme)) }
        }
        .navigationTitle("Photo Progress")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showPicker) {
            ImagePicker { image in
                if let name = ImageStore.save(image), let room = store.room(id: roomID) {
                    var r = room
                    r.photos.insert(PhotoRef(stage: stage, imageName: name), at: 0)
                    store.updateRoom(r)
                }
            }
        }
    }

    private func content(_ room: Room) -> some View {
        ScrollView {
            VStack(spacing: 16) {
                AppCard {
                    VStack(alignment: .leading, spacing: 12) {
                        SectionHeader(title: "Add photo", systemImage: "camera.fill")
                        Text("Stage").font(AppFont.caption()).foregroundColor(AppColors.secondaryText(scheme))
                        SegmentedPicker(options: PhotoRef.stages, selection: $stage) { $0 }
                        PrimaryButton(title: "Add \(stage) photo", systemImage: "plus") { showPicker = true }
                    }
                }

                ForEach(PhotoRef.stages, id: \.self) { st in
                    let photos = room.photos.filter { $0.stage == st }
                    if !photos.isEmpty {
                        AppCard {
                            VStack(alignment: .leading, spacing: 10) {
                                HStack {
                                    stageDot(st)
                                    Text(st).font(AppFont.headline()).foregroundColor(AppColors.primaryText(scheme))
                                    Spacer()
                                    Text("\(photos.count)").font(AppFont.caption()).foregroundColor(AppColors.mutedText(scheme))
                                }
                                LazyVGrid(columns: [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)], spacing: 10) {
                                    ForEach(photos) { ph in
                                        ZStack(alignment: .topTrailing) {
                                            StoredImageView(name: ph.imageName, height: 110)
                                            Button { remove(ph, room: room) } label: {
                                                Image(systemName: "xmark.circle.fill")
                                                    .foregroundColor(.white)
                                                    .background(Circle().fill(Color.black.opacity(0.4)))
                                            }
                                            .padding(6)
                                        }
                                    }
                                }
                            }
                        }
                    }
                }

                if room.photos.isEmpty {
                    Text("No photos yet — document each stage as you go.")
                        .font(AppFont.caption()).foregroundColor(AppColors.mutedText(scheme))
                        .padding(.top, 8)
                }
            }
            .padding(16)
        }
    }

    private func stageDot(_ st: String) -> some View {
        let idx = PhotoRef.stages.firstIndex(of: st) ?? 0
        let colors = [AppColors.textMuted, AppColors.gap, AppColors.primary, AppColors.statusOK]
        return Circle().fill(colors[min(idx, colors.count - 1)]).frame(width: 10, height: 10)
    }

    private func remove(_ ph: PhotoRef, room: Room) {
        ImageStore.delete(ph.imageName)
        var r = room
        r.photos.removeAll { $0.id == ph.id }
        store.updateRoom(r)
    }
}
