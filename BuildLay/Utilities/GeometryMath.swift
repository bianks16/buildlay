//
//  GeometryMath.swift
//  BuildLay
//
//  Shared geometry helpers for the top-view room drawing.
//

import CoreGraphics

enum GeometryMath {

    /// Fit a room (mm) inside a canvas, preserving aspect ratio and centering.
    /// Returns the drawing rect and the scale (points per mm).
    static func fitRect(roomWidthMM: Double, roomLengthMM: Double,
                        into size: CGSize, padding: CGFloat) -> (rect: CGRect, scale: CGFloat) {
        let availW = max(size.width - padding * 2, 1)
        let availH = max(size.height - padding * 2, 1)
        guard roomWidthMM > 0, roomLengthMM > 0 else {
            return (CGRect(x: padding, y: padding, width: availW, height: availH), 1)
        }

        let scaleX = availW / CGFloat(roomWidthMM)
        let scaleY = availH / CGFloat(roomLengthMM)
        let scale = min(scaleX, scaleY)

        let w = CGFloat(roomWidthMM) * scale
        let h = CGFloat(roomLengthMM) * scale
        let x = (size.width - w) / 2
        let y = (size.height - h) / 2
        return (CGRect(x: x, y: y, width: w, height: h), scale)
    }
}
