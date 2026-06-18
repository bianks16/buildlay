//
//  VariantEngine.swift
//  BuildLay
//
//  Compares direction × start-shift options by waste %, packs and cuts,
//  ranking the most economical layout.
//

import Foundation

enum VariantEngine {

    static func buildVariants(for room: Room) -> [VariantResult] {
        var results: [VariantResult] = []
        let gap = GapEngine.resolvedGap(for: room)

        for direction in Direction.allCases {
            for useShift in [false, true] {
                var trial = room
                trial.direction = direction

                // First pass to discover the narrow-row suggestion.
                let baseInput = LayoutEngine.input(for: trial, gapMM: gap, overrideFirstRow: false)
                let baseLayout = LayoutEngine.compute(baseInput)

                if useShift {
                    guard let suggested = baseLayout.suggestedFirstRowWidthMM else {
                        continue   // no benefit to a shift here; skip duplicate variant
                    }
                    trial.firstRowOverrideMM = suggested
                } else {
                    trial.firstRowOverrideMM = nil
                }

                let layoutInput = LayoutEngine.input(for: trial, gapMM: gap)
                let layout = LayoutEngine.compute(layoutInput)
                let quantity = QuantityEngine.compute(for: trial)

                let score = Double(quantity.packsNeeded) * 1000.0
                          + quantity.effectiveWastePercent * 10.0
                          + Double(layout.totalCutsEstimate)
                          + (layout.staggerOK ? 0 : 500)

                results.append(VariantResult(
                    direction: direction,
                    useBalancedShift: useShift,
                    wastePercent: quantity.effectiveWastePercent,
                    packsNeeded: quantity.packsNeeded,
                    totalCuts: layout.totalCutsEstimate,
                    lastRowWidthMM: layout.lastRowWidthMM,
                    staggerOK: layout.staggerOK,
                    score: score,
                    isRecommended: false))
            }
        }

        // Mark the lowest-score variant as recommended.
        if let bestIndex = results.indices.min(by: { results[$0].score < results[$1].score }) {
            results[bestIndex].isRecommended = true
        }
        return results.sorted { $0.score < $1.score }
    }
}
