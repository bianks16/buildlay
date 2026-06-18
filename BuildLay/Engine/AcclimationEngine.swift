//
//  AcclimationEngine.swift
//  BuildLay
//
//  Acclimation clock: required hours vs elapsed, gating "ready to lay".
//

import Foundation

enum AcclimationEngine {

    static func status(for room: Room, now: Date = Date()) -> AcclimationStatus {
        let required = room.floorType.rules.acclimationHours

        guard let start = room.acclimationStart else {
            return AcclimationStatus(
                requiredHours: required,
                elapsedHours: 0,
                isReady: false,
                hasStarted: false,
                readyDate: nil,
                remaining: Double(required) * 3600)
        }

        let elapsed = now.timeIntervalSince(start) / 3600.0
        let ready = elapsed >= Double(required)
        let readyDate = start.addingTimeInterval(Double(required) * 3600)
        let remaining = max(readyDate.timeIntervalSince(now), 0)

        return AcclimationStatus(
            requiredHours: required,
            elapsedHours: max(elapsed, 0),
            isReady: ready,
            hasStarted: true,
            readyDate: readyDate,
            remaining: remaining)
    }
}
