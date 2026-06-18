//
//  RoomCalc.swift
//  BuildLay
//
//  A pure, recomputed bundle of every engine result for one room.
//  This is the planning screens' view-data — no stale caches.
//

import Foundation

struct RoomCalc {
    let room: Room
    let gap: GapResult
    let layout: LayoutResult
    let quantity: QuantityResult
    let accessories: AccessoryResult
    let acclimation: AcclimationStatus

    init(room: Room) {
        self.room = room
        self.gap = GapEngine.compute(for: room)
        self.layout = LayoutEngine.compute(LayoutEngine.input(for: room, gapMM: gap.perimeterGapMM))
        self.quantity = QuantityEngine.compute(for: room)
        self.accessories = AccessoryEngine.compute(for: room)
        self.acclimation = AcclimationEngine.status(for: room)
    }

    var resolvedGapMM: Double { gap.perimeterGapMM }

    /// All warnings, de-duplicated by id, criticals first.
    var warnings: [EngineWarning] {
        var seen = Set<String>()
        let combined = layout.warnings + gap.warnings + quantity.warnings
        let unique = combined.filter { seen.insert($0.id).inserted }
        return unique.sorted { ($0.isCritical ? 0 : 1) < ($1.isCritical ? 0 : 1) }
    }

    /// Health 0...100 from gaps, stagger, last-row and warnings.
    var healthScore: Int {
        var score = 100
        for w in warnings { score -= w.isCritical ? 25 : 12 }
        if !layout.staggerOK { score -= 5 }
        return max(min(score, 100), 0)
    }
}
