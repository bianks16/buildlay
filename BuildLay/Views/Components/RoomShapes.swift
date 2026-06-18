//
//  RoomShapes.swift
//  BuildLay
//
//  iOS-14-safe Shapes for the top-view room drawing and the splash.
//

import SwiftUI

/// Room outline — rectangle or L-shape (missing bottom-right corner notch).
struct RoomOutlineShape: Shape {
    var isLShaped: Bool
    var notchWidthFrac: CGFloat   // 0...1 of width
    var notchLengthFrac: CGFloat  // 0...1 of length

    func path(in rect: CGRect) -> Path {
        var p = Path()
        if !isLShaped {
            p.addRect(rect)
            return p
        }
        let nw = rect.width * min(max(notchWidthFrac, 0.1), 0.9)
        let nl = rect.height * min(max(notchLengthFrac, 0.1), 0.9)
        p.move(to: CGPoint(x: rect.minX, y: rect.minY))
        p.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
        p.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY - nl))
        p.addLine(to: CGPoint(x: rect.maxX - nw, y: rect.maxY - nl))
        p.addLine(to: CGPoint(x: rect.maxX - nw, y: rect.maxY))
        p.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        p.closeSubpath()
        return p
    }
}

/// Upward-pointing arrow (rotated by the caller for other directions).
struct ArrowShape: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        let cx = rect.midX
        let topY = rect.minY
        let botY = rect.maxY
        let headW = rect.width * 0.6
        let headH = rect.height * 0.42
        // shaft
        p.move(to: CGPoint(x: cx, y: botY))
        p.addLine(to: CGPoint(x: cx, y: topY + headH * 0.6))
        // arrow head
        p.move(to: CGPoint(x: cx, y: topY))
        p.addLine(to: CGPoint(x: cx - headW / 2, y: topY + headH))
        p.move(to: CGPoint(x: cx, y: topY))
        p.addLine(to: CGPoint(x: cx + headW / 2, y: topY + headH))
        return p
    }
}

/// Plank strips + staggered end joints, drawn inside `rect`.
/// Strips stack across the room's "across" dimension; joints repeat along plank length.
struct PlankRowsShape: Shape {
    var rowCount: Int
    var firstStripPt: CGFloat       // first strip thickness (points)
    var stripPt: CGFloat            // full strip thickness (points)
    var lastStripPt: CGFloat        // last strip thickness (points)
    var jointSpacingPt: CGFloat     // plank length in points
    var staggerPt: CGFloat
    var horizontal: Bool            // true: strips are horizontal bands

    func path(in rect: CGRect) -> Path {
        var p = Path()
        guard rowCount > 0, stripPt > 0 else { return p }

        // Build cumulative strip boundaries along the "across" axis.
        var positions: [CGFloat] = [0]
        var cursor: CGFloat = 0
        for i in 0..<rowCount {
            let thickness: CGFloat
            if i == 0 { thickness = firstStripPt }
            else if i == rowCount - 1 { thickness = lastStripPt }
            else { thickness = stripPt }
            cursor += thickness
            positions.append(cursor)
        }

        let acrossLen = horizontal ? rect.height : rect.width
        let alongLen = horizontal ? rect.width : rect.height

        // Strip separator lines.
        for (idx, pos) in positions.enumerated() where idx > 0 && idx < positions.count {
            let c = min(pos, acrossLen)
            if horizontal {
                p.move(to: CGPoint(x: rect.minX, y: rect.minY + c))
                p.addLine(to: CGPoint(x: rect.maxX, y: rect.minY + c))
            } else {
                p.move(to: CGPoint(x: rect.minX + c, y: rect.minY))
                p.addLine(to: CGPoint(x: rect.minX + c, y: rect.maxY))
            }
        }

        // Staggered end joints inside each strip.
        guard jointSpacingPt > 4 else { return p }
        for i in 0..<rowCount {
            let startAcross = positions[i]
            let endAcross = min(positions[i + 1], acrossLen)
            let offset = (CGFloat(i) * staggerPt).truncatingRemainder(dividingBy: jointSpacingPt)
            var jpos = offset
            while jpos < alongLen {
                if jpos > 2 {
                    if horizontal {
                        p.move(to: CGPoint(x: rect.minX + jpos, y: rect.minY + startAcross))
                        p.addLine(to: CGPoint(x: rect.minX + jpos, y: rect.minY + endAcross))
                    } else {
                        p.move(to: CGPoint(x: rect.minX + startAcross, y: rect.minY + jpos))
                        p.addLine(to: CGPoint(x: rect.minX + endAcross, y: rect.minY + jpos))
                    }
                }
                jpos += jointSpacingPt
            }
        }
        return p
    }
}
