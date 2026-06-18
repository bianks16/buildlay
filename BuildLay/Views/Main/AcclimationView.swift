//
//  AcclimationView.swift
//  BuildLay
//
//  Screen 09 — Acclimation & Subfloor. Acclimation clock + readiness gate.
//

import SwiftUI

struct AcclimationView: View {
    @EnvironmentObject private var store: AppStore
    @EnvironmentObject private var notifications: NotificationManager
    @Environment(\.colorScheme) private var scheme
    let roomID: UUID

    @State private var subfloorChecks: Set<String> = []

    private let requirements = [
        ("Flatness ≤ 2 mm / 2 m", "ruler"),
        ("Subfloor moisture checked", "drop"),
        ("Surface clean & primed", "paintbrush"),
        ("No active heating 48 h before/after", "thermometer.snowflake")
    ]

    var body: some View {
        ZStack {
            AppColors.appBackground(scheme).edgesIgnoringSafeArea(.all)
            if let room = store.room(id: roomID) { content(room) }
            else { Text("Room not found").foregroundColor(AppColors.secondaryText(scheme)) }
        }
        .navigationTitle("Acclimation & Subfloor")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func content(_ room: Room) -> some View {
        let status = AcclimationEngine.status(for: room)
        return ScrollView {
            VStack(spacing: 16) {
                AppCard {
                    VStack(spacing: 14) {
                        ZStack {
                            Circle().stroke(AppColors.cardBorder(scheme), lineWidth: 12).frame(width: 150, height: 150)
                            Circle().trim(from: 0, to: CGFloat(status.progress))
                                .stroke(status.isReady ? AppColors.statusOK : AppColors.wood,
                                        style: StrokeStyle(lineWidth: 12, lineCap: .round))
                                .rotationEffect(.degrees(-90))
                                .frame(width: 150, height: 150)
                            VStack(spacing: 2) {
                                Text(status.isReady ? "Ready" : "\(Int(status.progress * 100))%")
                                    .font(AppFont.title()).foregroundColor(AppColors.primaryText(scheme))
                                Text("\(status.requiredHours) h needed")
                                    .font(AppFont.micro()).foregroundColor(AppColors.secondaryText(scheme))
                            }
                        }
                        if status.hasStarted {
                            Text(status.isReady
                                 ? "Acclimation complete — you can lay the floor."
                                 : "Elapsed \(UnitFormatter.hoursText(status.elapsedHours)) · ready \(readyText(status))")
                                .font(AppFont.caption()).foregroundColor(AppColors.secondaryText(scheme))
                                .multilineTextAlignment(.center)
                        } else {
                            Text("\(room.floorType.title) should sit in the room \(status.requiredHours) h before laying.")
                                .font(AppFont.caption()).foregroundColor(AppColors.secondaryText(scheme))
                                .multilineTextAlignment(.center)
                        }

                        if status.hasStarted {
                            SecondaryButton(title: "Reset acclimation", systemImage: "arrow.uturn.backward") {
                                var r = room; r.acclimationStart = nil; store.updateRoom(r)
                            }
                        } else {
                            PrimaryButton(title: "Start acclimation now", systemImage: "play.fill") {
                                startAcclimation(room)
                            }
                        }
                    }
                }

                AppCard {
                    VStack(alignment: .leading, spacing: 12) {
                        SectionHeader(title: "Subfloor readiness", systemImage: "checklist")
                        ForEach(requirements, id: \.0) { req in
                            Button {
                                toggle(req.0)
                            } label: {
                                HStack(spacing: 12) {
                                    Image(systemName: subfloorChecks.contains(req.0) ? "checkmark.circle.fill" : "circle")
                                        .foregroundColor(subfloorChecks.contains(req.0) ? AppColors.statusOK : AppColors.mutedText(scheme))
                                    Image(systemName: req.1).foregroundColor(AppColors.primary).frame(width: 22)
                                    Text(req.0).font(AppFont.body()).foregroundColor(AppColors.primaryText(scheme))
                                    Spacer()
                                }
                            }
                            .buttonStyle(PlainButtonStyle())
                        }
                        let done = subfloorChecks.count == requirements.count
                        Text(done ? "Subfloor approved for laying." : "\(subfloorChecks.count)/\(requirements.count) checks done")
                            .font(AppFont.caption())
                            .foregroundColor(done ? AppColors.statusOK : AppColors.secondaryText(scheme))
                    }
                }

                if room.subfloor.isUnderfloorHeating && !room.floorType.rules.underfloorHeatingAllowed {
                    WarningBanner(warning: .ufhNotAllowed(floor: room.floorType))
                }
            }
            .padding(16)
        }
    }

    private func readyText(_ s: AcclimationStatus) -> String {
        guard let date = s.readyDate else { return "—" }
        let f = DateFormatter(); f.dateFormat = "MMM d, HH:mm"
        return f.string(from: date)
    }

    private func toggle(_ key: String) {
        if subfloorChecks.contains(key) { subfloorChecks.remove(key) } else { subfloorChecks.insert(key) }
    }

    private func startAcclimation(_ room: Room) {
        var r = room
        r.acclimationStart = Date()
        store.updateRoom(r)
        let status = AcclimationEngine.status(for: r)
        if let readyDate = status.readyDate {
            let reminder = Reminder(title: "Acclimation complete",
                                    body: "\(r.name): \(r.floorType.title) has acclimated. Ready to lay.",
                                    fireDate: readyDate, kind: "acclimation")
            store.addReminder(reminder)
            notifications.requestAuthorization { granted in
                if granted { notifications.schedule(reminder) }
            }
        }
        store.log(roomName: r.name, action: "Updated", detail: "Acclimation started")
    }
}
