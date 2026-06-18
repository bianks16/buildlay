//
//  ReportsView.swift
//  BuildLay
//
//  Screen 15 — Reports. Project spec + PDF export.
//

import SwiftUI
import UIKit

struct ReportsView: View {
    @EnvironmentObject private var store: AppStore
    @Environment(\.colorScheme) private var scheme

    @State private var shareURL: URL?
    @State private var showShare = false

    var body: some View {
        NavigationView {
            ZStack {
                AppColors.appBackground(scheme).edgesIgnoringSafeArea(.all)
                if let project = store.currentProject { content(project) }
                else { Text("No project").foregroundColor(AppColors.secondaryText(scheme)) }
            }
            .navigationTitle("Reports")
            .navigationBarTitleDisplayMode(.inline)
            .sheet(isPresented: $showShare) {
                if let url = shareURL { ShareSheet(items: [url]) }
            }
        }
        .navigationViewStyle(StackNavigationViewStyle())
    }

    private func content(_ project: Project) -> some View {
        ScrollView {
            VStack(spacing: 16) {
                AppCard {
                    VStack(alignment: .leading, spacing: 8) {
                        Text(project.name).font(AppFont.title2()).foregroundColor(AppColors.primaryText(scheme))
                        Text("\(project.rooms.count) room(s) · \(store.formatter.area(m2: project.totalAreaM2))")
                            .font(AppFont.caption()).foregroundColor(AppColors.secondaryText(scheme))
                    }
                }

                ForEach(project.rooms) { room in
                    reportRow(room)
                }

                PrimaryButton(title: "Export PDF", systemImage: "square.and.arrow.up") {
                    exportPDF(project)
                }
                .disabled(project.rooms.isEmpty)

                Text("Estimates only — verify on site before purchasing.")
                    .font(AppFont.micro()).foregroundColor(AppColors.mutedText(scheme))
            }
            .padding(16)
        }
    }

    private func reportRow(_ room: Room) -> some View {
        let calc = RoomCalc(room: room)
        return AppCard {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text(room.name).font(AppFont.headline()).foregroundColor(AppColors.primaryText(scheme))
                    Spacer()
                    Chip(text: room.status.title, color: statusColor(room.status))
                }
                specLine("Floor", "\(room.floorType.title) · \(room.plank.dimensionText)")
                specLine("Layout", "\(calc.layout.rowCount) rows · last \(Int(calc.layout.lastRowWidthMM)) mm · gap \(Int(calc.resolvedGapMM)) mm")
                specLine("Board", "\(calc.quantity.packsNeeded) packs · \(store.formatter.percent(calc.quantity.effectiveWastePercent)) waste")
                specLine("Underlay", calc.accessories.underlayAreaM2 > 0 ? store.formatter.area(m2: calc.accessories.underlayAreaM2) : "—")
                specLine("Skirting", String(format: "%.1f m (%d pcs)", calc.accessories.skirtingLengthM, calc.accessories.skirtingPieces))
                if calc.layout.isNarrowLastRow {
                    Text("⚠︎ Narrow last row — consider shifting the start.")
                        .font(AppFont.micro()).foregroundColor(AppColors.statusWarn)
                }
            }
        }
    }

    private func specLine(_ label: String, _ value: String) -> some View {
        HStack(alignment: .top) {
            Text(label).font(AppFont.caption()).foregroundColor(AppColors.secondaryText(scheme)).frame(width: 70, alignment: .leading)
            Text(value).font(AppFont.caption()).foregroundColor(AppColors.primaryText(scheme))
            Spacer()
        }
    }

    private func statusColor(_ s: RoomStatus) -> Color {
        switch s {
        case .finished: return AppColors.statusOK
        case .inProgress: return AppColors.primary
        case .planning: return AppColors.statusWarn
        }
    }

    private func exportPDF(_ project: Project) {
        let renderer = PDFReportRenderer(formatter: store.formatter)
        if let url = renderer.makeReport(project: project) {
            shareURL = url
            showShare = true
        }
    }
}

struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]
    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }
    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}
