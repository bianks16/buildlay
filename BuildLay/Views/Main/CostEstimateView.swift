//
//  CostEstimateView.swift
//  BuildLay
//
//  Screen 11 — Cost Estimate. Board + accessories + labour per room.
//

import SwiftUI

struct CostEstimateView: View {
    @EnvironmentObject private var store: AppStore
    @Environment(\.colorScheme) private var scheme

    // Accessory unit prices (per the chosen currency).
    static let underlayPerM2 = 3.0
    static let skirtingPerPiece = 8.0
    static let transitionPerPiece = 12.0
    static let vaporPerM2 = 1.2

    var body: some View {
        NavigationView {
            ZStack {
                AppColors.appBackground(scheme).edgesIgnoringSafeArea(.all)
                ScrollView {
                    VStack(spacing: 16) {
                        labourCard

                        ForEach(store.currentProject?.rooms ?? []) { room in
                            roomCostCard(room)
                        }

                        if let project = store.currentProject {
                            totalCard(project)
                        }
                    }
                    .padding(16)
                }
            }
            .navigationTitle("Cost Estimate")
            .navigationBarTitleDisplayMode(.inline)
        }
        .navigationViewStyle(StackNavigationViewStyle())
    }

    private var labourCard: some View {
        AppCard {
            VStack(alignment: .leading, spacing: 10) {
                SectionHeader(title: "Labour rate", systemImage: "hammer")
                MMField(label: "Per m² (\(store.currency.symbol))",
                        value: Binding(get: { store.laborRatePerM2 },
                                       set: { store.laborRatePerM2 = $0; store.persist() }),
                        step: 1, range: 0...500, unitText: "/m²")
            }
        }
    }

    private func roomCostCard(_ room: Room) -> some View {
        let lines = costLines(for: room)
        let total = lines.reduce(0) { $0 + $1.total }
        return AppCard {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Text(room.name).font(AppFont.headline()).foregroundColor(AppColors.primaryText(scheme))
                    Spacer()
                    Text(store.formatter.money(total)).font(AppFont.headline()).foregroundColor(AppColors.wood)
                }
                ForEach(lines) { line in
                    HStack {
                        Text(line.label).font(AppFont.caption()).foregroundColor(AppColors.secondaryText(scheme))
                        Spacer()
                        Text("\(trimmed(line.quantity)) \(line.unit)")
                            .font(AppFont.micro()).foregroundColor(AppColors.mutedText(scheme))
                        Text(store.formatter.money(line.total))
                            .font(AppFont.caption()).foregroundColor(AppColors.primaryText(scheme))
                            .frame(width: 78, alignment: .trailing)
                    }
                }
            }
        }
    }

    private func totalCard(_ project: Project) -> some View {
        let grand = project.rooms.reduce(0.0) { sum, room in
            sum + costLines(for: room).reduce(0) { $0 + $1.total }
        }
        return AppCard {
            HStack {
                VStack(alignment: .leading, spacing: 3) {
                    Text("Project total").font(AppFont.bodyMedium()).foregroundColor(AppColors.primaryText(scheme))
                    Text("\(project.rooms.count) room(s) · \(store.formatter.area(m2: project.totalAreaM2))")
                        .font(AppFont.micro()).foregroundColor(AppColors.secondaryText(scheme))
                }
                Spacer()
                Text(store.formatter.money(grand)).font(AppFont.title()).foregroundColor(AppColors.statusOK)
            }
        }
    }

    func costLines(for room: Room) -> [CostLine] {
        let q = QuantityEngine.compute(for: room)
        let a = AccessoryEngine.compute(for: room)
        var lines: [CostLine] = []
        lines.append(CostLine(label: "Board (\(room.plank.name))", quantity: Double(q.packsNeeded),
                              unit: "packs", unitPrice: room.plank.pricePerPack))
        if a.underlayAreaM2 > 0 {
            lines.append(CostLine(label: "Underlay", quantity: a.underlayAreaM2, unit: "m²", unitPrice: Self.underlayPerM2))
        }
        if a.needsVaporBarrier {
            lines.append(CostLine(label: "Vapor barrier", quantity: a.vaporBarrierAreaM2, unit: "m²", unitPrice: Self.vaporPerM2))
        }
        if a.skirtingPieces > 0 {
            lines.append(CostLine(label: "Skirting", quantity: Double(a.skirtingPieces), unit: "pcs", unitPrice: Self.skirtingPerPiece))
        }
        if a.transitionStripCount > 0 {
            lines.append(CostLine(label: "Transition strips", quantity: Double(a.transitionStripCount), unit: "pcs", unitPrice: Self.transitionPerPiece))
        }
        lines.append(CostLine(label: "Labour", quantity: room.netAreaM2, unit: "m²", unitPrice: store.laborRatePerM2))
        return lines
    }

    private func trimmed(_ v: Double) -> String {
        v == v.rounded() ? String(Int(v)) : String(format: "%.1f", v)
    }
}
