//
//  PrimitiveControls.swift
//  BuildLay
//
//  iOS-14-safe component library: cards, buttons, fields, segmented picker.
//

import SwiftUI

// MARK: - Card container

struct AppCard<Content: View>: View {
    @Environment(\.colorScheme) private var scheme
    var padding: CGFloat = 16
    let content: Content

    init(padding: CGFloat = 16, @ViewBuilder content: () -> Content) {
        self.padding = padding
        self.content = content()
    }

    var body: some View {
        content
            .padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(AppColors.surface(scheme))
            .cornerRadius(16)
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(AppColors.cardBorder(scheme), lineWidth: 1)
            )
            .shadow(color: Color(white: 0, opacity: scheme == .dark ? 0.30 : 0.05),
                    radius: 8, x: 0, y: 4)
    }
}

// MARK: - Buttons

struct PrimaryButton: View {
    let title: String
    var systemImage: String? = nil
    var enabled: Bool = true
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                if let s = systemImage { Image(systemName: s) }
                Text(title).font(AppFont.headline())
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 15)
            .background(enabled ? LinearGradient.bluePrimary
                        : LinearGradient(gradient: Gradient(colors: [AppColors.textMuted, AppColors.textMuted]),
                                         startPoint: .top, endPoint: .bottom))
            .foregroundColor(.white)
            .cornerRadius(14)
        }
        .disabled(!enabled)
        .buttonStyle(PressableStyle())
    }
}

struct SecondaryButton: View {
    @Environment(\.colorScheme) private var scheme
    let title: String
    var systemImage: String? = nil
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                if let s = systemImage { Image(systemName: s) }
                Text(title).font(AppFont.bodyMedium())
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 13)
            .background(scheme == .dark ? AppColors.surfaceRaised(scheme) : AppColors.secondaryBtn)
            .foregroundColor(scheme == .dark ? AppColors.primaryLight : AppColors.onSecondary)
            .cornerRadius(14)
        }
        .buttonStyle(PressableStyle())
    }
}

struct WoodButton: View {
    let title: String
    var systemImage: String? = nil
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                if let s = systemImage { Image(systemName: s) }
                Text(title).font(AppFont.bodyMedium())
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 13)
            .background(LinearGradient.woodPlank)
            .foregroundColor(AppColors.onWood)
            .cornerRadius(14)
        }
        .buttonStyle(PressableStyle())
    }
}

/// Scale-on-press feedback (used everywhere).
struct PressableStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.96 : 1.0)
            .opacity(configuration.isPressed ? 0.9 : 1.0)
            .animation(.spring(response: 0.3, dampingFraction: 0.7))
    }
}

// MARK: - Numeric field with stepper

struct MMField: View {
    @Environment(\.colorScheme) private var scheme
    let label: String
    @Binding var value: Double
    var step: Double = 10
    var range: ClosedRange<Double> = 0...100000
    var unitText: String = "mm"

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(label).font(AppFont.caption()).foregroundColor(AppColors.secondaryText(scheme))
            HStack(spacing: 10) {
                Button(action: { adjust(-step) }) {
                    Image(systemName: "minus")
                        .frame(width: 34, height: 34)
                        .background(AppColors.surfaceRaised(scheme))
                        .foregroundColor(AppColors.primary)
                        .cornerRadius(9)
                }
                .buttonStyle(PressableStyle())

                TextField("", text: Binding(
                    get: { numberString(value) },
                    set: { value = clamp(Double($0.replacingOccurrences(of: ",", with: ".")) ?? value) }
                ))
                .keyboardType(.decimalPad)
                .multilineTextAlignment(.center)
                .font(AppFont.headline())
                .foregroundColor(AppColors.primaryText(scheme))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 8)
                .background(AppColors.surfaceRaised(scheme))
                .cornerRadius(9)

