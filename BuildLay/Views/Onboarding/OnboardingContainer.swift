//
//  OnboardingContainer.swift
//  BuildLay
//
//  Paged onboarding. Each selection seeds the first room's defaults.
//

import SwiftUI

struct OnboardingContainer: View {
    @EnvironmentObject private var store: AppStore
    @Environment(\.colorScheme) private var scheme
    let onFinish: () -> Void

    @State private var page = 0
    @State private var floorType: FloorType = .laminate
    @State private var plank: PlankPreset = .default
    @State private var direction: Direction = .towardsWindow
    @State private var subfloor: Subfloor = .concrete

    private let pageCount = 4

    var body: some View {
        ZStack {
            AppColors.appBackground(scheme).edgesIgnoringSafeArea(.all)

            VStack(spacing: 0) {
                // Skip
                HStack {
                    Spacer()
                    Button("Skip") { seedAndFinish() }
                        .font(AppFont.bodyMedium())
                        .foregroundColor(AppColors.secondaryText(scheme))
                        .padding(.trailing, 20).padding(.top, 14)
                }

                TabView(selection: $page) {
                    O1FloorTypeView(selection: $floorType).tag(0)
                    O2PlankSizeView(selection: $plank).tag(1)
                    O3DirectionView(selection: $direction).tag(2)
                    O4SubfloorView(selection: $subfloor).tag(3)
                }
                .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))

                // Dots
                HStack(spacing: 8) {
                    ForEach(0..<pageCount, id: \.self) { i in
                        Capsule()
                            .fill(i == page ? AppColors.primary : AppColors.mutedText(scheme).opacity(0.4))
                            .frame(width: i == page ? 22 : 8, height: 8)
                            .animation(.spring(response: 0.3, dampingFraction: 0.7))
                    }
                }
                .padding(.vertical, 12)

                // Next / Start
                PrimaryButton(title: page == pageCount - 1 ? "Start Layout" : nextTitle,
                              systemImage: page == pageCount - 1 ? "checkmark" : "arrow.right") {
                    if page == pageCount - 1 {
                        seedAndFinish()
                    } else {
                        withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) { page += 1 }
                    }
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 26)
            }
        }
    }

    private var nextTitle: String {
        switch page {
        case 0: return "Set Floor"
        case 1: return "Set Plank"
        case 2: return "Set Direction"
        default: return "Next"
        }
    }

    private func seedAndFinish() {
        // Seed the first room with the chosen defaults (create one if needed).
        if let room = store.currentProject?.rooms.first {
            var r = room
            r.floorType = floorType
            r.plank = plank
            r.direction = direction
            r.subfloor = subfloor
            store.updateRoom(r)
        } else {
            let r = Room(name: "Living Room",
                         floorType: floorType, direction: direction,
                         subfloor: subfloor, plank: plank)
            store.addRoom(r)
        }
        onFinish()
    }
}
