//
//  LayoutEngine.swift
//  BuildLay
//
//  The unique core: floating-floor row layout, narrow-last-row check,
//  and end-joint stagger (разбежка). Pure, deterministic, mm-based.
//

import Foundation

enum LayoutEngine {

    static let epsilon = 0.5   // mm tolerance for "full" detection

    /// Compute the full row layout for a room.
    static func compute(_ input: LayoutInput) -> LayoutResult {
        let gap = max(input.perimeterGapMM, 0)
        let plankWidth = max(input.plankWidthMM, 1)
        let plankLength = max(input.plankLengthMM, 1)

        let usableWidth = input.roomWidthMM - 2 * gap
        let usableLength = input.roomLengthMM - 2 * gap

        // Guard: gap consumes the room.
        if usableWidth <= epsilon || usableLength <= epsilon {
            return LayoutResult.empty
        }

        // Guard: room narrower than a single plank → one sub-plank row.
        if usableWidth < plankWidth - epsilon {
            let lastPlank = lastPlankLength(usableLength: usableLength, plankLength: plankLength)
            return LayoutResult(
                usableWidthMM: usableWidth,
                usableLengthMM: usableLength,
                rowCount: 1,
                firstRowWidthMM: usableWidth,
                lastRowWidthMM: usableWidth,
                isFullLastRow: false,
                isNarrowLastRow: false,
                suggestedFirstRowWidthMM: nil,
                suggestedLastRowWidthMM: nil,
                planksPerFullRow: Int(floor(usableLength / plankLength)),
                lastPlankLengthMM: lastPlank,
                staggerOffsetMM: 0,
                staggerOK: true,
                minStaggerMM: 0,
                totalCutsEstimate: 1 + input.obstacleCount,
                warnings: [.singleRowSubPlank])
        }

        // --- Row count & last-row width ---
        let firstRow = input.firstRowOverrideMM ?? plankWidth
        let clampedFirst = min(max(firstRow, plankWidth / 3.0), plankWidth)

        var rowCount: Int
        var lastRowWidth: Double

        if abs(clampedFirst - plankWidth) < epsilon {
            // No shift: classic ceil.
            rowCount = Int(ceil((usableWidth - epsilon) / plankWidth))
            lastRowWidth = usableWidth - Double(rowCount - 1) * plankWidth
        } else {
            // First row shifted: first row + N full rows + remainder.
            let afterFirst = usableWidth - clampedFirst
            let middleRows = Int(ceil((afterFirst - epsilon) / plankWidth))
            rowCount = middleRows + 1
            lastRowWidth = afterFirst - Double(middleRows - 1) * plankWidth
            // If afterFirst is an exact multiple, middleRows already covers it.
            if middleRows == 0 {
                rowCount = 1
                lastRowWidth = clampedFirst
            }
        }

        rowCount = max(rowCount, 1)
        if lastRowWidth <= epsilon { lastRowWidth = plankWidth }

        let isFull = abs(lastRowWidth - plankWidth) < epsilon
        let narrowThreshold = plankWidth / 3.0
        let isNarrow = !isFull && lastRowWidth < narrowThreshold && rowCount > 1

        // --- Balanced shift suggestion ---
        var suggestedFirst: Double? = nil
        var suggestedLast: Double? = nil
        if isNarrow {
            let balanced = (plankWidth + lastRowWidth) / 2.0
            suggestedFirst = balanced
            suggestedLast = balanced
        }

        // --- End-joint stagger ---
        let lastPlank = lastPlankLength(usableLength: usableLength, plankLength: plankLength)
        let planksPerRow = Int(floor(usableLength / plankLength))
        // Offcut reused → next row starts with the offcut length.
        let rawOffset = lastPlank
        var staggerOffset = min(rawOffset, plankLength - rawOffset)
        if rawOffset < epsilon { staggerOffset = 0 } // exact multiple → joints align
        let minStagger = max(plankLength / 3.0, 200)
        let staggerOK = staggerOffset >= minStagger - epsilon

        // --- Cuts estimate ---
        var cuts = rowCount                                  // one end cut per row
        cuts += isFull ? 0 : (planksPerRow + 1)              // rip cuts on the partial last row
        cuts += input.obstacleCount                          // notch cuts

        // --- Warnings ---
        var warnings: [EngineWarning] = []
        if isNarrow, let s = suggestedFirst {
            warnings.append(.narrowLastRow(currentMM: lastRowWidth, suggestedFirstMM: s))
        }
        if !staggerOK && rowCount > 1 {
            warnings.append(.staggerTooSmall(offsetMM: staggerOffset,
                                             minMM: minStagger,
                                             suggestStartMM: plankLength / 3.0))
        }

        return LayoutResult(
            usableWidthMM: usableWidth,
            usableLengthMM: usableLength,
            rowCount: rowCount,
            firstRowWidthMM: clampedFirst,
            lastRowWidthMM: lastRowWidth,
            isFullLastRow: isFull,
            isNarrowLastRow: isNarrow,
            suggestedFirstRowWidthMM: suggestedFirst,
            suggestedLastRowWidthMM: suggestedLast,
            planksPerFullRow: planksPerRow,
            lastPlankLengthMM: lastPlank,
            staggerOffsetMM: staggerOffset,
            staggerOK: staggerOK,
            minStaggerMM: minStagger,
            totalCutsEstimate: cuts,
            warnings: warnings)
    }

    /// The cut piece that ends each row along the room length.
    static func lastPlankLength(usableLength: Double, plankLength: Double) -> Double {
        let full = floor(usableLength / plankLength)
        let remainder = usableLength - full * plankLength
        return remainder
    }

    /// Build a `LayoutInput` from a `Room` + a resolved gap.
    static func input(for room: Room, gapMM: Double, overrideFirstRow: Bool = true) -> LayoutInput {
        // Direction decides which room dimension carries the rows.
        let widthAcross: Double
        let lengthAlong: Double
        switch room.direction {
        case .towardsWindow:
            widthAcross = room.widthMM
            lengthAlong = room.lengthMM
        case .alongLongWall:
            // Rows run along the longer wall → swap so rows span the shorter dimension.
            widthAcross = min(room.widthMM, room.lengthMM)
            lengthAlong = max(room.widthMM, room.lengthMM)
        case .diagonal:
            // Effective span across a 45° layout (bounding diagonal projection).
            let diag = (room.widthMM + room.lengthMM) / 1.41421356
            widthAcross = diag
            lengthAlong = diag
        }
        return LayoutInput(
            roomWidthMM: widthAcross,
            roomLengthMM: lengthAlong,
            plankLengthMM: room.plank.lengthMM,
            plankWidthMM: room.plank.widthMM,
            perimeterGapMM: gapMM,
            direction: room.direction,
            firstRowOverrideMM: overrideFirstRow ? room.firstRowOverrideMM : nil,
            obstacleCount: room.obstacles.reduce(0) { $0 + $1.count })
    }
}
