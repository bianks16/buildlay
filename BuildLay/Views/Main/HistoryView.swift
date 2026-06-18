//
//  HistoryView.swift
//  BuildLay
//
//  Screen 16 — History feed of room/layout events.
//

import SwiftUI

struct HistoryView: View {
    @EnvironmentObject private var store: AppStore
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        ZStack {
            AppColors.appBackground(scheme).edgesIgnoringSafeArea(.all)
            if store.history.isEmpty {
                emptyState
            } else {
                ScrollView {
                    VStack(spacing: 10) {
                        ForEach(store.history) { event in
                            row(event)
                        }
                    }
                    .padding(16)
                }
            }
        }
        .navigationTitle("History")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                if !store.history.isEmpty {
                    Button("Clear") { store.clearHistory() }
                        .foregroundColor(AppColors.statusDefect)
                }
            }
        }
    }

    private func row(_ event: HistoryEvent) -> some View {
        HStack(spacing: 12) {
            ZStack {
                Circle().fill(AppColors.primary.opacity(0.14)).frame(width: 40, height: 40)
                Image(systemName: event.iconName).foregroundColor(AppColors.primary).font(.system(size: 16))
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(event.action).font(AppFont.bodyMedium()).foregroundColor(AppColors.primaryText(scheme))
                Text("\(event.roomName)\(event.detail.isEmpty ? "" : " · \(event.detail)")")
                    .font(AppFont.micro()).foregroundColor(AppColors.secondaryText(scheme))
            }
            Spacer()
            Text(relativeDate(event.date)).font(AppFont.micro()).foregroundColor(AppColors.mutedText(scheme))
        }
        .padding(12)
        .background(AppColors.surface(scheme))
        .cornerRadius(12)
        .overlay(RoundedRectangle(cornerRadius: 12).stroke(AppColors.cardBorder(scheme), lineWidth: 1))
    }

    private func relativeDate(_ date: Date) -> String {
        let f = DateFormatter()
        f.dateFormat = "MMM d, HH:mm"
        return f.string(from: date)
    }

    private var emptyState: some View {
        VStack(spacing: 12) {
            Image(systemName: "clock.arrow.circlepath").font(.system(size: 50)).foregroundColor(AppColors.primary.opacity(0.5))
            Text("No activity yet").font(AppFont.title2()).foregroundColor(AppColors.primaryText(scheme))
            Text("Adding rooms and laying out floors will show up here.")
                .font(AppFont.callout()).foregroundColor(AppColors.secondaryText(scheme)).multilineTextAlignment(.center)
        }.padding(40)
    }
}
