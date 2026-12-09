import SwiftUI

struct MoreTabView: View {
    /// Which half to show: the keyboard with digits and extra keys, or the apps.
    var section: RemotePanel = .keyboard
    @EnvironmentObject var model: AppModel
    @State private var text = ScreenshotMode.isOn ? "lofi music" : ""
    @State private var sentPulse = false
    @State private var hint: String?
    @State private var appeared = false
    @FocusState private var typing: Bool

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 10), count: 4)

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 14) {
                if section == .apps {
                    GlassCard {
                        LazyVGrid(columns: columns, spacing: 14) {
                            ForEach(Array(TVApp.all.enumerated()), id: \.element.id) { index, app in
                                AppTile(app: app).stagger(index, appeared)
                            }
                        }
                    }
                } else {
                    keyboard.stagger(0, appeared)
                    keyboardHint

                    SectionLabel(text: L("Цифры"))
                    GlassCard {
                        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 5), spacing: 8) {
                            ForEach([TVKey.num1, .num2, .num3, .num4, .num5, .num6, .num7, .num8, .num9, .num0], id: \.rawValue) { key in
                                Button { model.press(key, haptic: false) } label: {
                                    Text("\(key.rawValue - TVKey.num0.rawValue)").font(WFont.label(19))
                                }
                                .buttonStyle(KeyCapStyle(finish: .cream, height: 38))
                            }
                        }
                        // Digits keep the 1…0 order like a phone keypad, also in right-to-left languages.
                        .environment(\.layoutDirection, .leftToRight)
                    }
                    .stagger(1, appeared)

                    SectionLabel(text: L("Кнопки"))
                    GlassCard {
                        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 10), count: 4), spacing: 12) {
                            extra(.settings, "gearshape.fill", L("Настройки ТВ"))
                            extra(.assistant, "mic.fill", L("Ассистент"))
                            extra(.guide, "list.bullet.rectangle", L("Гид"))
                            extra(.info, "info", L("Инфо"))
                            extra(.captions, "captions.bubble.fill", L("Субтитры"))
                            extra(.search, "magnifyingglass", L("Поиск"))
                            extra(.previous, "backward.end.fill", L("Пред."))
                            extra(.next, "forward.end.fill", L("След."))
                        }
                    }
                    .stagger(2, appeared)
                }
            }
            .padding(.horizontal, 14)
            .padding(.bottom, 12)
        }
        .scrollDismissesKeyboard(.interactively)
        .onAppear { appeared = true }
    }

    private var keyboard: some View {
        HStack(spacing: 8) {
            TextField("", text: $text, prompt: Text(L("Текст для поиска на ТВ")).foregroundColor(Walnut.amber.opacity(0.35)))
                .font(WFont.display(16))
                .foregroundStyle(Walnut.amber)
                .tint(Walnut.amber)
                .focused($typing)
                .submitLabel(.send)
                .onSubmit(send)
                .padding(.horizontal, 14)
                .frame(height: 50)
                .background(RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(Color(red: 0.09, green: 0.03, blue: 0.0)))
                .overlay(
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .strokeBorder(Walnut.brassGradient, lineWidth: typing ? 2.5 : 1.5)
                )
                .shadow(color: Neon.cyan.opacity(typing ? 0.4 : 0), radius: 12)
                .animation(.easeInOut(duration: 0.25), value: typing)
            Button { model.press(.delete) } label: { Image(systemName: "delete.backward") }
                .buttonStyle(GlassKeyStyle(glow: Neon.magenta, cornerRadius: 16, height: 50))
                .frame(width: 48)
            Button { model.press(.enter) } label: { Image(systemName: "return") }
                .buttonStyle(GlassKeyStyle(cornerRadius: 16, height: 50))
                .frame(width: 48)
            Button(action: send) {
                Image(systemName: "paperplane.fill")
                    .rotationEffect(.degrees(sentPulse ? 45 : 0))
                    .offset(x: sentPulse ? 6 : 0, y: sentPulse ? -6 : 0)
            }
            .buttonStyle(GlassKeyStyle(cornerRadius: 16, height: 50))
            .frame(width: 48)
        }
    }

    private var keyboardHint: some View {
        Text(hint ?? L("Откройте поиск на ТВ, напишите текст и отправьте его. Кнопка ⏎ подтверждает поиск."))
            .font(WFont.note(13))
            .foregroundStyle(hint == nil ? Walnut.labelDim : Walnut.redLight)
            .frame(maxWidth: .infinity, alignment: .leading)
            .animation(.easeInOut, value: hint)
    }

    private func send() {
        guard !text.isEmpty else { return }
        guard model.sendText(text) else {
            withAnimation { hint = L("Чтобы печатать не латиницей, сначала откройте поле поиска на телевизоре.") }
            Haptics.error(enabled: model.hapticsOn)
            return
        }
        hint = nil
        withAnimation(.spring(response: 0.25, dampingFraction: 0.4)) { sentPulse = true }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            withAnimation(.spring()) { sentPulse = false }
            text = ""
        }
    }

    private func extra(_ key: TVKey, _ icon: String, _ title: String) -> some View {
        LabeledKey(label: title, finish: .dark, height: 34, action: { model.press(key, haptic: false) }) {
            Image(systemName: icon).font(.system(size: 15, weight: .bold))
        }
    }

}

struct AppTile: View {
    @EnvironmentObject var model: AppModel
    let app: TVApp

    var body: some View {
        Button { model.open(app) } label: {
            VStack(spacing: 6) {
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(LinearGradient(colors: app.colors, startPoint: .topLeading, endPoint: .bottomTrailing))
                    .aspectRatio(1, contentMode: .fit)
                    .overlay(
                        Text(app.short)
                            .font(.system(size: 19, weight: .heavy, design: .rounded))
                            .foregroundStyle(.white)
                            .shadow(color: .black.opacity(0.25), radius: 2, y: 1)
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .stroke(LinearGradient(colors: [Color.white.opacity(0.35), Color.white.opacity(0.05)], startPoint: .top, endPoint: .bottom))
                    )
                    .padding(3)
                    .background(RoundedRectangle(cornerRadius: 21, style: .continuous).fill(Walnut.brassGradient))
                    .shadow(color: .black.opacity(0.5), radius: 5, y: 4)
                Text(app.name.uppercased(with: appLocale))
                    .font(WFont.label(10))
                    .tracking(0.8)
                    .foregroundStyle(Walnut.label)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
        }
        .buttonStyle(SpringPressStyle())
    }
}

extension View {
    /// Staggered "rise" entrance animation.
    func stagger(_ index: Int, _ visible: Bool) -> some View {
        self
            .opacity(visible ? 1 : 0)
            .offset(y: visible ? 0 : 18)
            .scaleEffect(visible ? 1 : 0.97)
            .animation(.spring(response: 0.55, dampingFraction: 0.8).delay(Double(index) * 0.04), value: visible)
    }
}
