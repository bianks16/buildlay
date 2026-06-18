//
//  PlannerView.swift
//  BuildLay
//
//  Screen 01 — Floor Planner (main). Top-view layout + summary + actions.
//

import SwiftUI

struct PlannerView: View {
    @EnvironmentObject private var store: AppStore
    @Environment(\.colorScheme) private var scheme

    @State private var showAddRoom = false

    var body: some View {
        NavigationView {
            ZStack {
                AppColors.appBackground(scheme).edgesIgnoringSafeArea(.all)
                content
            }
            .navigationTitle("Floor Planner")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button { showAddRoom = true } label: {
                        Image(systemName: "plus.circle.fill").foregroundColor(AppColors.primary)
                    }
                }
            }
            .sheet(isPresented: $showAddRoom) {
                AddRoomView().environmentObject(store)
            }
        }
        .navigationViewStyle(StackNavigationViewStyle())
    }

    @ViewBuilder
    private var content: some View {
        if let room = store.currentRoom {
            roomContent(room)
        } else {
            emptyState
        }
    }

    private func roomContent(_ room: Room) -> some View {
        let calc = RoomCalc(room: room)
        return ScrollView {
            VStack(spacing: 16) {
                roomPicker

                // Plan drawing
                AppCard(padding: 8) {
                    VStack(spacing: 8) {
                        RoomPlanView(calc: calc)
                            .frame(height: 250)
                        legend
                    }
                }

                // Health + summary
                healthRow(calc)

                LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)], spacing: 12) {
                    StatCard(title: "Rows", value: "\(calc.layout.rowCount)",
                             subtitle: "plank \(Int(room.plank.widthMM)) mm",
                             systemImage: "square.grid.3x1.below.line.grid.1x2", accent: AppColors.primary)
                    StatCard(title: "Packs needed", value: "\(calc.quantity.packsNeeded)",
                             subtitle: store.formatter.percent(calc.quantity.effectiveWastePercent) + " waste",
                             systemImage: "shippingbox.fill", accent: AppColors.wood)
                    StatCard(title: "Last row", value: "\(Int(calc.layout.lastRowWidthMM)) mm",
                             subtitle: calc.layout.isNarrowLastRow ? "narrow — shift" : "ok",
                             systemImage: "ruler.fill",
                             accent: calc.layout.isNarrowLastRow ? AppColors.statusWarn : AppColors.statusOK)
                    StatCard(title: "Expansion gap", value: "\(Int(calc.resolvedGapMM)) mm",
                             subtitle: calc.layout.staggerOK ? "stagger ok" : "stagger low",
                             systemImage: "arrow.left.and.right",
                             accent: AppColors.gap)
                }

                // Warnings
                ForEach(calc.warnings) { w in
                    warningBanner(for: w, room: room, calc: calc)
                }

                actions(room: room)
            }
            .padding(16)
        }
    }

    private var roomPicker: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                ForEach(store.currentProject?.rooms ?? []) { r in
                    Button {
                        store.currentRoomID = r.id
                    } label: {
                        Text(r.name)
                            .font(AppFont.caption())
                            .padding(.horizontal, 14).padding(.vertical, 8)
                            .background(r.id == store.currentRoomID ? AppColors.primary : AppColors.surface(scheme))
                            .foregroundColor(r.id == store.currentRoomID ? .white : AppColors.secondaryText(scheme))
                            .cornerRadius(20)
                            .overlay(RoundedRectangle(cornerRadius: 20)
                                        .stroke(AppColors.cardBorder(scheme), lineWidth: r.id == store.currentRoomID ? 0 : 1))
                    }
                    .buttonStyle(PlainButtonStyle())
                }
                Button { showAddRoom = true } label: {
                    Image(systemName: "plus")
                        .font(.system(size: 13, weight: .bold))
                        .padding(.horizontal, 14).padding(.vertical, 8)
                        .background(AppColors.surface(scheme))
                        .foregroundColor(AppColors.primary)
                        .cornerRadius(20)
                        .overlay(RoundedRectangle(cornerRadius: 20).stroke(AppColors.cardBorder(scheme), lineWidth: 1))
                }
                .buttonStyle(PlainButtonStyle())
            }
        }
    }

    private var legend: some View {
        HStack(spacing: 14) {
            legendItem(color: AppColors.wood, text: "Planks")
            legendItem(color: AppColors.gap, text: "Gap")
            legendItem(color: AppColors.primary, text: "Direction")
            Spacer()
        }
        .padding(.horizontal, 8).padding(.bottom, 4)
    }

    private func legendItem(color: Color, text: String) -> some View {
        HStack(spacing: 5) {
            Circle().fill(color).frame(width: 8, height: 8)
            Text(text).font(AppFont.micro()).foregroundColor(AppColors.secondaryText(scheme))
        }
    }

    private func healthRow(_ calc: RoomCalc) -> some View {
        AppCard {
            HStack(spacing: 16) {
                ZStack {
                    Circle().stroke(AppColors.cardBorder(scheme), lineWidth: 8).frame(width: 64, height: 64)
                    Circle().trim(from: 0, to: CGFloat(calc.healthScore) / 100)
                        .stroke(healthColor(calc.healthScore), style: StrokeStyle(lineWidth: 8, lineCap: .round))
                        .rotationEffect(.degrees(-90))
                        .frame(width: 64, height: 64)
                    Text("\(calc.healthScore)").font(AppFont.headline()).foregroundColor(AppColors.primaryText(scheme))
                }
                VStack(alignment: .leading, spacing: 4) {
                    Text("Layout health").font(AppFont.bodyMedium()).foregroundColor(AppColors.primaryText(scheme))
                    Text(calc.warnings.isEmpty ? "No issues — ready to lay." : "\(calc.warnings.count) item(s) to review.")
                        .font(AppFont.caption()).foregroundColor(AppColors.secondaryText(scheme))
                    Text("Floor area \(store.formatter.area(m2: calc.quantity.floorAreaM2))")
                        .font(AppFont.micro()).foregroundColor(AppColors.mutedText(scheme))
                }
                Spacer()
            }
        }
    }

    private func healthColor(_ s: Int) -> Color {
        s >= 80 ? AppColors.statusOK : (s >= 50 ? AppColors.statusWarn : AppColors.statusDefect)
    }

    @ViewBuilder
    private func warningBanner(for w: EngineWarning, room: Room, calc: RoomCalc) -> some View {
        if case .narrowLastRow = w {
            WarningBanner(warning: w, actionTitle: "Shift start") {
                var r = room
                r.firstRowOverrideMM = calc.layout.suggestedFirstRowWidthMM
                store.updateRoom(r)
            }
        } else {
            WarningBanner(warning: w)
        }
    }

    private func actions(room: Room) -> some View {
        VStack(spacing: 10) {
            HStack(spacing: 10) {
                NavigationLink(destination: RowLayoutView(roomID: room.id).environmentObject(store)) {
                    actionLabel("Row Layout", "square.grid.3x3", AppColors.primary)
                }
                NavigationLink(destination: QuantityWasteView(roomID: room.id).environmentObject(store)) {
                    actionLabel("Estimate", "shippingbox", AppColors.wood)
                }
            }
            NavigationLink(destination: RoomDetailView(roomID: room.id).environmentObject(store)) {
                actionLabel("Open Room Detail", "rectangle.stack.fill", AppColors.primary, wide: true)
            }
        }
    }

    private func actionLabel(_ title: String, _ icon: String, _ color: Color, wide: Bool = false) -> some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
            Text(title).font(AppFont.bodyMedium())
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
        .background(color.opacity(0.14))
        .foregroundColor(color)
        .cornerRadius(14)
        .overlay(RoundedRectangle(cornerRadius: 14).stroke(color.opacity(0.4), lineWidth: 1))
    }

    private var emptyState: some View {
        VStack(spacing: 18) {
            Image(systemName: "square.grid.3x3")
                .font(.system(size: 60))
                .foregroundColor(AppColors.primary.opacity(0.5))
            Text("No rooms yet").font(AppFont.title2()).foregroundColor(AppColors.primaryText(scheme))
            Text("Add a room to start planning your floating floor.")
                .font(AppFont.callout()).foregroundColor(AppColors.secondaryText(scheme))
                .multilineTextAlignment(.center)
            PrimaryButton(title: "Add Room", systemImage: "plus") { showAddRoom = true }
                .frame(maxWidth: 220)
        }
        .padding(40)
    }
}
