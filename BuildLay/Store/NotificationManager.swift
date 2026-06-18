//
//  NotificationManager.swift
//  BuildLay
//
//  Real UNUserNotificationCenter scheduling for the Reminders screen.
//

import Foundation
import UserNotifications
import Combine

final class NotificationManager: ObservableObject {
    @Published var authorized: Bool = false
    @Published var pendingIDs: Set<String> = []

    private let center = UNUserNotificationCenter.current()

    func refreshAuthorization() {
        center.getNotificationSettings { [weak self] settings in
            DispatchQueue.main.async {
                self?.authorized = settings.authorizationStatus == .authorized
                    || settings.authorizationStatus == .provisional
            }
        }
        center.getPendingNotificationRequests { [weak self] requests in
            DispatchQueue.main.async {
                self?.pendingIDs = Set(requests.map { $0.identifier })
            }
        }
    }

    /// Lazily request authorization (never at launch).
    func requestAuthorization(completion: @escaping (Bool) -> Void) {
        center.requestAuthorization(options: [.alert, .sound, .badge]) { [weak self] granted, _ in
            DispatchQueue.main.async {
                self?.authorized = granted
                completion(granted)
            }
        }
    }

    func schedule(_ reminder: Reminder) {
        let content = UNMutableNotificationContent()
        content.title = reminder.title
        content.body = reminder.body
        content.sound = .default

        let interval = max(reminder.fireDate.timeIntervalSinceNow, 1)
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: interval, repeats: false)
        let request = UNNotificationRequest(identifier: reminder.id.uuidString,
                                            content: content, trigger: trigger)
        center.add(request) { [weak self] _ in
            DispatchQueue.main.async { self?.pendingIDs.insert(reminder.id.uuidString) }
        }
    }

    func cancel(_ reminder: Reminder) {
        center.removePendingNotificationRequests(withIdentifiers: [reminder.id.uuidString])
        pendingIDs.remove(reminder.id.uuidString)
    }

    func cancelAll() {
        center.removeAllPendingNotificationRequests()
        pendingIDs.removeAll()
    }

    /// Ensure a reminder's scheduled state matches its enabled flag.
    func sync(_ reminder: Reminder) {
        if reminder.isEnabled && reminder.fireDate > Date() {
            schedule(reminder)
        } else {
            cancel(reminder)
        }
    }
}
