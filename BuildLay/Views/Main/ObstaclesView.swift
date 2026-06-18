//
//  ObstaclesView.swift
//  BuildLay
//
//  Screen 05 — Obstacles & Pipes. Tap the plan to drop a marker.
//

import SwiftUI

struct ObstaclesView: View {
    @EnvironmentObject private var store: AppStore
    @Environment(\.colorScheme) private var scheme
    let roomID: UUID

    @State private var pendingType: ObstacleType = .pipe
    @State private var pendingSize: Double = 50

    var body: some View {
        ZStack {
            AppColors.appBackground(scheme).edgesIgnoringSafeArea(.all)
            if let room = store.room(id: roomID) { content(room) }
            else { Text("Room not found").foregroundColor(AppColors.secondaryText(scheme)) }
        }
        .navigationTitle("Obstacles & Pipes")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func content(_ room: Room) -> some View {
        let calc = RoomCalc(room: room)
        return ScrollView {
            VStack(spacing: 16) {
                AppCard(padding: 8) {
                    GeometryReader { geo in
                        let fit = GeometryMath.fitRect(roomWidthMM: room.widthMM, roomLengthMM: room.lengthMM,
                                                       into: geo.size, padding: 18)
                        ZStack {
                            RoomPlanView(calc: calc, showArrow: false)
                            Color.clear.contentShape(Rectangle())
                                .gesture(
                                    DragGesture(minimumDistance: 0).onEnded { value in
                                        addObstacle(at: value.location, in: fit.rect, room: room)
                                    }
                                )
                        }
                    }
                    .frame(height: 240)
                }

                Text("Tap the plan to place a \(pendingType.title.lowercased()).")
                    .font(AppFont.caption()).foregroundColor(AppColors.secondaryText(scheme))

                AppCard {
                    VStack(alignment: .leading, spacing: 12) {
                        SectionHeader(title: "New marker", systemImage: "plus.viewfinder")
                        SegmentedPicker(options: ObstacleType.allCases, selection: $pendingType) { $0.title }
                        MMField(label: "Diameter / size", value: $pendingSize, step: 10, range: 10...1000)
                    }
                }

                AppCard {
                    VStack(alignment: .leading, spacing: 10) {
                        SectionHeader(title: "Placed (\(room.obstacles.count))", systemImage: "list.bullet")
                        if room.obstacles.isEmpty {
                            Text("No obstacles yet.").font(AppFont.caption()).foregroundColor(AppColors.mutedText(scheme))
                        } else {
                            ForEach(room.obstacles) { ob in
                                HStack {
                                    Image(systemName: ob.type.iconName).foregroundColor(AppColors.orange).frame(width: 24)
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(ob.type.title).font(AppFont.body()).foregroundColor(AppColors.primaryText(scheme))
                                        Text("\(Int(ob.sizeMM)) mm · gap \(Int(calc.gap.pipeGapMM)) mm")
                                            .font(AppFont.micro()).foregroundColor(AppColors.secondaryText(scheme))
                                    }
                                    Spacer()
                                    Button {
                                        removeObstacle(ob, room: room)
                                    } label: {
                                        Image(systemName: "trash").foregroundColor(AppColors.statusDefect)
                                    }
                                }
                                .padding(.vertical, 4)
                                Divider().background(AppColors.dividerColor(scheme))
                            }
                        }
                    }
                }
            }
            .padding(16)
        }
    }

    private func addObstacle(at point: CGPoint, in rect: CGRect, room: Room) {
        guard rect.width > 0, rect.height > 0 else { return }
        let nx = min(max((point.x - rect.minX) / rect.width, 0), 1)
        let ny = min(max((point.y - rect.minY) / rect.height, 0), 1)
        var r = room
        r.obstacles.append(Obstacle(type: pendingType, posX: Double(nx), posY: Double(ny), sizeMM: pendingSize))
        store.updateRoom(r)
    }

    private func removeObstacle(_ ob: Obstacle, room: Room) {
        var r = room
        r.obstacles.removeAll { $0.id == ob.id }
        store.updateRoom(r)
    }
}
