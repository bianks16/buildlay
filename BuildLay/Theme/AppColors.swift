//
//  AppColors.swift
//  BuildLay
//
//  Exact palette tokens. iOS-14-safe — Color only, no AnyShapeStyle.
//

import SwiftUI

extension Color {
    init(hex: UInt32) {
        let r = Double((hex >> 16) & 0xFF) / 255.0
        let g = Double((hex >> 8) & 0xFF) / 255.0
        let b = Double(hex & 0xFF) / 255.0
        self.init(red: r, green: g, blue: b)
    }
}

enum AppColors {
    // Backgrounds (light theme baseline; dark handled by adaptive tokens below)
    static let bgPrimary   = Color(hex: 0xFFFFFF)
    static let bgSecondary = Color(hex: 0xF4F7FB)
    static let bgDepth      = Color(hex: 0xEAF0F7)

    // Cards
    static let card        = Color(hex: 0xFFFFFF)
    static let cardHover   = Color(hex: 0xF6F9FD)
    static let border      = Color(hex: 0xDCE6F2)
    static let divider     = Color(hex: 0xE6EDF6)

    // Primary (blue, the tool)
    static let primary       = Color(hex: 0x2666E6)
    static let primaryActive = Color(hex: 0x1B51C2)
    static let primaryLight  = Color(hex: 0x5F97F2)

    // Wood / amber (the planks)
    static let wood       = Color(hex: 0xC9852F)
    static let woodLight  = Color(hex: 0xE5A24A)

    // Orange (warning accent)
    static let orange     = Color(hex: 0xF97316)

    // Gap / direction
    static let gap        = Color(hex: 0x38BDF8)

    // Status
    static let statusOK     = Color(hex: 0x22C55E)
    static let statusWork   = Color(hex: 0x2666E6)
    static let statusWarn   = Color(hex: 0xF59E0B)
    static let statusDefect = Color(hex: 0xEF4444)

    // Text
    static let textPrimary   = Color(hex: 0x142239)
    static let textSecondary = Color(hex: 0x44587A)
    static let textMuted     = Color(hex: 0x94A3BD)

    // Button text
    static let onPrimary   = Color(hex: 0xFFFFFF)
    static let onWood      = Color(hex: 0x2A1B06)
    static let secondaryBtn = Color(hex: 0xEFF4FB)
    static let onSecondary = Color(hex: 0x15315C)

    // MARK: - Adaptive (resolve per color scheme so dark theme looks intentional)

    static func appBackground(_ scheme: ColorScheme) -> Color {
        scheme == .dark ? Color(hex: 0x0E1726) : bgSecondary
    }

    static func surface(_ scheme: ColorScheme) -> Color {
        scheme == .dark ? Color(hex: 0x182740) : card
    }

    static func surfaceRaised(_ scheme: ColorScheme) -> Color {
        scheme == .dark ? Color(hex: 0x213354) : bgPrimary
    }

    static func cardBorder(_ scheme: ColorScheme) -> Color {
        scheme == .dark ? Color(hex: 0x2C3F66) : border
    }

    static func dividerColor(_ scheme: ColorScheme) -> Color {
        scheme == .dark ? Color(white: 1, opacity: 0.10) : divider
    }

    static func primaryText(_ scheme: ColorScheme) -> Color {
        scheme == .dark ? Color(hex: 0xEAF1FF) : textPrimary
    }

    static func secondaryText(_ scheme: ColorScheme) -> Color {
        scheme == .dark ? Color(hex: 0xA9BCDC) : textSecondary
    }

    static func mutedText(_ scheme: ColorScheme) -> Color {
        scheme == .dark ? Color(hex: 0x647499) : textMuted
    }

    static func roomFloor(_ scheme: ColorScheme) -> Color {
        scheme == .dark ? Color(hex: 0x12203A) : Color(hex: 0xF8FAFE)
    }
}

// MARK: - Gradients

extension LinearGradient {
    static let bluePrimary = LinearGradient(
        gradient: Gradient(colors: [AppColors.primaryLight, AppColors.primary]),
        startPoint: .topLeading, endPoint: .bottomTrailing)

    static let woodPlank = LinearGradient(
        gradient: Gradient(colors: [AppColors.woodLight, AppColors.wood]),
        startPoint: .top, endPoint: .bottom)

    static func splashBackground(_ scheme: ColorScheme) -> LinearGradient {
        let top = scheme == .dark ? Color(hex: 0x0E1726) : Color(hex: 0xFFFFFF)
        let bottom = scheme == .dark ? Color(hex: 0x15213A) : Color(hex: 0xEAF0F7)
        return LinearGradient(gradient: Gradient(colors: [top, bottom]),
                              startPoint: .top, endPoint: .bottom)
    }
}
