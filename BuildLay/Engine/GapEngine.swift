//
//  GapEngine.swift
//  BuildLay
//
//  Expansion-gap rules: perimeter gap scaled by span and clamped to the
//  floor-type band, plus pipe and threshold gaps.
//

import Foundation

enum GapEngine {

    /// Compute the recommended gaps. `userOverrideMM` flags when a user value is below minimum.
    static func compute(for room: Room) -> GapResult {
        let rules = room.floorType.rules
        let spanMeters = max(room.widthMM, room.lengthMM) / 1000.0

        // ~1.5 mm per running metre of the longest span, on top of the base.
        let suggested = rules.baseGapMM + 1.5 * spanMeters
        let clampedSuggested = min(max(suggested, rules.minGapMM), rules.maxGapMM)

        let resolved = room.gapOverrideMM ?? clampedSuggested

        var warnings: [EngineWarning] = []
        if resolved < rules.minGapMM - 0.01 {
            warnings.append(.gapBelowMinimum(currentMM: resolved, minMM: rules.minGapMM))
        }
        if room.subfloor.isUnderfloorHeating && !rules.underfloorHeatingAllowed {
            warnings.append(.ufhNotAllowed(floor: room.floorType))
        }

        // Pipes and thresholds need at least the perimeter gap (min 10 mm at pipes).
        let pipeGap = max(resolved, 10)
        let thresholdGap = resolved

        return GapResult(
            perimeterGapMM: resolved,
            pipeGapMM: pipeGap,
            thresholdGapMM: thresholdGap,
            suggestedGapMM: clampedSuggested,
            minGapMM: rules.minGapMM,
            maxGapMM: rules.maxGapMM,
            perimeterRunMeters: room.perimeterMeters,
            warnings: warnings)
    }

    /// The gap value actually used downstream (override or suggestion).
    static func resolvedGap(for room: Room) -> Double {
        compute(for: room).perimeterGapMM
    }
}
