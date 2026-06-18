//
//  AccessoryEngine.swift
//  BuildLay
//
//  Underlay, vapor barrier, skirting, transition strips, clips take-off.
//

import Foundation

enum AccessoryEngine {

    static let underlayRollAreaM2 = 10.0      // typical roll coverage
    static let skirtingPieceLengthM = 2.5
    static let clipsPerM2 = 3.0

    static func compute(for room: Room) -> AccessoryResult {
        let area = room.netAreaM2
        let rules = room.floorType.rules

        let underlayArea = rules.underlay == .none ? 0 : area * 1.05

        let needsBarrier = room.subfloor.requiresVaporBarrier && rules.requiresVaporBarrierOnConcrete
        let barrierArea = needsBarrier ? area * 1.15 : 0

        let skirtingLength = max(room.perimeterMeters - room.doorOpeningsMeters, 0)
        let skirtingPieces = skirtingLength > 0 ? Int(ceil(skirtingLength / skirtingPieceLengthM)) : 0

        let transitions = room.thresholds.count

        // Clicked floating floors don't use clips; glue-down can use spacers, count 0.
        let clips = 0

        return AccessoryResult(
            underlayAreaM2: underlayArea,
            underlayType: rules.underlay,
            needsVaporBarrier: needsBarrier,
            vaporBarrierAreaM2: barrierArea,
            skirtingLengthM: skirtingLength,
            skirtingPieces: skirtingPieces,
            transitionStripCount: transitions,
            clipsCount: clips)
    }
}
