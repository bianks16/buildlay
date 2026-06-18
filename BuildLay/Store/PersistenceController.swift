//
//  PersistenceController.swift
//  BuildLay
//
//  Codable JSON persistence to Application Support, plus backup/export helpers.
//

import Foundation

struct PersistedState: Codable {
    var projects: [Project]
    var history: [HistoryEvent]
    var reminders: [Reminder]
    var customPlanks: [PlankPreset]
    var laborRatePerM2: Double

    init(projects: [Project] = [], history: [HistoryEvent] = [],
         reminders: [Reminder] = [], customPlanks: [PlankPreset] = [],
         laborRatePerM2: Double = 12) {
        self.projects = projects
        self.history = history
        self.reminders = reminders
        self.customPlanks = customPlanks
        self.laborRatePerM2 = laborRatePerM2
    }
}

final class PersistenceController {
    static let shared = PersistenceController()

    private let fileName = "buildlay_state.json"

    private var fileURL: URL {
        let dir = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
            ?? FileManager.default.temporaryDirectory
        if !FileManager.default.fileExists(atPath: dir.path) {
            try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        }
        return dir.appendingPathComponent(fileName)
    }

    func load() -> PersistedState {
        guard let data = try? Data(contentsOf: fileURL),
              let state = try? JSONDecoder().decode(PersistedState.self, from: data) else {
            return PersistedState()
        }
        return state
    }

    func save(_ state: PersistedState) {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted]
        guard let data = try? encoder.encode(state) else { return }
        try? data.write(to: fileURL, options: .atomic)
    }

    /// Export the entire state as a JSON string (for the Settings backup screen).
    func exportJSON(_ state: PersistedState) -> String {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        guard let data = try? encoder.encode(state),
              let str = String(data: data, encoding: .utf8) else { return "{}" }
        return str
    }

    func exportFileURL(_ state: PersistedState) -> URL? {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("BuildLay-Backup.json")
        guard let data = try? JSONEncoder().encode(state) else { return nil }
        try? data.write(to: url, options: .atomic)
        return url
    }
}
