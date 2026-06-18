//
//  O3DirectionView.swift
//  BuildLay
//
//  Onboarding 3 — Direction. Interactive: gyroscope parallax on the preview
//  (drag fallback on the simulator).
//

import SwiftUI

struct O3DirectionView: View {
    @Environment(\.colorScheme) private var scheme
    @Binding var selection: Direction
    @StateObject private var motion = MotionManager()

    @State private var dragOffset: CGSize = .zero

    var body: some View {
        VStack(spacing: 18) {
            VStack(spacing: 6) {
                Text("Direction")
                    .font(AppFont.title())
                    .foregroundColor(AppColors.primaryText(scheme))
                Text("Tilt your phone to preview — pick the run.")
                    .font(AppFont.callout())
                    .foregroundColor(AppColors.secondaryText(scheme))
                    .multilineTextAlignment(.center)
            }
            .padding(.top, 8)

            // Parallax preview
            ZStack {
                RoundedRectangle(cornerRadius: 18)
                    .fill(AppColors.roomFloor(scheme))
                    .overlay(RoundedRectangle(cornerRadius: 18).stroke(AppColors.cardBorder(scheme), lineWidth: 1))

                // Back layer (gap dashes)
                RoundedRectangle(cornerRadius: 12)
                    .strokeBorder(style: StrokeStyle(lineWidth: 1.5, dash: [6, 4]))
                    .foregroundColor(AppColors.gap)
                    .padding(26)
                    .offset(parallax(depth: 6))

                // Mid layer (planks)
                previewPlanks
                    .offset(parallax(depth: 14))

                // Front layer (arrow)
                ArrowShape()
                    .stroke(AppColors.primary, style: StrokeStyle(lineWidth: 3.5, lineCap: .round, lineJoin: .round))
                    .frame(width: 26, height: 42)
                    .rotationEffect(.degrees(arrowAngle))
                    .offset(parallax(depth: 22))
            }
            .frame(height: 220)
            .padding(.horizontal, 30)
            .contentShape(Rectangle())
            .gesture(
                DragGesture()
                    .onChanged { dragOffset = $0.translation }
                    .onEnded { _ in withAnimation(.spring()) { dragOffset = .zero } }
            )

            // Direction picker
            VStack(spacing: 10) {
                ForEach(Direction.allCases) { dir in
                    directionRow(dir)
                }
            }
            .padding(.horizontal, 22)

            Spacer(minLength: 0)
        }
        .onAppear { motion.start() }
        .onDisappear { motion.stop(); dragOffset = .zero }
    }

    private var previewPlanks: some View {
        let horizontal = selection == .alongLongWall
        return Group {
            if selection == .diagonal {
                plankGrid(horizontal: false).rotationEffect(.degrees(45))
            } else {
                plankGrid(horizontal: horizontal)
            }
        }
        .padding(34)
    }

    private func plankGrid(horizontal: Bool) -> some View {
        let stack = VStack(spacing: 6) {
            ForEach(0..<6, id: \.self) { _ in
                RoundedRectangle(cornerRadius: 3)
                    .fill(LinearGradient.woodPlank)
                    .frame(height: 14)
            }
        }
        return Group {
            if horizontal {
                stack.rotationEffect(.degrees(90))
            } else {
                stack
            }
        }
    }

    private var arrowAngle: Double {
        switch selection {
        case .towardsWindow: return 0
        case .alongLongWall: return 90
        case .diagonal: return 45
        }
    }

    private func directionRow(_ dir: Direction) -> some View {
        let isSel = dir == selection
        return Button {
            withAnimation(.spring(response: 0.35, dampingFraction: 0.75)) { selection = dir }
        } label: {
            HStack(spacing: 12) {
                Image(systemName: dir.iconName)
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(isSel ? .white : AppColors.primary)
                    .frame(width: 26)
                VStack(alignment: .leading, spacing: 2) {
                    Text(dir.title).font(AppFont.bodyMedium())
                        .foregroundColor(isSel ? .white : AppColors.primaryText(scheme))
                    Text(dir.blurb).font(AppFont.micro())
                        .foregroundColor(isSel ? Color.white.opacity(0.85) : AppColors.secondaryText(scheme))
                }
                Spacer()
                if isSel { Image(systemName: "checkmark.circle.fill").foregroundColor(.white) }
            }
            .padding(12)
            .background(isSel ? AppColors.primary : AppColors.surface(scheme))
            .cornerRadius(12)
            .overlay(RoundedRectangle(cornerRadius: 12)
                        .stroke(isSel ? Color.clear : AppColors.cardBorder(scheme), lineWidth: 1))
        }
        .buttonStyle(PlainButtonStyle())
    }

    private func parallax(depth: CGFloat) -> CGSize {
        let mx = CGFloat(motion.roll) * depth * 3 + dragOffset.width * depth / 30
        let my = CGFloat(motion.pitch) * depth * 3 + dragOffset.height * depth / 30
        return CGSize(width: mx, height: my)
    }
}
