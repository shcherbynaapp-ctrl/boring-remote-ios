import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var model: AppModel
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL

    @AppStorage("volumeButtons") private var volumeButtons = true
    @AppStorage("hapticStrength") private var hapticStrength = 1
    @AppStorage("keepAwake") private var keepAwake = true
    @AppStorage("touchSensitivityLevel") private var touchLevel = 0.5
    @AppStorage("reduceMotion") private var reduceMotion = false
    @AppStorage(SkinStore.key) private var skin = SkinStore.defaultSkin.rawValue
    @AppStorage(FeedbackEngine.soundKey) private var clickSound = true
    @AppStorage("onboardingDone") private var onboardingDone = true

    @State private var appeared = false

    private static let site = "https://shcherbynaapp-ctrl.github.io/boring-remote-ios"

    var body: some View {
        ZStack {
            WalnutBackground()
            VStack(spacing: 0) {
                SheetHeader(title: L("Настройки"), subtitle: model.current?.name ?? L("Телевизор не выбран")) { dismiss() }
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 16) {
                        control.stagger(0, appeared)
                        touchpad.stagger(1, appeared)
                        look.stagger(2, appeared)
                        help.stagger(3, appeared)
                        about.stagger(4, appeared)
                    }
                    .padding(.horizontal, 14)
                    .padding(.top, 6)
                    .padding(.bottom, 30)
                }
            }
        }
        .preferredColorScheme(Palette.current.scheme)
        .onAppear { appeared = true }
    }

    // MARK: Sections

    private var control: some View {
        SettingsSection(title: L("Управление")) {
            ToggleRow(title: L("Громкость кнопками iPhone"),
                      subtitle: L("Боковые кнопки телефона меняют громкость ТВ"),
                      isOn: $volumeButtons)
            RowDivider()
            ToggleRow(title: L("Звук щелчков"),
                      subtitle: L("Не звучит в беззвучном режиме и не прерывает музыку"),
                      isOn: $clickSound)
            RowDivider()
            ToggleRow(title: L("Вибро-отклик"), subtitle: nil, isOn: $model.hapticsOn)
            if model.hapticsOn {
                SegmentedPicker(options: [(0, L("Мягкий")), (1, L("Средний")), (2, L("Сильный"))],
                                selection: $hapticStrength)
                    .transition(.opacity.combined(with: .move(edge: .top)))
                    .onChange(of: hapticStrength) { _ in Haptics.tap(enabled: true) }
            }
            RowDivider()
            ToggleRow(title: L("Не гасить экран"),
                      subtitle: L("Пока пульт открыт, экран iPhone не выключается"),
                      isOn: $keepAwake)
        }
        .animation(.spring(response: 0.4, dampingFraction: 0.85), value: model.hapticsOn)
    }

    private var touchpad: some View {
        SettingsSection(title: L("Тачпад")) {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    RowTitle(title: L("Чувствительность"), subtitle: nil)
                    Spacer()
                    VFDText(text: String(format: sensitivity < 10 ? "%.1f×" : "%.0f×", sensitivity), size: 15)
                        .fixedSize()
                }
                BrassSlider(value: $touchLevel, left: L("Медленно"), right: L("Быстро"))
            }
        }
    }

    private var look: some View {
        SettingsSection(title: L("Оформление")) {
            LinkRow(title: L("Дизайн"),
                    subtitle: (SkinID(rawValue: skin) ?? SkinStore.defaultSkin).title + " · " + (SkinID(rawValue: skin) ?? SkinStore.defaultSkin).boredom) {
                dismiss()
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) { model.panel = .design }
            }
            RowDivider()
            ToggleRow(title: L("Меньше анимации"),
                      subtitle: L("Спокойный фон и меньше движения, экономит батарею"),
                      isOn: $reduceMotion)
        }
    }

    private var help: some View {
        SettingsSection(title: L("Помощь")) {
            LinkRow(title: L("Пройти обучение заново")) {
                dismiss()
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
                    withAnimation(.spring(response: 0.6, dampingFraction: 0.85)) { onboardingDone = false }
                }
            }
            RowDivider()
            LinkRow(title: L("Телевизоры")) {
                dismiss()
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) { model.showDevices = true }
            }
            RowDivider()
            LinkRow(title: L("Оценить приложение"), external: true) {
                // requestReview() is silently ignored by iOS after a rating or 3 prompts a year,
                // so the button opens the App Store review page instead.
                ReviewPolicy.rated()
                openURL(ReviewPolicy.writeReviewURL)
            }
            RowDivider()
            LinkRow(title: L("Поддержка"), external: true) {
                if let url = URL(string: Self.site + "/support/") { openURL(url) }
            }
            RowDivider()
            LinkRow(title: L("Конфиденциальность"), external: true) {
                if let url = URL(string: Self.site + "/privacy/") { openURL(url) }
            }
        }
    }

    private var about: some View {
        VStack(spacing: 6) {
            Text("Boring Remote")
                .font(WFont.title(20))
                .foregroundStyle(Walnut.brassLight)
            Text(String(format: L("Версия %@ (%@)"), version, build))
                .font(WFont.labelMedium(12))
                .tracking(1)
                .foregroundStyle(Walnut.labelDim)
            Text(L("Приложение не связано с Google, Sony, TCL, Philips, Hisense или Xiaomi."))
                .font(.system(size: 11))
                .foregroundStyle(Walnut.labelDim.opacity(0.8))
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 6)
    }

    private var sensitivity: Double { 0.5 * pow(100, touchLevel) }
    private var version: String { Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0" }
    private var build: String { Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "1" }
}

