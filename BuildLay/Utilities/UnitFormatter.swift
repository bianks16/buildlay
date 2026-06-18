//
//  UnitFormatter.swift
//  BuildLay
//
//  Unit + currency formatting driven by the app settings.
//

import Foundation

struct UnitFormatter {
    let unit: MeasurementUnit
    let currency: Currency

    init(unit: MeasurementUnit = .metric, currency: Currency = .usd) {
        self.unit = unit
        self.currency = currency
    }

    // MARK: - Length (input/stored in mm)

    func length(mm: Double) -> String {
        switch unit {
        case .metric:
            if mm >= 1000 {
                return String(format: "%.2f m", mm / 1000.0)
            }
            return "\(Int(mm.rounded())) mm"
        case .imperial:
            let inches = mm / 25.4
            if inches >= 12 {
                let feet = inches / 12.0
                return String(format: "%.2f ft", feet)
            }
            return String(format: "%.1f in", inches)
        }
    }

    func shortLength(mm: Double) -> String {
        switch unit {
        case .metric:
            return "\(Int(mm.rounded())) mm"
        case .imperial:
            return String(format: "%.1f in", mm / 25.4)
        }
    }

    // MARK: - Area (input/stored in m²)

    func area(m2: Double) -> String {
        switch unit {
        case .metric:
            return String(format: "%.2f m²", m2)
        case .imperial:
            return String(format: "%.1f ft²", m2 * 10.7639)
        }
    }

    // MARK: - Money

    func money(_ value: Double) -> String {
        let n = String(format: "%.2f", value)
        switch currency {
        case .rub, .pln:
            return "\(n) \(currency.symbol)"
        default:
            return "\(currency.symbol)\(n)"
        }
    }

    // MARK: - Misc

    func percent(_ value: Double) -> String {
        String(format: "%.1f%%", value)
    }

    static func hoursText(_ hours: Double) -> String {
        if hours >= 24 {
            let days = hours / 24.0
            return String(format: "%.1f days", days)
        }
        return String(format: "%.0f h", max(hours, 0))
    }
}
