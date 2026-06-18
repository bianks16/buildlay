//
//  AppFont.swift
//  BuildLay
//
//  Weighted system-font scale. No .tracking / .kerning (iOS 16).
//

import SwiftUI

enum AppFont {
    static func largeTitle() -> Font { .system(size: 32, weight: .bold, design: .rounded) }
    static func title() -> Font { .system(size: 24, weight: .bold, design: .rounded) }
    static func title2() -> Font { .system(size: 20, weight: .semibold, design: .rounded) }
    static func headline() -> Font { .system(size: 17, weight: .semibold, design: .rounded) }
    static func body() -> Font { .system(size: 15, weight: .regular) }
    static func bodyMedium() -> Font { .system(size: 15, weight: .medium) }
    static func callout() -> Font { .system(size: 14, weight: .regular) }
    static func caption() -> Font { .system(size: 12, weight: .medium) }
    static func micro() -> Font { .system(size: 10, weight: .semibold) }

    static func metric() -> Font { .system(size: 28, weight: .bold, design: .rounded) }
    static func metricLarge() -> Font { .system(size: 40, weight: .heavy, design: .rounded) }
}
