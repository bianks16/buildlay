//
//  QuantityEngine.swift
//  BuildLay
//
//  Area × layout coefficient × waste → packs, with optional offcut-reuse discount.
//

import Foundation

enum QuantityEngine {

    static func compute(for room: Room) -> QuantityResult {
        let area = room.netAreaM2
        let rules = room.floorType.rules

        let baseWaste = room.direction == .diagonal ? rules.defaultDiagonalWaste
                                                     : rules.defaultStraightWaste
        let coefficient = room.direction.layoutCoefficient

        // Offcut reuse genuinely saves a couple of percentage points.
        let reuseDiscount = room.offcutReuseEnabled ? 2.0 : 0.0
        let effectiveWaste = max(baseWaste * coefficient - reuseDiscount, 3.0)

        let areaPerPack = room.plank.areaPerPackM2

        var warnings: [EngineWarning] = []
        guard areaPerPack > 0 else {
            warnings.append(.invalidPackArea)
            return QuantityResult(
                floorAreaM2: area, layoutCoefficient: coefficient,
                baseWastePercent: baseWaste, effectiveWastePercent: effectiveWaste,
                areaWithWasteM2: area, areaPerPackM2: 0, packsNeeded: 0,
                packsAreaM2: 0, surplusM2: 0, surplusPercent: 0, warnings: warnings)
        }

        let areaWithWaste = area * (1 + effectiveWaste / 100.0)
        let packs = max(Int(ceil(areaWithWaste / areaPerPack)), area > 0 ? 1 : 0)
        let packsArea = Double(packs) * areaPerPack
        let surplus = packsArea - area
        let surplusPct = area > 0 ? surplus / area * 100.0 : 0

        return QuantityResult(
            floorAreaM2: area,
            layoutCoefficient: coefficient,
            baseWastePercent: baseWaste,
            effectiveWastePercent: effectiveWaste,
            areaWithWasteM2: areaWithWaste,
            areaPerPackM2: areaPerPack,
            packsNeeded: packs,
            packsAreaM2: packsArea,
            surplusM2: surplus,
            surplusPercent: surplusPct,
            warnings: warnings)
    }
}
