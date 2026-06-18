//
//  BuildLayApp.swift
//  BuildLay
//
//  @main entry point. Splash → Onboarding (first launch) → Main.
//

import SwiftUI

@main
struct BuildLayApp: App {
    @StateObject private var store = AppStore()
    @StateObject private var theme = ThemeManager()
    @StateObject private var notifications = NotificationManager()

    var body: some Scene {
        WindowGroup {
            RootContainerView()
                .environmentObject(store)
                .environmentObject(theme)
                .environmentObject(notifications)
                .preferredColorScheme(theme.colorScheme)
        }
    }
}

struct RootContainerView: View {
    enum Phase { case splash, onboarding, main }

    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = false
    @State private var phase: Phase = .splash

    var body: some View {
        ZStack {
            switch phase {
            case .splash:
                SplashView { advanceFromSplash() }
                    .transition(.opacity)
            case .onboarding:
                OnboardingContainer { completeOnboarding() }
                    .transition(.opacity)
            case .main:
                RootTabView()
                    .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.4))
    }

    private func advanceFromSplash() {
        withAnimation(.easeInOut(duration: 0.45)) {
            phase = hasCompletedOnboarding ? .main : .onboarding
        }
    }

    private func completeOnboarding() {
        hasCompletedOnboarding = true
        withAnimation(.easeInOut(duration: 0.45)) { phase = .main }
    }
}
