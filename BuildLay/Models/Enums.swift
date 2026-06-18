//
//  Enums.swift
//  BuildLay
//
//  Domain enumerations + the per-floor-type rule table that drives the engine.
//

import Foundation

// MARK: - Floor Type

enum FloorType: String, Codable, CaseIterable, Identifiable {
    case laminate
    case engineered
    case solidParquet
    case vinylClick

    var id: String { rawValue }

    var title: String {
        switch self {
        case .laminate: return "Laminate"
        case .engineered: return "Engineered Wood"
        case .solidParquet: return "Solid Parquet"
        case .vinylClick: return "Vinyl Click"
        }
    }

    var shortTitle: String {
        switch self {
        case .laminate: return "Laminate"
        case .engineered: return "Engineered"
        case .solidParquet: return "Parquet"
        case .vinylClick: return "Vinyl"
        }
    }

    var iconName: String {
        switch self {
        case .laminate: return "square.grid.3x1.below.line.grid.1x2"
        case .engineered: return "rectangle.stack"
        case .solidParquet: return "square.split.2x1"
        case .vinylClick: return "rectangle.grid.1x2"
        }
    }

    var blurb: String {
        switch self {
        case .laminate: return "Click-lock floating boards over foam underlay."
        case .engineered: return "Real-wood top layer; floating or glued."
        case .solidParquet: return "Solid timber, usually glued down."
        case .vinylClick: return "SPC/LVT click planks, great over heating."
        }
    }

    /// Static rule lookup feeding gap / acclimation / waste / heating validation.
    var rules: FloorRules {
        switch self {
        case .laminate:
            return FloorRules(minGapMM: 10, baseGapMM: 10, maxGapMM: 15,
                              acclimationHours: 48, method: .floating,
                              underlay: .foam, requiresVaporBarrierOnConcrete: true,
                              underfloorHeatingAllowed: true,
                              defaultStraightWaste: 7, defaultDiagonalWaste: 15)
        case .engineered:
            return FloorRules(minGapMM: 10, baseGapMM: 12, maxGapMM: 18,
                              acclimationHours: 72, method: .floating,
                              underlay: .cork, requiresVaporBarrierOnConcrete: true,
                              underfloorHeatingAllowed: true,
                              defaultStraightWaste: 8, defaultDiagonalWaste: 15)
        case .solidParquet:
            return FloorRules(minGapMM: 12, baseGapMM: 15, maxGapMM: 20,
                              acclimationHours: 72, method: .glue,
                              underlay: .none, requiresVaporBarrierOnConcrete: true,
                              underfloorHeatingAllowed: false,
                              defaultStraightWaste: 10, defaultDiagonalWaste: 18)
        case .vinylClick:
            return FloorRules(minGapMM: 5, baseGapMM: 6, maxGapMM: 10,
                              acclimationHours: 48, method: .clickFloating,
                              underlay: .ixpe, requiresVaporBarrierOnConcrete: false,
                              underfloorHeatingAllowed: true,
                              defaultStraightWaste: 6, defaultDiagonalWaste: 14)
        }
    }
}

struct FloorRules {
    let minGapMM: Double
    let baseGapMM: Double
    let maxGapMM: Double
    let acclimationHours: Int
    let method: LayingMethod
    let underlay: UnderlayType
    let requiresVaporBarrierOnConcrete: Bool
    let underfloorHeatingAllowed: Bool
    let defaultStraightWaste: Double
    let defaultDiagonalWaste: Double
}

enum LayingMethod: String, Codable {
    case floating, glue, clickFloating

    var title: String {
        switch self {
        case .floating: return "Floating"
        case .glue: return "Glue-down"
        case .clickFloating: return "Click (floating)"
        }
    }
}

enum UnderlayType: String, Codable {
    case foam, xps, cork, ixpe, none

    var title: String {
        switch self {
        case .foam: return "Foam 2–3 mm"
        case .xps: return "XPS board"
        case .cork: return "Cork / rubber 2 mm"
        case .ixpe: return "IXPE ≤ 1.5 mm"
        case .none: return "None (glued)"
        }
    }
}

// MARK: - Direction

enum Direction: String, Codable, CaseIterable, Identifiable {
    case towardsWindow
    case alongLongWall
    case diagonal

    var id: String { rawValue }

    var title: String {
        switch self {
        case .towardsWindow: return "Towards Window"
        case .alongLongWall: return "Along Long Wall"
        case .diagonal: return "Diagonal"
        }
    }

