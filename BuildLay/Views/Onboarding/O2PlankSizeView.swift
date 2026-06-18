//
//  O2PlankSizeView.swift
//  BuildLay
//
//  Onboarding 2 — Plank Size. Interactive: drag the sample plank to resize;
//  it snaps to the nearest preset.
//

import SwiftUI

struct O2PlankSizeView: View {
    @Environment(\.colorScheme) private var scheme
    @Binding var selection: PlankPreset

    @State private var dragLengthMM: Double = 1285
    @State private var dragWidthMM: Double = 192

    private let presets = PlankPreset.presets

    var body: some View {
        VStack(spacing: 18) {
            VStack(spacing: 6) {
                Text("Plank Size")
                    .font(AppFont.title())
                    .foregroundColor(AppColors.primaryText(scheme))
                Text("Drag the board to resize — it snaps to a preset.")
                    .font(AppFont.callout())
                    .foregroundColor(AppColors.secondaryText(scheme))
                    .multilineTextAlignment(.center)
            }
            .padding(.top, 8)

            // Draggable sample plank
            ZStack {
                RoundedRectangle(cornerRadius: 18)
                    .fill(AppColors.surface(scheme))
                    .overlay(RoundedRectangle(cornerRadius: 18).stroke(AppColors.cardBorder(scheme), lineWidth: 1))

                RoundedRectangle(cornerRadius: 6)
                    .fill(LinearGradient.woodPlank)
                    .frame(width: plankWidthPt, height: plankHeightPt)
                    .overlay(RoundedRectangle(cornerRadius: 6).stroke(AppColors.wood, lineWidth: 1.5))
                    .overlay(
                        Image(systemName: "arrow.up.left.and.arrow.down.right")
                            .foregroundColor(AppColors.onWood.opacity(0.7))
                            .font(.system(size: 18, weight: .bold))
                    )
                    .gesture(
                        DragGesture(minimumDistance: 0)
                            .onChanged { value in
                                dragLengthMM = clamp(1285 + Double(value.translation.height) * -3, 800, 2200)
                                dragWidthMM = clamp(192 + Double(value.translation.width) * 1.2, 120, 300)
                                snap()
                            }
                    )
            }
            .frame(height: 210)
            .padding(.horizontal, 30)

            Text("\(Int(selection.lengthMM)) × \(Int(selection.widthMM)) mm")
                .font(AppFont.title2())
                .foregroundColor(AppColors.wood)

            // Preset chips
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(presets) { p in
                        Button {
                            withAnimation(.spring(response: 0.35, dampingFraction: 0.75)) {
                                selection = p
                                dragLengthMM = p.lengthMM
                                dragWidthMM = p.widthMM
                            }
                        } label: {
                            VStack(spacing: 2) {
                                Text(p.name).font(AppFont.caption())
                                Text(p.dimensionText).font(AppFont.micro())
                            }
                            .padding(.horizontal, 12).padding(.vertical, 8)
                            .background(p.id == selection.id ? AppColors.wood : AppColors.surface(scheme))
                            .foregroundColor(p.id == selection.id ? AppColors.onWood : AppColors.secondaryText(scheme))
                            .cornerRadius(10)
                            .overlay(RoundedRectangle(cornerRadius: 10)
                                        .stroke(AppColors.cardBorder(scheme), lineWidth: p.id == selection.id ? 0 : 1))
                        }
                        .buttonStyle(PlainButtonStyle())
                    }
                }
                .padding(.horizontal, 22)
            }

            Spacer(minLength: 0)
        }
        .onAppear {
            dragLengthMM = selection.lengthMM
            dragWidthMM = selection.widthMM
        }
    }

    private var plankWidthPt: CGFloat { CGFloat(dragWidthMM / 300 * 150) + 30 }
    private var plankHeightPt: CGFloat { CGFloat(dragLengthMM / 2200 * 150) + 30 }

    private func clamp(_ v: Double, _ lo: Double, _ hi: Double) -> Double { min(max(v, lo), hi) }

    private func snap() {
        // Pick the preset closest to the dragged dimensions.
        let nearest = presets.min { a, b in
            cost(a) < cost(b)
        }
        if let n = nearest, n.id != selection.id {
            selection = n
        }
    }

    private func cost(_ p: PlankPreset) -> Double {
        abs(p.lengthMM - dragLengthMM) + abs(p.widthMM - dragWidthMM) * 2
    }
}
