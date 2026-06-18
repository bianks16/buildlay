//
//  EngineResults.swift
//  BuildLay
//
//  Pure value types returned by the engine layer. No SwiftUI here.
//

import Foundation

// MARK: - Engine input

struct LayoutInput {
    var roomWidthMM: Double        // across the rows
    var roomLengthMM: Double       // along plank length
    var plankLengthMM: Double
    var plankWidthMM: Double
    var perimeterGapMM: Double
    var direction: Direction
    var firstRowOverrideMM: Double?
    var obstacleCount: Int

    init(roomWidthMM: Double, roomLengthMM: Double, plankLengthMM: Double,
         plankWidthMM: Double, perimeterGapMM: Double, direction: Direction,
         firstRowOverrideMM: Double? = nil, obstacleCount: Int = 0) {
        self.roomWidthMM = roomWidthMM
        self.roomLengthMM = roomLengthMM
        self.plankLengthMM = plankLengthMM
        self.plankWidthMM = plankWidthMM
        self.perimeterGapMM = perimeterGapMM
        self.direction = direction
        self.firstRowOverrideMM = firstRowOverrideMM
        self.obstacleCount = obstacleCount
    }
}

// MARK: - Engine warning

enum EngineWarning: Identifiable, Hashable {
    case roomTooSmall
    case singleRowSubPlank
    case narrowLastRow(currentMM: Double, suggestedFirstMM: Double)
    case staggerTooSmall(offsetMM: Double, minMM: Double, suggestStartMM: Double)
    case gapBelowMinimum(currentMM: Double, minMM: Double)
    case ufhNotAllowed(floor: FloorType)
    case invalidPackArea

    var id: String {
        switch self {
        case .roomTooSmall: return "roomTooSmall"
        case .singleRowSubPlank: return "singleRowSubPlank"
        case .narrowLastRow: return "narrowLastRow"
        case .staggerTooSmall: return "staggerTooSmall"
        case .gapBelowMinimum: return "gapBelowMinimum"
        case .ufhNotAllowed: return "ufhNotAllowed"
        case .invalidPackArea: return "invalidPackArea"
        }
    }

    var isCritical: Bool {
        switch self {
        case .roomTooSmall, .gapBelowMinimum, .ufhNotAllowed, .invalidPackArea:
            return true
        default:
            return false
        }
    }

    var title: String {
        switch self {
        case .roomTooSmall: return "Room too small for the gap"
        case .singleRowSubPlank: return "Single narrow row"
        case .narrowLastRow: return "Narrow last row"
        case .staggerTooSmall: return "Joints not staggered enough"
        case .gapBelowMinimum: return "Expansion gap too small"
        case .ufhNotAllowed: return "Not suited to underfloor heating"
        case .invalidPackArea: return "Pack area not set"
        }
    }

    var message: String {
        switch self {
        case .roomTooSmall:
            return "The expansion gap leaves no usable width. Check the room dimensions."
        case .singleRowSubPlank:
            return "The room fits in a single sub-plank-width row; no stagger applies."
        case .narrowLastRow(let current, let suggested):
            return "Last row would be only \(Int(current.rounded())) mm. Shift the first row to \(Int(suggested.rounded())) mm so both edge rows are balanced and stable."
        case .staggerTooSmall(let offset, let minMM, let suggest):
            return "End joints are offset by only \(Int(offset.rounded())) mm (need ≥ \(Int(minMM.rounded())) mm). Start the next row with a \(Int(suggest.rounded())) mm piece."
        case .gapBelowMinimum(let current, let minMM):
            return "A \(Int(current.rounded())) mm gap is below the \(Int(minMM.rounded())) mm minimum for this floor. The floor may buckle."
        case .ufhNotAllowed(let floor):
            return "\(floor.title) is not recommended over underfloor heating. Consider a click or vinyl floor."
        case .invalidPackArea:
            return "Set the pack coverage (m² per pack) to calculate quantities."
        }
    }
}

// MARK: - Layout result

struct LayoutResult {
    let usableWidthMM: Double
    let usableLengthMM: Double
    let rowCount: Int
    let firstRowWidthMM: Double
    let lastRowWidthMM: Double
    let isFullLastRow: Bool
    let isNarrowLastRow: Bool
    let suggestedFirstRowWidthMM: Double?
    let suggestedLastRowWidthMM: Double?
    let planksPerFullRow: Int
    let lastPlankLengthMM: Double
    let staggerOffsetMM: Double
    let staggerOK: Bool
    let minStaggerMM: Double
    let totalCutsEstimate: Int
    let warnings: [EngineWarning]

    static let empty = LayoutResult(
        usableWidthMM: 0, usableLengthMM: 0, rowCount: 0,
        firstRowWidthMM: 0, lastRowWidthMM: 0, isFullLastRow: false,
        isNarrowLastRow: false, suggestedFirstRowWidthMM: nil, suggestedLastRowWidthMM: nil,
        planksPerFullRow: 0, lastPlankLengthMM: 0, staggerOffsetMM: 0, staggerOK: true,
        minStaggerMM: 0, totalCutsEstimate: 0, warnings: [.roomTooSmall])
}

// MARK: - Quantity result

struct QuantityResult {
    let floorAreaM2: Double
    let layoutCoefficient: Double
    let baseWastePercent: Double
    let effectiveWastePercent: Double
    let areaWithWasteM2: Double
    let areaPerPackM2: Double
    let packsNeeded: Int
    let packsAreaM2: Double
    let surplusM2: Double
    let surplusPercent: Double
    let warnings: [EngineWarning]
}

// MARK: - Gap result

struct GapResult {
    let perimeterGapMM: Double
    let pipeGapMM: Double
    let thresholdGapMM: Double
    let suggestedGapMM: Double
    let minGapMM: Double
    let maxGapMM: Double
    let perimeterRunMeters: Double
    let warnings: [EngineWarning]
}

// MARK: - Accessory result

struct AccessoryResult {
    let underlayAreaM2: Double
    let underlayType: UnderlayType
    let needsVaporBarrier: Bool
    let vaporBarrierAreaM2: Double
    let skirtingLengthM: Double
    let skirtingPieces: Int
    let transitionStripCount: Int
    let clipsCount: Int
}

// MARK: - Variant result

struct VariantResult: Identifiable {
    let id = UUID()
    let direction: Direction
    let useBalancedShift: Bool
    let wastePercent: Double
    let packsNeeded: Int
    let totalCuts: Int
    let lastRowWidthMM: Double
    let staggerOK: Bool
    let score: Double
    var isRecommended: Bool

    var title: String {
        useBalancedShift ? "\(direction.shortTitle) · shifted" : direction.shortTitle
    }
}

// MARK: - Acclimation status

struct AcclimationStatus {
    let requiredHours: Int
    let elapsedHours: Double
    let isReady: Bool
    let hasStarted: Bool
    let readyDate: Date?
    let remaining: TimeInterval

    var progress: Double {
        guard requiredHours > 0 else { return 1 }
        return min(max(elapsedHours / Double(requiredHours), 0), 1)
    }
}
