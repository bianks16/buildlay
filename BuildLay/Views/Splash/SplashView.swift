//
//  SplashView.swift
//  BuildLay
//
//  Thematic splash: planks rise row-by-row, the dashed expansion gap draws in,
//  an arrow points to the window, then the logo springs and the scene exits.
//  Single coordinator timer; all looping state reset on disappear.
//

import SwiftUI

struct SplashView: View {
    @Environment(\.colorScheme) private var scheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let onFinish: () -> Void

    // Animation state
    @State private var isVisible = false
    @State private var clock: Double = 0
    @State private var bgIn = false
    @State private var perimeterTrim: CGFloat = 0
    @State private var revealedRows = 0
    @State private var logoIn = false
    @State private var arrowIn = false
    @State private var exiting = false
    @State private var timer: Timer?

    private let interval = 0.08
    private let totalRows = 7

    var body: some View {
        ZStack {
            // Layer 1 — background gradient shift
            LinearGradient.splashBackground(scheme)
                .edgesIgnoringSafeArea(.all)
                .opacity(bgIn ? 1 : 0)

            // Layer 2 — rising plank rows + dashed perimeter + arrow
            ZStack {
                planksStack
                dashedPerimeter
                arrow
            }
            .frame(width: 220, height: 230)
            .scaleEffect(exiting ? 1.7 : 1.0)
            .opacity(exiting ? 0 : 1)

            // Layer 3 — logo + title
            VStack(spacing: 14) {
                Spacer()
                VStack(spacing: 6) {
                    Text("Build Lay")
                        .font(.system(size: 34, weight: .heavy, design: .rounded))
                        .foregroundColor(AppColors.primaryText(scheme))
                    Text("Lay it floating, lay it right.")
                        .font(AppFont.callout())
                        .foregroundColor(AppColors.secondaryText(scheme))
                }
                .scaleEffect(logoIn ? 1 : 0.7)
                .opacity(logoIn ? (exiting ? 0 : 1) : 0)
                .padding(.bottom, 70)
            }
        }
        .onAppear { start() }
        .onDisappear { cleanup() }
    }

    // MARK: - Scene pieces

    private var planksStack: some View {
        VStack(spacing: 6) {
            ForEach(0..<totalRows, id: \.self) { i in
                let revealed = i < revealedRows
                RoundedRectangle(cornerRadius: 4)
                    .fill(LinearGradient.woodPlank)
                    .frame(height: 18)
                    .overlay(
                        RoundedRectangle(cornerRadius: 4)
                            .stroke(AppColors.wood.opacity(0.5), lineWidth: 1)
                    )
                    .opacity(revealed ? 1 : 0)
                    .offset(y: revealed ? 0 : 26)
                    .offset(x: i % 2 == 0 ? 0 : 10) // staggered joints feel
            }
        }
        .padding(20)
    }

    private var dashedPerimeter: some View {
        RoundedRectangle(cornerRadius: 10)
            .trim(from: 0, to: perimeterTrim)
            .stroke(style: StrokeStyle(lineWidth: 2, dash: [7, 5]))
            .foregroundColor(AppColors.gap)
    }

    private var arrow: some View {
        ArrowShape()
            .stroke(AppColors.primary, style: StrokeStyle(lineWidth: 3.5, lineCap: .round, lineJoin: .round))
            .frame(width: 26, height: 40)
            .opacity(arrowIn ? 0.95 : 0)
            .offset(y: arrowIn ? -118 : -100)
    }

    // MARK: - Coordinator

    private func start() {
        isVisible = true
        if reduceMotion {
            bgIn = true; perimeterTrim = 1; revealedRows = totalRows; logoIn = true; arrowIn = true
            timer = Timer.scheduledTimer(withTimeInterval: 1.8, repeats: false) { _ in finish() }
            return
        }
        withAnimation(.easeOut(duration: 0.55)) { bgIn = true }
        timer = Timer.scheduledTimer(withTimeInterval: interval, repeats: true) { _ in
            guard isVisible else { return }
            clock += interval
            tick()
        }
    }

    private func tick() {
        if clock >= 0.3 && perimeterTrim == 0 {
            withAnimation(.easeInOut(duration: 1.1)) { perimeterTrim = 1 }
        }
        let target = max(0, min(totalRows, Int((clock - 0.45) / 0.13)))
        if target != revealedRows {
            withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) { revealedRows = target }
        }
        if clock >= 1.5 && !logoIn {
            withAnimation(.spring(response: 0.5, dampingFraction: 0.65)) { logoIn = true }
        }
        if clock >= 1.85 && !arrowIn {
            withAnimation(.easeOut(duration: 0.4)) { arrowIn = true }
        }
        if clock >= 2.6 && !exiting {
            withAnimation(.easeIn(duration: 0.45)) { exiting = true }
        }
        if clock >= 3.05 {
            finish()
        }
    }

    private func finish() {
        timer?.invalidate()
        timer = nil
        onFinish()
    }

    private func cleanup() {
        isVisible = false
        timer?.invalidate()
        timer = nil
        // Reset looping state so nothing leaks into the main app.
        clock = 0; bgIn = false; perimeterTrim = 0; revealedRows = 0
        logoIn = false; arrowIn = false; exiting = false
    }
}