                Button(action: { adjust(step) }) {
                    Image(systemName: "plus")
                        .frame(width: 34, height: 34)
                        .background(AppColors.surfaceRaised(scheme))
                        .foregroundColor(AppColors.primary)
                        .cornerRadius(9)
                }
                .buttonStyle(PressableStyle())

                Text(unitText).font(AppFont.caption()).foregroundColor(AppColors.mutedText(scheme))
                    .frame(width: 34, alignment: .leading)
            }
        }
    }

    private func adjust(_ delta: Double) {
        value = clamp(value + delta)
    }
    private func clamp(_ v: Double) -> Double { min(max(v, range.lowerBound), range.upperBound) }
    private func numberString(_ v: Double) -> String {
        v == v.rounded() ? String(Int(v)) : String(format: "%.1f", v)
    }
}

// MARK: - Plain text field row

struct TextFieldRow: View {
    @Environment(\.colorScheme) private var scheme
    let label: String
    @Binding var text: String
    var placeholder: String = ""

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(label).font(AppFont.caption()).foregroundColor(AppColors.secondaryText(scheme))
            TextField(placeholder, text: $text)
                .font(AppFont.body())
                .foregroundColor(AppColors.primaryText(scheme))
                .padding(.vertical, 11).padding(.horizontal, 12)
                .background(AppColors.surfaceRaised(scheme))
                .cornerRadius(10)
        }
    }
}

// MARK: - Segmented picker (custom, scheme-aware)

struct SegmentedPicker<T: Hashable>: View {
    @Environment(\.colorScheme) private var scheme
    let options: [T]
    @Binding var selection: T
    let titleFor: (T) -> String

    var body: some View {
        HStack(spacing: 4) {
            ForEach(options, id: \.self) { option in
                let isSel = option == selection
                Text(titleFor(option))
                    .font(AppFont.caption())
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    .padding(.vertical, 8)
                    .frame(maxWidth: .infinity)
                    .background(isSel ? AppColors.primary : Color.clear)
                    .foregroundColor(isSel ? .white : AppColors.secondaryText(scheme))
                    .cornerRadius(9)
                    .contentShape(Rectangle())
                    .onTapGesture {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) { selection = option }
                    }
            }
        }
        .padding(4)
        .background(AppColors.surfaceRaised(scheme))
        .cornerRadius(12)
    }
}

// MARK: - Section header

struct SectionHeader: View {
    @Environment(\.colorScheme) private var scheme
    let title: String
    var systemImage: String? = nil

    var body: some View {
        HStack(spacing: 8) {
            if let s = systemImage {
                Image(systemName: s).foregroundColor(AppColors.primary).font(.system(size: 14, weight: .semibold))
            }
            Text(title).font(AppFont.headline()).foregroundColor(AppColors.primaryText(scheme))
            Spacer()
        }
    }
}

// MARK: - Dashed border modifier

struct DashedBorder: ViewModifier {
    var color: Color = AppColors.gap
    var radius: CGFloat = 12
    func body(content: Content) -> some View {
        content.overlay(
            RoundedRectangle(cornerRadius: radius)
                .strokeBorder(style: StrokeStyle(lineWidth: 1.5, dash: [6, 4]))
                .foregroundColor(color)
        )
    }
}

extension View {
    func dashedBorder(_ color: Color = AppColors.gap, radius: CGFloat = 12) -> some View {
        modifier(DashedBorder(color: color, radius: radius))
    }
}

// MARK: - Pill / chip

struct Chip: View {
    let text: String
    var color: Color = AppColors.primary
    var filled: Bool = true

    var body: some View {
        Text(text)
            .font(AppFont.caption())
            .padding(.horizontal, 10).padding(.vertical, 5)
            .background(filled ? color.opacity(0.16) : Color.clear)
            .foregroundColor(color)
            .cornerRadius(8)
            .overlay(RoundedRectangle(cornerRadius: 8).stroke(color.opacity(filled ? 0 : 0.5), lineWidth: 1))
    }
}
