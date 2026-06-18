//
//  RemindersView.swift
//  BuildLay
//
//  Screen 17 — Reminders backed by real UNUserNotificationCenter.
//

import SwiftUI

struct RemindersView: View {
    @EnvironmentObject private var store: AppStore
    @EnvironmentObject private var notifications: NotificationManager
    @Environment(\.colorScheme) private var scheme

    @State private var showAdd = false

    private let templates: [(String, String, String, String)] = [
        ("acclimation", "Acclimation complete", "The boards have acclimated — ready to lay.", "clock"),
        ("moisture", "Check subfloor moisture", "Re-test the subfloor moisture before laying.", "drop"),
        ("buyPack", "Buy another pack", "You may be short — pick up an extra pack.", "shippingbox"),
        ("gap", "Leave the expansion gap", "Remember spacers around the whole perimeter.", "arrow.left.and.right")
    ]

    var body: some View {
        ZStack {
            AppColors.appBackground(scheme).edgesIgnoringSafeArea(.all)
            ScrollView {
                VStack(spacing: 14) {
                    authCard
                    addCard
                    if store.reminders.isEmpty {
                        Text("No reminders scheduled.").font(AppFont.caption())
                            .foregroundColor(AppColors.mutedText(scheme)).padding(.top, 8)
                    } else {
                        ForEach(store.reminders.sorted { $0.fireDate < $1.fireDate }) { reminder in
                            reminderRow(reminder)
                        }
                    }
                }
                .padding(16)
            }
        }
        .navigationTitle("Reminders")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear { notifications.refreshAuthorization() }
        .sheet(isPresented: $showAdd) {
            AddReminderSheet(templates: templates) { reminder in
                store.addReminder(reminder)
                notifications.requestAuthorization { granted in
                    if granted { notifications.sync(reminder) }
                }
            }
            .environmentObject(store)
        }
    }

    private var authCard: some View {
        AppCard {
            HStack(spacing: 12) {
                Image(systemName: notifications.authorized ? "bell.fill" : "bell.slash")
                    .foregroundColor(notifications.authorized ? AppColors.statusOK : AppColors.statusWarn)
                VStack(alignment: .leading, spacing: 2) {
                    Text(notifications.authorized ? "Notifications enabled" : "Notifications off")
                        .font(AppFont.bodyMedium()).foregroundColor(AppColors.primaryText(scheme))
                    Text(notifications.authorized ? "Reminders will alert you." : "Tap to allow alerts.")
                        .font(AppFont.micro()).foregroundColor(AppColors.secondaryText(scheme))
                }
                Spacer()
                if !notifications.authorized {
                    Button("Enable") { notifications.requestAuthorization { _ in } }
                        .font(AppFont.caption()).foregroundColor(AppColors.primary)
                }
            }
        }
    }

    private var addCard: some View {
        Button { showAdd = true } label: {
            HStack {
                Image(systemName: "plus.circle.fill")
                Text("New reminder").font(AppFont.bodyMedium())
                Spacer()
            }
            .padding(14)
            .background(AppColors.primary.opacity(0.12))
            .foregroundColor(AppColors.primary)
            .cornerRadius(14)
        }
    }

    private func reminderRow(_ reminder: Reminder) -> some View {
        AppCard {
            HStack(spacing: 12) {
                Image(systemName: iconFor(reminder.kind)).foregroundColor(AppColors.primary).frame(width: 26)
                VStack(alignment: .leading, spacing: 3) {
                    Text(reminder.title).font(AppFont.bodyMedium()).foregroundColor(AppColors.primaryText(scheme))
                    Text(dateText(reminder.fireDate)).font(AppFont.micro()).foregroundColor(AppColors.secondaryText(scheme))
                }
                Spacer()
                Toggle("", isOn: Binding(
                    get: { reminder.isEnabled },
                    set: { newVal in
                        var r = reminder; r.isEnabled = newVal
                        store.updateReminder(r)
                        if newVal { notifications.requestAuthorization { ok in if ok { notifications.sync(r) } } }
                        else { notifications.cancel(r) }
                    }))
                    .labelsHidden()
                    .toggleStyle(SwitchToggleStyle(tint: AppColors.primary))
                Button { delete(reminder) } label: {
                    Image(systemName: "trash").foregroundColor(AppColors.statusDefect)
                }
            }
        }
    }

    private func iconFor(_ kind: String) -> String {
        templates.first { $0.0 == kind }?.3 ?? "bell"
    }

    private func dateText(_ date: Date) -> String {
        let f = DateFormatter(); f.dateFormat = "EEE, MMM d · HH:mm"
        let base = f.string(from: date)
        return date < Date() ? base + " (passed)" : base
    }

    private func delete(_ reminder: Reminder) {
        notifications.cancel(reminder)
        store.deleteReminder(id: reminder.id)
    }
}

struct AddReminderSheet: View {
    @EnvironmentObject private var store: AppStore
    @Environment(\.colorScheme) private var scheme
    @Environment(\.presentationMode) private var presentation
    let templates: [(String, String, String, String)]
    let onAdd: (Reminder) -> Void

    @State private var selectedIndex = 0
    @State private var date = Date().addingTimeInterval(3600)

    var body: some View {
        NavigationView {
            ZStack {
                AppColors.appBackground(scheme).edgesIgnoringSafeArea(.all)
                ScrollView {
                    VStack(spacing: 16) {
                        AppCard {
                            VStack(alignment: .leading, spacing: 10) {
                                SectionHeader(title: "Type", systemImage: "bell.badge")
                                ForEach(0..<templates.count, id: \.self) { i in
                                    Button { selectedIndex = i } label: {
                                        HStack {
                                            Image(systemName: templates[i].3).foregroundColor(AppColors.primary).frame(width: 24)
                                            Text(templates[i].1).font(AppFont.body()).foregroundColor(AppColors.primaryText(scheme))
                                            Spacer()
                                            if i == selectedIndex { Image(systemName: "checkmark.circle.fill").foregroundColor(AppColors.primary) }
                                        }
                                        .padding(.vertical, 6)
                                    }
                                    .buttonStyle(PlainButtonStyle())
                                }
                            }
                        }
                        AppCard {
                            VStack(alignment: .leading, spacing: 10) {
                                SectionHeader(title: "When", systemImage: "calendar")
                                DatePicker("", selection: $date, in: Date()...)
                                    .labelsHidden()
                                    .datePickerStyle(GraphicalDatePickerStyle())
                                    .accentColor(AppColors.primary)
                            }
                        }
                        PrimaryButton(title: "Schedule reminder", systemImage: "checkmark") {
                            let t = templates[selectedIndex]
                            onAdd(Reminder(title: t.1, body: t.2, fireDate: date, kind: t.0))
                            presentation.wrappedValue.dismiss()
                        }
                    }
                    .padding(16)
                }
            }
            .navigationTitle("New Reminder")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") { presentation.wrappedValue.dismiss() }
                        .foregroundColor(AppColors.secondaryText(scheme))
                }
            }
        }
        .navigationViewStyle(StackNavigationViewStyle())
    }
}
