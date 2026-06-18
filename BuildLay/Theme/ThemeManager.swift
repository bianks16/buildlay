//
//  ThemeManager.swift
//  BuildLay
//
//  Drives app-wide light/dark/system color scheme from a persisted setting.
//

import SwiftUI
import Combine

final class ThemeManager: ObservableObject {
    @Published var mode: ThemeMode {
        didSet {
            UserDefaults.standard.set(mode.rawValue, forKey: Self.key)
        }
    }

    static let key = "themeMode"

    init() {
        let raw = UserDefaults.standard.string(forKey: Self.key) ?? ThemeMode.system.rawValue
        self.mode = ThemeMode(rawValue: raw) ?? .system
    }

    /// nil = follow the system setting.
    var colorScheme: ColorScheme? {
        switch mode {
        case .system: return nil
        case .light: return .light
        case .dark: return .dark
        }
    }
}