    var shortTitle: String {
        switch self {
        case .towardsWindow: return "To Window"
        case .alongLongWall: return "Long Wall"
        case .diagonal: return "Diagonal"
        }
    }

    var iconName: String {
        switch self {
        case .towardsWindow: return "arrow.up"
        case .alongLongWall: return "arrow.right"
        case .diagonal: return "arrow.up.right"
        }
    }

    /// Extra material coefficient (diagonal needs more rip waste).
    var layoutCoefficient: Double {
        self == .diagonal ? 1.10 : 1.0
    }

    var blurb: String {
        switch self {
        case .towardsWindow: return "Hides board joints in incoming daylight."
        case .alongLongWall: return "Visually lengthens the room."
        case .diagonal: return "Decorative 45°; more cutting waste."
        }
    }
}

// MARK: - Subfloor

enum Subfloor: String, Codable, CaseIterable, Identifiable {
    case concrete
    case wood
    case underfloorHeating

    var id: String { rawValue }

    var title: String {
        switch self {
        case .concrete: return "Concrete"
        case .wood: return "Wood / OSB"
        case .underfloorHeating: return "Underfloor Heating"
        }
    }

    var iconName: String {
        switch self {
        case .concrete: return "square.dashed"
        case .wood: return "square.grid.2x2"
        case .underfloorHeating: return "thermometer.sun"
        }
    }

    var isUnderfloorHeating: Bool { self == .underfloorHeating }

    var requiresVaporBarrier: Bool {
        self == .concrete || self == .underfloorHeating
    }

    var blurb: String {
        switch self {
        case .concrete: return "Needs a vapor barrier; check moisture first."
        case .wood: return "Breathable base; no vapor barrier needed."
        case .underfloorHeating: return "Low-tog underlay only; cap surface temp."
        }
    }
}

// MARK: - Room shape

enum RoomShape: String, Codable, CaseIterable, Identifiable {
    case rectangular
    case lShaped

    var id: String { rawValue }
    var title: String { self == .rectangular ? "Rectangular" : "L-shaped" }
}

// MARK: - Obstacles & transitions

enum ObstacleType: String, Codable, CaseIterable, Identifiable {
    case pipe
    case column
    case niche

    var id: String { rawValue }

    var title: String {
        switch self {
        case .pipe: return "Heating Pipe"
        case .column: return "Column"
        case .niche: return "Niche / Recess"
        }
    }

    var iconName: String {
        switch self {
        case .pipe: return "pipe.and.drop"
        case .column: return "cylinder"
        case .niche: return "rectangle.lefthalf.inset.filled"
        }
    }
}

enum TransitionType: String, Codable, CaseIterable, Identifiable {
    case doorway
    case flooringChange
    case expansionBreak

    var id: String { rawValue }

    var title: String {
        switch self {
        case .doorway: return "Doorway"
        case .flooringChange: return "Flooring Change"
        case .expansionBreak: return "Expansion Break"
        }
    }
}

// MARK: - Units / currency

enum MeasurementUnit: String, Codable, CaseIterable, Identifiable {
    case metric
    case imperial

    var id: String { rawValue }
    var title: String { self == .metric ? "Metric (m, mm)" : "Imperial (ft, in)" }
    var shortTitle: String { self == .metric ? "Metric" : "Imperial" }
}

enum Currency: String, Codable, CaseIterable, Identifiable {
    case usd, eur, gbp, rub, pln

    var id: String { rawValue }

    var symbol: String {
        switch self {
        case .usd: return "$"
        case .eur: return "€"
        case .gbp: return "£"
        case .rub: return "₽"
        case .pln: return "zł"
        }
    }

    var title: String { "\(rawValue.uppercased()) \(symbol)" }
}

// MARK: - Theme

enum ThemeMode: String, Codable, CaseIterable, Identifiable {
    case system
    case light
    case dark

    var id: String { rawValue }
    var title: String {
        switch self {
        case .system: return "System"
        case .light: return "Light"
        case .dark: return "Dark"
        }
    }
}

// MARK: - Room / project status

enum RoomStatus: String, Codable, CaseIterable, Identifiable {
    case planning
    case inProgress
    case finished

    var id: String { rawValue }

    var title: String {
        switch self {
        case .planning: return "Planning"
        case .inProgress: return "In Progress"
        case .finished: return "Finished"
        }
    }
}
