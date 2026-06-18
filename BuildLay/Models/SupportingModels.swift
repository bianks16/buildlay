//
//  SupportingModels.swift
//  BuildLay
//
//  Smaller value types referenced by Room / Project.
//

import Foundation

// MARK: - Plank preset

struct PlankPreset: Identifiable, Codable, Hashable {
    var id: UUID
    var name: String
    var lengthMM: Double
    var widthMM: Double
    var thicknessMM: Double
    var areaPerPackM2: Double
    var planksPerPack: Int
    var pricePerPack: Double

    init(id: UUID = UUID(), name: String, lengthMM: Double, widthMM: Double,
         thicknessMM: Double, areaPerPackM2: Double, planksPerPack: Int, pricePerPack: Double) {
        self.id = id
        self.name = name
        self.lengthMM = lengthMM
        self.widthMM = widthMM
        self.thicknessMM = thicknessMM
        self.areaPerPackM2 = areaPerPackM2
        self.planksPerPack = planksPerPack
        self.pricePerPack = pricePerPack
    }

    var dimensionText: String {
        "\(Int(lengthMM)) × \(Int(widthMM)) mm"
    }

    /// Built-in presets offered in onboarding & settings.
    static let presets: [PlankPreset] = [
        PlankPreset(name: "Standard Laminate", lengthMM: 1285, widthMM: 192,
                    thicknessMM: 8, areaPerPackM2: 2.22, planksPerPack: 9, pricePerPack: 28),
        PlankPreset(name: "Wide Plank", lengthMM: 1200, widthMM: 240,
                    thicknessMM: 10, areaPerPackM2: 2.30, planksPerPack: 8, pricePerPack: 36),
        PlankPreset(name: "Narrow Strip", lengthMM: 1380, widthMM: 159,
                    thicknessMM: 8, areaPerPackM2: 1.98, planksPerPack: 9, pricePerPack: 24),
        PlankPreset(name: "Engineered Oak", lengthMM: 1820, widthMM: 189,
                    thicknessMM: 14, areaPerPackM2: 2.06, planksPerPack: 6, pricePerPack: 64),
        PlankPreset(name: "SPC Vinyl", lengthMM: 1220, widthMM: 180,
                    thicknessMM: 5, areaPerPackM2: 2.20, planksPerPack: 10, pricePerPack: 30)
    ]

    static var `default`: PlankPreset { presets[0] }
}

// MARK: - Obstacle

struct Obstacle: Identifiable, Codable, Hashable {
    var id: UUID
    var type: ObstacleType
    /// Normalized 0...1 position inside the room rectangle.
    var posX: Double
    var posY: Double
    var sizeMM: Double
    var count: Int
    var note: String

    init(id: UUID = UUID(), type: ObstacleType, posX: Double, posY: Double,
         sizeMM: Double, count: Int = 1, note: String = "") {
        self.id = id
        self.type = type
        self.posX = posX
        self.posY = posY
        self.sizeMM = sizeMM
        self.count = count
        self.note = note
    }
}

// MARK: - Threshold / door opening

struct Threshold: Identifiable, Codable, Hashable {
    var id: UUID
    var name: String
    var widthMM: Double
    var type: TransitionType

    init(id: UUID = UUID(), name: String, widthMM: Double, type: TransitionType) {
        self.id = id
        self.name = name
        self.widthMM = widthMM
        self.type = type
    }
}

// MARK: - Defect note

struct DefectNote: Identifiable, Codable, Hashable {
    var id: UUID
    var title: String
    var cause: String
    var detail: String
    var imageName: String?
    var date: Date

    init(id: UUID = UUID(), title: String, cause: String, detail: String,
         imageName: String? = nil, date: Date = Date()) {
        self.id = id
        self.title = title
        self.cause = cause
        self.detail = detail
        self.imageName = imageName
        self.date = date
    }

    static let commonCauses = [
        "Insufficient expansion gap",
        "Damp / wet subfloor",
        "Uneven subfloor",
        "No acclimation",
        "Locking edge damaged on install",
        "Heavy point load"
    ]
}

// MARK: - Photo progress

struct PhotoRef: Identifiable, Codable, Hashable {
    var id: UUID
    var stage: String          // Subfloor / Underlay / Rows / Finished
    var imageName: String
    var date: Date

    init(id: UUID = UUID(), stage: String, imageName: String, date: Date = Date()) {
        self.id = id
        self.stage = stage
        self.imageName = imageName
        self.date = date
    }

    static let stages = ["Subfloor", "Underlay", "Rows", "Finished"]
}

// MARK: - Accessory line

struct AccessoryLine: Identifiable, Codable, Hashable {
    var id: UUID
    var name: String
    var quantity: Double
    var unit: String
    var pricePerUnit: Double

    init(id: UUID = UUID(), name: String, quantity: Double, unit: String, pricePerUnit: Double = 0) {
        self.id = id
        self.name = name
        self.quantity = quantity
        self.unit = unit
        self.pricePerUnit = pricePerUnit
    }

    var lineTotal: Double { quantity * pricePerUnit }
}

// MARK: - Cost line

struct CostLine: Identifiable, Codable, Hashable {
    var id: UUID
    var label: String
    var quantity: Double
    var unit: String
    var unitPrice: Double

    init(id: UUID = UUID(), label: String, quantity: Double, unit: String, unitPrice: Double) {
        self.id = id
        self.label = label
        self.quantity = quantity
        self.unit = unit
        self.unitPrice = unitPrice
    }

    var total: Double { quantity * unitPrice }
}

// MARK: - History

struct HistoryEvent: Identifiable, Codable, Hashable {
    var id: UUID
    var roomName: String
    var action: String
    var detail: String
    var date: Date

    init(id: UUID = UUID(), roomName: String, action: String, detail: String = "", date: Date = Date()) {
        self.id = id
        self.roomName = roomName
        self.action = action
        self.detail = detail
        self.date = date
    }

    var iconName: String {
        switch action {
        case "Room Added": return "plus.square"
        case "Laid Out": return "square.grid.3x3"
        case "Underlay Done": return "rectangle.stack"
        case "Floor Finished": return "checkmark.seal"
        case "Defect Logged": return "exclamationmark.triangle"
        default: return "clock"
        }
    }
}

// MARK: - Reminder

struct Reminder: Identifiable, Codable, Hashable {
    var id: UUID
    var title: String
    var body: String
    var fireDate: Date
    var isEnabled: Bool
    var kind: String           // acclimation / moisture / buyPack / gap

    init(id: UUID = UUID(), title: String, body: String, fireDate: Date,
         isEnabled: Bool = true, kind: String) {
        self.id = id
        self.title = title
        self.body = body
        self.fireDate = fireDate
        self.isEnabled = isEnabled
        self.kind = kind
    }
}
