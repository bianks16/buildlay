//
//  SettingsView.swift
//  BuildLay
//
//  Screen 18 — Settings. Units, currency, plank presets, gap rules, theme, backup.
//

import SwiftUI

struct SettingsView: View {
    @EnvironmentObject private var store: AppStore
    @EnvironmentObject private var theme: ThemeManager
    @Environment(\.colorScheme) private var scheme

    @State private var showAddPlank = false
    @State private var showResetAlert = false
    @State private var shareURL: URL?
    @State private var showShare = false

    var body: some View {
        NavigationView {
            ZStack {
                AppColors.appBackground(scheme).edgesIgnoringSafeArea(.all)
                ScrollView {
                    VStack(spacing: 16) {
                        appearanceCard
                        unitsCard
                        planksCard
                        gapRulesCard
                        recordsCard
                        dataCard
                        aboutCard
                    }
                    .padding(16)
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .sheet(isPresented: $showAddPlank) { AddPlankSheet().environmentObject(store) }
            .sheet(isPresented: $showShare) { if let url = shareURL { ShareSheet(items: [url]) } }
            .alert(isPresented: $showResetAlert) {
                Alert(title: Text("Reset all data?"),
                      message: Text("Deletes all projects, rooms, history and reminders."),
                      primaryButton: .destructive(Text("Reset")) { store.resetAll() },
                      secondaryButton: .cancel())
            }
        }
        .navigationViewStyle(StackNavigationViewStyle())
    }

    private var appearanceCard: some View {
        AppCard {
            VStack(alignment: .leading, spacing: 12) {
                SectionHeader(title: "Appearance", systemImage: "paintpalette")
                SegmentedPicker(options: ThemeMode.allCases, selection: $theme.mode) { $0.title }
                Text("Theme applies instantly across the whole app.")
                    .font(AppFont.micro()).foregroundColor(AppColors.mutedText(scheme))
            }
        }
    }

    private var unitsCard: some View {
        AppCard {
            VStack(alignment: .leading, spacing: 12) {
                SectionHeader(title: "Units & currency", systemImage: "ruler")
                SegmentedPicker(options: MeasurementUnit.allCases, selection: $store.unit) { $0.shortTitle }
                HStack {
                    Text("Currency").font(AppFont.body()).foregroundColor(AppColors.primaryText(scheme))
                    Spacer()
                    Picker("", selection: $store.currency) {
                        ForEach(Currency.allCases) { Text($0.title).tag($0) }
                    }
                    .pickerStyle(MenuPickerStyle()).accentColor(AppColors.primary)
                }
            }
        }
    }

    private var planksCard: some View {
        AppCard {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    SectionHeader(title: "Plank presets", systemImage: "rectangle.stack")
                    Button { showAddPlank = true } label: { Image(systemName: "plus.circle.fill").foregroundColor(AppColors.primary) }
                }
                ForEach(store.allPlanks) { p in
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(p.name).font(AppFont.body()).foregroundColor(AppColors.primaryText(scheme))
                            Text("\(p.dimensionText) · \(store.formatter.area(m2: p.areaPerPackM2))/pack · \(store.formatter.money(p.pricePerPack))")
                                .font(AppFont.micro()).foregroundColor(AppColors.secondaryText(scheme))
                        }
                        Spacer()
                        if store.customPlanks.contains(where: { $0.id == p.id }) {
                            Button { store.deleteCustomPlank(id: p.id) } label: {
                                Image(systemName: "trash").foregroundColor(AppColors.statusDefect)
                            }
                        } else {
                            Text("built-in").font(AppFont.micro()).foregroundColor(AppColors.mutedText(scheme))
                        }
                    }
                    .padding(.vertical, 4)
                    Divider().background(AppColors.dividerColor(scheme))
                }
            }
        }
    }

    private var gapRulesCard: some View {
        AppCard {
            VStack(alignment: .leading, spacing: 10) {
                SectionHeader(title: "Gap rules", systemImage: "arrow.left.and.right")
                ForEach(FloorType.allCases) { ft in
                    let r = ft.rules
                    HStack {
                        Text(ft.shortTitle).font(AppFont.caption()).foregroundColor(AppColors.primaryText(scheme))
                            .frame(width: 90, alignment: .leading)
                        Text("gap \(Int(r.minGapMM))–\(Int(r.maxGapMM)) mm").font(AppFont.micro()).foregroundColor(AppColors.gap)
                        Spacer()
                        Text("\(r.acclimationHours) h").font(AppFont.micro()).foregroundColor(AppColors.wood)
                        if !r.underfloorHeatingAllowed {
                            Image(systemName: "thermometer.sun").font(.system(size: 11)).foregroundColor(AppColors.statusDefect)
                        }
                    }
                    .padding(.vertical, 3)
                }
                Text("Acclimation hours and the heating warning are applied automatically.")
                    .font(AppFont.micro()).foregroundColor(AppColors.mutedText(scheme))
            }
        }
    }

    private var recordsCard: some View {
        AppCard {
            VStack(spacing: 0) {
                NavigationLink(destination: HistoryView().environmentObject(store)) {
                    settingsRow("History", "clock.arrow.circlepath")
                }.buttonStyle(PlainButtonStyle())
                Divider().background(AppColors.dividerColor(scheme))
                NavigationLink(destination: RemindersView().environmentObject(store)) {
                    settingsRow("Reminders", "bell")
                }.buttonStyle(PlainButtonStyle())
            }
        }
    }

    private var dataCard: some View {
        AppCard {
            VStack(spacing: 0) {
                Button { exportBackup() } label: { settingsRow("Export backup (JSON)", "square.and.arrow.up") }
                    .buttonStyle(PlainButtonStyle())
                Divider().background(AppColors.dividerColor(scheme))
                Button { showResetAlert = true } label: {
                    HStack {
                        Image(systemName: "trash").foregroundColor(AppColors.statusDefect).frame(width: 26)
                        Text("Reset all data").font(AppFont.body()).foregroundColor(AppColors.statusDefect)
                        Spacer()
                    }
                    .padding(.vertical, 13)
                }
                .buttonStyle(PlainButtonStyle())
            }
        }
    }

    private var aboutCard: some View {
        VStack(spacing: 4) {
            Text("Build Lay").font(AppFont.bodyMedium()).foregroundColor(AppColors.primaryText(scheme))
            Text("Lay it floating, lay it right.").font(AppFont.micro()).foregroundColor(AppColors.mutedText(scheme))
            Text("Estimates only — verify on site.").font(AppFont.micro()).foregroundColor(AppColors.mutedText(scheme))
        }
        .padding(.top, 8)
    }

    private func settingsRow(_ title: String, _ icon: String) -> some View {
        HStack {
            Image(systemName: icon).foregroundColor(AppColors.primary).frame(width: 26)
            Text(title).font(AppFont.body()).foregroundColor(AppColors.primaryText(scheme))
            Spacer()
            Image(systemName: "chevron.right").font(.system(size: 13)).foregroundColor(AppColors.mutedText(scheme))
        }
        .padding(.vertical, 13)
    }

    private func exportBackup() {
        if let url = PersistenceController.shared.exportFileURL(store.snapshotState) {
            shareURL = url
            showShare = true
        }
    }
}

