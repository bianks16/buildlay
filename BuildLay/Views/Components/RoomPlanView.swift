//
//  RoomPlanView.swift
//  BuildLay
//
//  The shared top-view room drawing: floor, amber rows, dashed expansion gap,
//  blue direction arrow, obstacle markers. iOS-14-safe (Shapes only, no Canvas).
//

import SwiftUI

struct RoomPlanView: View {
    @Environment(\.colorScheme) private var scheme
    let calc: RoomCalc
    var showArrow: Bool = true
    var showJoints: Bool = true

    private var room: Room { calc.room }
    private var layout: LayoutResult { calc.layout }

    // Strips are horizontal bands when the long wall is horizontal under "along long wall".
    private var stripsHorizontal: Bool {
        switch room.direction {
        case .alongLongWall: return room.widthMM > room.lengthMM
        default: return false
        }
    }

    var body: some View {
        GeometryReader { geo in
            let fit = GeometryMath.fitRect(roomWidthMM: room.widthMM,
                                           roomLengthMM: room.lengthMM,
                                           into: geo.size, padding: 18)
            let rect = fit.rect
            let scale = fit.scale
            let gapPt = CGFloat(calc.resolvedGapMM) * scale
            let insetRect = rect.insetBy(dx: min(gapPt, rect.width / 2 - 2),
                                         dy: min(gapPt, rect.height / 2 - 2))
            let outline = RoomOutlineShape(isLShaped: room.shape == .lShaped,
                                           notchWidthFrac: CGFloat(room.notchWidthMM / max(room.widthMM, 1)),
                                           notchLengthFrac: CGFloat(room.notchLengthMM / max(room.lengthMM, 1)))

            ZStack {
                // 1. Floor fill
                outline.path(in: rect)
                    .fill(AppColors.roomFloor(scheme))

                // 2. Amber rows fill + joints (clipped to the usable inset area)
                rowsLayer(insetRect: insetRect, scale: scale)
                    .clipShape(outline.path(in: rect).asInsetClip(rect: rect))

                // 3. Dashed expansion gap (inset outline)
                outline.path(in: insetRect)
                    .stroke(style: StrokeStyle(lineWidth: 1.4, dash: [6, 4]))
                    .foregroundColor(AppColors.gap)

                // 4. Perimeter
                outline.path(in: rect)
                    .stroke(AppColors.primary, lineWidth: 2.2)

                // 5. Obstacles
                ForEach(room.obstacles) { ob in
                    obstacleMarker(ob, in: rect)
                }

                // 6. Direction arrow
                if showArrow {
                    directionArrow(in: rect)
                }
            }
        }
    }

    // MARK: - Rows

    private func rowsLayer(insetRect: CGRect, scale: CGFloat) -> some View {
        let stripPt = CGFloat(room.plank.widthMM) * scale
        let firstPt = CGFloat(layout.firstRowWidthMM) * scale
        let lastPt = CGFloat(layout.lastRowWidthMM) * scale
        let jointPt = CGFloat(room.plank.lengthMM) * scale
        let staggerPt = CGFloat(max(layout.staggerOffsetMM, layout.lastPlankLengthMM)) * scale
        let rowsShape = PlankRowsShape(rowCount: max(layout.rowCount, 1),
                                       firstStripPt: firstPt > 0 ? firstPt : stripPt,
                                       stripPt: max(stripPt, 1),
                                       lastStripPt: lastPt > 0 ? lastPt : stripPt,
                                       jointSpacingPt: jointPt,
                                       staggerPt: staggerPt,
                                       horizontal: stripsHorizontal)

        return ZStack {
            // amber base
            Rectangle()
                .fill(AppColors.woodLight.opacity(scheme == .dark ? 0.35 : 0.45))
                .frame(width: insetRect.width, height: insetRect.height)
                .position(x: insetRect.midX, y: insetRect.midY)

            // narrow last row highlight
            if layout.isNarrowLastRow {
                narrowHighlight(insetRect: insetRect, lastPt: lastPt)
            }

            // joints + separators
            if showJoints {
                rowsShape
                    .path(in: insetRect)
                    .stroke(AppColors.wood.opacity(0.85), lineWidth: 1)
            }
        }
        .rotationEffect(room.direction == .diagonal ? .degrees(45) : .degrees(0),
                        anchor: .center)
    }

    private func narrowHighlight(insetRect: CGRect, lastPt: CGFloat) -> some View {
        Group {
            if stripsHorizontal {
                Rectangle()
                    .fill(AppColors.statusWarn.opacity(0.55))
                    .frame(width: insetRect.width, height: max(lastPt, 2))
                    .position(x: insetRect.midX, y: insetRect.maxY - lastPt / 2)
            } else {
                Rectangle()
                    .fill(AppColors.statusWarn.opacity(0.55))
                    .frame(width: max(lastPt, 2), height: insetRect.height)
                    .position(x: insetRect.maxX - lastPt / 2, y: insetRect.midY)
            }
        }
    }

    // MARK: - Arrow

    private func directionArrow(in rect: CGRect) -> some View {
        let size: CGFloat = min(rect.width, rect.height) * 0.22
        let angle: Double
        switch room.direction {
        case .towardsWindow: angle = 0
        case .alongLongWall: angle = stripsHorizontal ? 90 : 0
        case .diagonal: angle = 45
        }
        return ArrowShape()
            .stroke(AppColors.gap, style: StrokeStyle(lineWidth: 3, lineCap: .round, lineJoin: .round))
            .frame(width: size * 0.7, height: size)
            .rotationEffect(.degrees(angle))
            .position(x: rect.midX, y: rect.midY)
            .opacity(0.9)
    }

    // MARK: - Obstacles

    private func obstacleMarker(_ ob: Obstacle, in rect: CGRect) -> some View {
        let x = rect.minX + CGFloat(ob.posX) * rect.width
        let y = rect.minY + CGFloat(ob.posY) * rect.height
        return ZStack {
            Circle().fill(AppColors.orange.opacity(0.22)).frame(width: 26, height: 26)
            Image(systemName: ob.type.iconName)
                .font(.system(size: 11, weight: .bold))
                .foregroundColor(AppColors.orange)
        }
        .position(x: x, y: y)
    }
}

// MARK: - Path inset helpers

private extension Path {
    /// Used as a clip mask for the rows layer.
    func asInsetClip(rect: CGRect) -> some Shape {
        StaticPathShape(path: self)
    }
}

/// Wraps a precomputed Path as a Shape (for clipping).
struct StaticPathShape: Shape {
    let path: Path
    func path(in rect: CGRect) -> Path { path }
}