// MARK: - Building blocks

private struct SettingsSection<Content: View>: View {
    let title: String
    @ViewBuilder var content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            EngravedLabel(text: title, size: 11, color: Walnut.labelDim)
                .padding(.leading, 8)
            VStack(alignment: .leading, spacing: 12) { content }
                .padding(.horizontal, 16)
                .padding(.vertical, 14)
                .background(BrassFrame(cornerRadius: 18))
        }
    }
}

private struct RowDivider: View {
    var body: some View {
        Rectangle().fill(Color.black.opacity(0.35)).frame(height: 1)
            .overlay(Rectangle().fill(Color.white.opacity(0.06)).frame(height: 1).offset(y: 1))
    }
}

private struct RowTitle: View {
    let title: String
    let subtitle: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(title)
                .font(WFont.titleBold(17))
                .foregroundStyle(Walnut.cream)
            if let subtitle {
                Text(subtitle)
                    .font(.system(size: 12.5))
                    .foregroundStyle(Walnut.labelDim)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}

private struct ToggleRow: View {
    let title: String
    let subtitle: String?
    @Binding var isOn: Bool

    var body: some View {
        Toggle(isOn: $isOn) {
            RowTitle(title: title, subtitle: subtitle)
        }
        .toggleStyle(LeverToggleStyle())
    }
}

private struct LinkRow: View {
    let title: String
    var subtitle: String? = nil
    var external = false
    let action: () -> Void

    var body: some View {
        Button {
            FeedbackEngine.shared.play(.button)
            action()
        } label: {
            HStack {
                RowTitle(title: title, subtitle: subtitle)
                Spacer()
                Image(systemName: external ? "arrow.up.right" : "chevron.forward")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundStyle(Walnut.brass)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(RowPressStyle())
    }
}

private struct RowPressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .opacity(configuration.isPressed ? 0.6 : 1)
            .scaleEffect(configuration.isPressed ? 0.98 : 1)
            .animation(.easeOut(duration: 0.15), value: configuration.isPressed)
    }
}

/// A row of key caps: the chosen one stays pressed in and lit cream, the others are dark.
struct SegmentedPicker<Value: Hashable>: View {
    let options: [(Value, String)]
    @Binding var selection: Value

    var body: some View {
        HStack(spacing: 6) {
            ForEach(options.indices, id: \.self) { index in
                let value = options[index].0
                let selected = selection == value
                Button {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) { selection = value }
                } label: {
                    Text(options[index].1.uppercased(with: appLocale))
                        .font(WFont.label(13))
                        .tracking(1)
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                        .padding(.horizontal, 4)
                }
                .buttonStyle(KeyCapStyle(finish: selected ? .cream : .dark, height: 32))
                .accessibilityAddTraits(selected ? .isSelected : [])
            }
        }
    }
}
