//
//  AppStore.swift
//  BuildLay
//
//  App-wide ObservableObject: projects, rooms, history, reminders, settings.
//

import Foundation
import Combine
import SwiftUI

final class AppStore: ObservableObject {
    @Published var projects: [Project]
    @Published var history: [HistoryEvent]
    @Published var reminders: [Reminder]
    @Published var customPlanks: [PlankPreset]
    @Published var laborRatePerM2: Double

    @Published var currentProjectID: UUID?
    @Published var currentRoomID: UUID?

    // Settings persisted via UserDefaults but published for app-wide reactivity.
    @Published var unit: MeasurementUnit { didSet { defaults.set(unit.rawValue, forKey: "unit"); persist() } }
    @Published var currency: Currency { didSet { defaults.set(currency.rawValue, forKey: "currency"); persist() } }

    private let defaults = UserDefaults.standard
    private let store = PersistenceController.shared
    private var saveCancellable: AnyCancellable?
    private let saveSubject = PassthroughSubject<Void, Never>()

    init() {
        let state = PersistenceController.shared.load()
        self.projects = state.projects
        self.history = state.history
        self.reminders = state.reminders
        self.customPlanks = state.customPlanks
        self.laborRatePerM2 = state.laborRatePerM2

        let u = defaults.string(forKey: "unit").flatMap(MeasurementUnit.init) ?? .metric
        let c = defaults.string(forKey: "currency").flatMap(Currency.init) ?? .usd
        self.unit = u
        self.currency = c

        if projects.isEmpty {
            let p = Project(name: "My Project")
            self.projects = [p]
        }
        self.currentProjectID = projects.first?.id
        self.currentRoomID = projects.first?.rooms.first?.id

        // Debounced autosave.
        saveCancellable = saveSubject
            .debounce(for: .milliseconds(400), scheduler: RunLoop.main)
            .sink { [weak self] in self?.writeState() }
    }

    var formatter: UnitFormatter { UnitFormatter(unit: unit, currency: currency) }

    var allPlanks: [PlankPreset] { PlankPreset.presets + customPlanks }

    // MARK: - Current selection

    var currentProject: Project? {
        get { projects.first { $0.id == currentProjectID } }
        set {
            guard let newValue = newValue,
                  let idx = projects.firstIndex(where: { $0.id == newValue.id }) else { return }
            projects[idx] = newValue
            persist()
        }
    }

    var currentRoom: Room? {
        guard let pid = currentProjectID,
              let proj = projects.first(where: { $0.id == pid }) else { return nil }
        return proj.rooms.first { $0.id == currentRoomID }
    }

    func room(id: UUID) -> Room? {
        for p in projects {
            if let r = p.rooms.first(where: { $0.id == id }) { return r }
        }
        return nil
    }

    /// A live binding to a room in the store; writes persist immediately.
    func roomBinding(_ id: UUID) -> Binding<Room> {
        Binding(
            get: { [weak self] in self?.room(id: id) ?? Room(name: "—") },
            set: { [weak self] newValue in self?.updateRoom(newValue) }
        )
    }

    // MARK: - Mutations

    func addRoom(_ room: Room) {
        guard let pid = currentProjectID ?? projects.first?.id,
              let idx = projects.firstIndex(where: { $0.id == pid }) else { return }
        projects[idx].rooms.append(room)
        projects[idx].updatedAt = Date()
        currentRoomID = room.id
        log(roomName: room.name, action: "Room Added",
            detail: "\(formatter.area(m2: room.netAreaM2)) · \(room.floorType.title)")
        persist()
    }

    func updateRoom(_ room: Room) {
        for pIdx in projects.indices {
            if let rIdx = projects[pIdx].rooms.firstIndex(where: { $0.id == room.id }) {
                var updated = room
                updated.updatedAt = Date()
                projects[pIdx].rooms[rIdx] = updated
                projects[pIdx].updatedAt = Date()
                persist()
                return
            }
        }
    }

    func deleteRoom(id: UUID) {
        for pIdx in projects.indices {
            if let rIdx = projects[pIdx].rooms.firstIndex(where: { $0.id == id }) {
                let name = projects[pIdx].rooms[rIdx].name
                projects[pIdx].rooms.remove(at: rIdx)
                if currentRoomID == id { currentRoomID = projects[pIdx].rooms.first?.id }
                log(roomName: name, action: "Room Removed")
                persist()
                return
            }
        }
    }

    func setStatus(_ status: RoomStatus, for roomID: UUID) {
        guard var r = room(id: roomID) else { return }
        r.status = status
        updateRoom(r)
        let action: String
        switch status {
        case .finished: action = "Floor Finished"
        case .inProgress: action = "Laid Out"
        case .planning: action = "Updated"
        }
        log(roomName: r.name, action: action)
    }

    // MARK: - Projects

    func addProject(name: String) {
        let p = Project(name: name.isEmpty ? "Project \(projects.count + 1)" : name)
        projects.append(p)
        currentProjectID = p.id
        currentRoomID = nil
        persist()
    }

    func renameCurrentProject(_ name: String) {
        guard let pid = currentProjectID,
              let idx = projects.firstIndex(where: { $0.id == pid }) else { return }
        projects[idx].name = name
        persist()
    }

    // MARK: - Planks

    func addCustomPlank(_ plank: PlankPreset) {
        customPlanks.append(plank)
        persist()
    }

    func deleteCustomPlank(id: UUID) {
        customPlanks.removeAll { $0.id == id }
        persist()
    }

    // MARK: - History

    func log(roomName: String, action: String, detail: String = "") {
        history.insert(HistoryEvent(roomName: roomName, action: action, detail: detail), at: 0)
        if history.count > 200 { history = Array(history.prefix(200)) }
    }

    func clearHistory() {
        history.removeAll()
        persist()
    }

    // MARK: - Reminders

    func addReminder(_ reminder: Reminder) {
        reminders.append(reminder)
        persist()
    }

    func updateReminder(_ reminder: Reminder) {
        if let idx = reminders.firstIndex(where: { $0.id == reminder.id }) {
            reminders[idx] = reminder
            persist()
        }
    }

    func deleteReminder(id: UUID) {
        reminders.removeAll { $0.id == id }
        persist()
    }

    // MARK: - Persistence

    func persist() { saveSubject.send() }

    private func writeState() {
        let state = PersistedState(projects: projects, history: history,
                                   reminders: reminders, customPlanks: customPlanks,
                                   laborRatePerM2: laborRatePerM2)
        store.save(state)
    }

    var snapshotState: PersistedState {
        PersistedState(projects: projects, history: history, reminders: reminders,
                       customPlanks: customPlanks, laborRatePerM2: laborRatePerM2)
    }

    func resetAll() {
        projects = [Project(name: "My Project")]
        history = []
        reminders = []
        customPlanks = []
        currentProjectID = projects.first?.id
        currentRoomID = nil
        persist()
    }
}
