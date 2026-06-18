//
//  CoreModels.swift
//  BuildLay
//
//  Root aggregates: Project and Room.
//

import Foundation

// MARK: - Room

struct Room: Identifiable, Codable, Hashable {
    var id: UUID
    var name: String
    var widthMM: Double            // X — across the rows
    var lengthMM: Double           // Y — along plank length
    var shape: RoomShape
    /// For L-shaped rooms: the missing-corner notch dimensions (mm).
    var notchWidthMM: Double
    var notchLengthMM: Double

    var floorType: FloorType
    var direction: Direction
    var subfloor: Subfloor
    var plank: PlankPreset

    /// User override of the perimeter gap; nil = use engine suggestion.
    var gapOverrideMM: Double?
    /// User override of the first-row width to fix a narrow last row; nil = full plank.
    var firstRowOverrideMM: Double?

    var offcutReuseEnabled: Bool
    var status: RoomStatus

    var obstacles: [Obstacle]
    var thresholds: [Threshold]
    var defects: [DefectNote]
    var photos: [PhotoRef]

    var acclimationStart: Date?
    var createdAt: Date
    var updatedAt: Date

    init(id: UUID = UUID(),
         name: String,
         widthMM: Double = 3200,
         lengthMM: Double = 4100,
         shape: RoomShape = .rectangular,
         notchWidthMM: Double = 1000,
         notchLengthMM: Double = 1000,
         floorType: FloorType = .laminate,
         direction: Direction = .towardsWindow,
         subfloor: Subfloor = .concrete,
         plank: PlankPreset = .default,
         gapOverrideMM: Double? = nil,
         firstRowOverrideMM: Double? = nil,
         offcutReuseEnabled: Bool = true,
         status: RoomStatus = .planning,
         obstacles: [Obstacle] = [],
         thresholds: [Threshold] = [],
         defects: [DefectNote] = [],
         photos: [PhotoRef] = [],
         acclimationStart: Date? = nil,
         createdAt: Date = Date(),
         updatedAt: Date = Date()) {
        self.id = id
        self.name = name
        self.widthMM = widthMM
        self.lengthMM = lengthMM
        self.shape = shape
        self.notchWidthMM = notchWidthMM
        self.notchLengthMM = notchLengthMM
        self.floorType = floorType
        self.direction = direction
        self.subfloor = subfloor
        self.plank = plank
        self.gapOverrideMM = gapOverrideMM
        self.firstRowOverrideMM = firstRowOverrideMM
        self.offcutReuseEnabled = offcutReuseEnabled
        self.status = status
        self.obstacles = obstacles
        self.thresholds = thresholds
        self.defects = defects
        self.photos = photos
        self.acclimationStart = acclimationStart
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }

    // MARK: Derived geometry

    /// Bounding-box area in m².
    var boundingAreaM2: Double {
        (widthMM / 1000.0) * (lengthMM / 1000.0)
    }

    /// Net floor area in m² (subtracts the L-shape notch when applicable).
    var netAreaM2: Double {
        guard shape == .lShaped else { return boundingAreaM2 }
        let notch = (min(notchWidthMM, widthMM) / 1000.0) * (min(notchLengthMM, lengthMM) / 1000.0)
        return max(boundingAreaM2 - notch, 0.1)
    }

    var perimeterMeters: Double {
        // L-shaped perimeter equals the bounding rectangle perimeter (notch adds equal in/out runs).
        2.0 * (widthMM + lengthMM) / 1000.0
    }

    var doorOpeningsMeters: Double {
        thresholds.reduce(0) { $0 + $1.widthMM / 1000.0 }
    }

    static func sample(name: String) -> Room {
        Room(name: name)
    }
}

// MARK: - Project

struct Project: Identifiable, Codable, Hashable {
    var id: UUID
    var name: String
    var rooms: [Room]
    var laborRatePerM2: Double
    var createdAt: Date
    var updatedAt: Date

    init(id: UUID = UUID(),
         name: String,
         rooms: [Room] = [],
         laborRatePerM2: Double = 12,
         createdAt: Date = Date(),
         updatedAt: Date = Date()) {
        self.id = id
        self.name = name
        self.rooms = rooms
        self.laborRatePerM2 = laborRatePerM2
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }

    var totalAreaM2: Double { rooms.reduce(0) { $0 + $1.netAreaM2 } }
}