struct AddPlankSheet: View {
    @EnvironmentObject private var store: AppStore
    @Environment(\.colorScheme) private var scheme
    @Environment(\.presentationMode) private var presentation

    @State private var name = ""
    @State private var length: Double = 1200
    @State private var width: Double = 190
    @State private var thickness: Double = 8
    @State private var areaPerPack: Double = 2.2
    @State private var planksPerPack: Double = 8
    @State private var price: Double = 30

    var body: some View {
        NavigationView {
            ZStack {
                AppColors.appBackground(scheme).edgesIgnoringSafeArea(.all)
                ScrollView {
                    VStack(spacing: 16) {
                        AppCard {
                            VStack(alignment: .leading, spacing: 12) {
                                TextFieldRow(label: "Name", text: $name, placeholder: "Custom plank")
                                MMField(label: "Length", value: $length, step: 10, range: 300...3000)
                                MMField(label: "Width", value: $width, step: 5, range: 80...400)
                                MMField(label: "Thickness", value: $thickness, step: 1, range: 3...30)
                                MMField(label: "Area per pack", value: $areaPerPack, step: 0.1, range: 0.5...5, unitText: "m²")
                                MMField(label: "Planks per pack", value: $planksPerPack, step: 1, range: 1...30, unitText: "pcs")
                                MMField(label: "Price per pack (\(store.currency.symbol))", value: $price, step: 1, range: 0...1000, unitText: store.currency.symbol)
                            }
                        }
                        PrimaryButton(title: "Add preset", systemImage: "checkmark",
                                      enabled: !name.trimmingCharacters(in: .whitespaces).isEmpty) {
                            store.addCustomPlank(PlankPreset(name: name, lengthMM: length, widthMM: width,
                                                             thicknessMM: thickness, areaPerPackM2: areaPerPack,
                                                             planksPerPack: Int(planksPerPack), pricePerPack: price))
                            presentation.wrappedValue.dismiss()
                        }
                    }
                    .padding(16)
                }
            }
            .navigationTitle("New Plank")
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
