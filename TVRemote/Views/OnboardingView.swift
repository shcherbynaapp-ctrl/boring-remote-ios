import SwiftUI

struct OnboardingView: View {
    @Binding var skin: String
    var onFinish: () -> Void
    @State private var page = ScreenshotMode.isOn ? UserDefaults.standard.integer(forKey: "onboardingPage") : 0

    private let pages: [(title: String, text: String)] = [
        (L("14 пультов в одном"), L("Управляйте телевизором с iPhone, а пульт выбирайте под настроение: неон, джунгли, космос, зомби и ещё десяток тем.")),
        (L("Выберите свой пульт"), L("Нажмите на тему, и всё приложение сразу переоденется. Поменять можно когда угодно кнопкой с палитрой на пульте.")),
        (L("Одна Wi-Fi сеть"), L("Телефон и телевизор должны быть подключены к одному роутеру. Разрешите доступ к локальной сети, когда iPhone спросит.")),
        (L("Сопряжение один раз"), L("На экране ТВ появится код из 6 символов. Введите его в приложении, и больше это не понадобится.")),
        (L("Пульт с характером"), L("Крутите ручку громкости и жмите кнопки: они щёлкают по-настоящему. Кнопка «Дизайн» меняет вид пульта. Только не нажимайте «Без звука» десять раз подряд.")),
        (L("Тачпад"), L("Свайпайте, чтобы двигаться по меню, тапните для OK. Ползунок чувствительности подстроит скорость под вас.")),
        (L("Клавиатура и приложения"), L("Откройте поиск на ТВ, напишите текст на телефоне и отправьте. Любимые приложения запускаются одним касанием.")),
        (L("Громкость кнопками iPhone"), L("Боковые кнопки телефона меняют громкость телевизора, пока пульт открыт. Это можно выключить в настройках.")),
        (L("Всё под себя"), L("Переключатель «Настройки» внизу пульта: вибрация, звук щелчков, тачпад и повтор этого обучения."))
    ]

    /// Comments of the grumpy old remote, one per page.
    private let grumbles = [
        L("В моё время пульт был один, и тот под диваном."),
        L("Четырнадцать пультов… А я один, и меня не ценят."),
        L("Wi-Fi… Раньше был провод, и всё работало."),
        L("Код? Раньше просто стучали по телевизору."),
        L("Ручку крутите аккуратно. Я старый."),
        L("Тачпад? Мы в детстве гладили только кота."),
        L("Печатать на телевизоре… Дожили."),
        L("Громкость кнопками телефона? Баловство."),
        L("В моё время было две кнопки. И обе не работали.")
    ]

    var body: some View {
        ZStack {
            WalnutBackground()
            content
        }
        .id(skin)
        .preferredColorScheme(Palette.current.scheme)
    }

    private var content: some View {
            VStack(spacing: 0) {
                BrassPanel(cornerRadius: 16, screws: false, padding: 6) {
                    VFDGlass {
                        VStack(alignment: .leading, spacing: 6) {
                            HStack {
                                VFDText(text: L("Обучение"), size: 14)
                                Spacer(minLength: 8)
                                VFDText(text: String(format: L("Шаг %d/%d"), page + 1, pages.count), size: 14)
                                    .fixedSize()
                            }
                            VFDText(text: pages[page].title.uppercased(with: appLocale), size: 13, dim: false)
                                .id(page)
                                .transition(.asymmetric(insertion: .move(edge: .bottom).combined(with: .opacity), removal: .opacity))
                        }
                        .clipped()
                    }
                }
                .frame(height: 78)
                .padding(.horizontal, 16)
                .padding(.top, 8)

                TabView(selection: $page) {
                    ForEach(pages.indices, id: \.self) { i in
                        OnboardingPage(index: i, active: page == i, title: pages[i].title, text: pages[i].text,
                                       grumble: grumbles[i], skin: $skin)
                            .tag(i)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))

                HStack(spacing: 9) {
                    ForEach(pages.indices, id: \.self) { i in
                        LED(color: Walnut.amber, on: i == page, size: 8)
                    }
                }
                .animation(.easeOut(duration: 0.2), value: page)
                .padding(.bottom, 16)
                .accessibilityElement()
                .accessibilityLabel(String(format: L("Шаг %d/%d"), page + 1, pages.count))

                HStack(spacing: 12) {
                    if page > 0 {
                        Button {
                            withAnimation(.spring(response: 0.5, dampingFraction: 0.85)) { page -= 1 }
                        } label: {
                            Image(systemName: "chevron.backward").font(.system(size: 16, weight: .heavy))
                        }
                        .buttonStyle(KeyCapStyle(finish: .dark, height: 46, cornerRadius: 10))
                        .frame(width: 60)
                        .accessibilityLabel(L("Назад"))
                        .transition(.scale.combined(with: .opacity))
                    }
                    if page < pages.count - 1 {
                        Button(action: onFinish) {
                            Text(L("Пропустить").uppercased(with: appLocale))
                                .tracking(1.2)
                                .lineLimit(1)
                                .minimumScaleFactor(0.6)
                                .padding(.horizontal, 6)
                        }
                        .buttonStyle(KeyCapStyle(finish: .dark, height: 46, cornerRadius: 10))
                        .frame(maxWidth: 140)
                        .transition(.opacity)
                    }
                    Button {
                        if page < pages.count - 1 {
                            withAnimation(.spring(response: 0.5, dampingFraction: 0.85)) { page += 1 }
                        } else {
                            onFinish()
                        }
                    } label: {
                        Text((page < pages.count - 1 ? L("Далее") : L("Начать")).uppercased(with: appLocale))
                            .tracking(2)
                            .lineLimit(1)
                            .minimumScaleFactor(0.6)
                            .contentTransition(.opacity)
                    }
                    .buttonStyle(KeyCapStyle(finish: .cream, height: 46, cornerRadius: 10))
                }
                .animation(.spring(response: 0.4, dampingFraction: 0.8), value: page)
                .padding(.horizontal, 20)
                .padding(.bottom, 16)
            }
    }
}

private struct OnboardingPage: View {
    let index: Int
    let active: Bool
    let title: String
    let text: String
    let grumble: String
    @Binding var skin: String

    var body: some View {
        VStack(spacing: 16) {
            if index == 1 {
                ThemeStrip(skin: $skin)
                    .frame(minHeight: 150, maxHeight: 300)
                    .padding(.top, 14)
                    .opacity(active ? 1 : 0)
                    .animation(.easeOut(duration: 0.4), value: active)
                    .layoutPriority(1)
            } else {
                framedIllustration
            }
            words
            Spacer(minLength: 0)
        }
    }

    private var framedIllustration: some View {
            // The illustration gives way to the text on small screens (iPhone SE) and in
            // languages with long texts: it shrinks instead of pushing the text off screen.
            GeometryReader { geo in
                illustration
                    .environment(\.layoutDirection, .leftToRight)
                    .frame(width: 320, height: 280)
                    .scaleEffect(min(1, geo.size.height / 280, geo.size.width / 320))
                    .frame(width: geo.size.width, height: geo.size.height)
                    .background(BrassFrame(cornerRadius: 20))
                    .overlay {
                        GeometryReader { g in
                            ForEach(0..<4, id: \.self) { i in
                                Screw(angle: Double(i) * 37 + 20)
                                    .position(x: i % 2 == 0 ? 12 : g.size.width - 12, y: i < 2 ? 12 : g.size.height - 12)
                            }
                        }
                    }
            }
            .frame(minHeight: 140, maxHeight: 290)
            .padding(.horizontal, 16)
            .padding(.top, 14)
            .scaleEffect(active ? 1 : 0.85)
            .rotation3DEffect(.degrees(active || Motion.reduced ? 0 : 18), axis: (x: 0, y: 1, z: 0), perspective: 0.6)
            .opacity(active ? 1 : 0)
            .animation(.spring(response: 0.65, dampingFraction: 0.78), value: active)
            .layoutPriority(1)
    }

    private var words: some View {
            VStack(spacing: 10) {
                Text(title)
                    .font(WFont.title(28))
                    .foregroundStyle(Walnut.cream)
                    .shadow(color: Palette.current.engrave, radius: 0, y: 2)
                    .multilineTextAlignment(.center)
                    .minimumScaleFactor(0.7)
                Text(text)
                    .font(.system(size: 16))
                    .foregroundStyle(Walnut.label)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                GrumpyTip(text: grumble)
                    .padding(.top, 4)
            }
            .padding(.horizontal, 26)
            .offset(y: active ? 0 : 24)
            .opacity(active ? 1 : 0)
            .animation(.spring(response: 0.6, dampingFraction: 0.8).delay(0.1), value: active)
            .layoutPriority(2)
    }

    @ViewBuilder private var illustration: some View {
        switch index {
        case 0: ThemeFan()
        case 2: PokeTVScene().frame(width: 300, height: 220)
        case 3: CodeIllustration()
        case 4: DialIllustration()
        case 5: SwipeIllustration()
        case 6: AppsIllustration()
        case 7: VolumeIllustration()
        default: SettingsIllustration()
        }
    }
}

// MARK: - Illustrations (all driven by TimelineView so they loop forever)

/// A fan of remotes that deals the next design to the front every couple of seconds.
private struct ThemeFan: View {
    var body: some View {
        TimelineView(.periodic(from: .now, by: Motion.reduced ? 3600 : 1.7)) { ctx in
            let base = Int(ctx.date.timeIntervalSinceReferenceDate / 1.7)
            FanCards(base: base)
        }
        .accessibilityHidden(true)
    }
}

private struct FanCards: View {
    let base: Int

    var body: some View {
        let all = SkinID.gallery
        ZStack {
            ForEach(-2...2, id: \.self) { slot in
                let design = all[((base + slot) % all.count + all.count) % all.count]
                let depth = CGFloat(abs(slot))
                Image(design.thumbnail)
                    .resizable()
                    .aspectRatio(PhotoTheme.size.width / PhotoTheme.size.height, contentMode: .fit)
                    .frame(height: 250 - depth * 38)
                    .clipShape(RoundedRectangle(cornerRadius: 16 - depth * 2, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 16 - depth * 2, style: .continuous)
                        .strokeBorder(Color.white.opacity(0.25), lineWidth: 1))
                    .shadow(color: .black.opacity(0.45), radius: 10 - depth * 2, y: 6)
                    .brightness(-0.12 * depth)
                    .rotationEffect(.degrees(Double(slot) * 9), anchor: .bottom)
                    .offset(x: CGFloat(slot) * 62, y: depth * 14)
                    .zIndex(-Double(depth))
                    .id(design)
            }
        }
        .animation(.spring(response: 0.7, dampingFraction: 0.8), value: base)
    }
}

/// All designs in a row: tap one and the whole app (this page too) puts it on.
struct ThemeStrip: View {
    @Binding var skin: String

    var body: some View {
        GeometryReader { geo in
            let cardHeight = max(110, geo.size.height - 30)
            let cardWidth = cardHeight * PhotoTheme.size.width / PhotoTheme.size.height
            ScrollViewReader { reader in
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 14) {
                        ForEach(SkinID.gallery) { design in
                            ThemeCard(design: design, selected: skin == design.rawValue, compact: true, current: skin) {
                                guard skin != design.rawValue else { return }
                                FeedbackEngine.shared.play(.toggle)
                                AppAnalytics.log("onboarding_theme_" + design.rawValue)
                                skin = design.rawValue
                            }
                            .frame(width: cardWidth)
                            .id(design.rawValue)
                        }
                    }
                    .padding(.horizontal, 24)
                    .padding(.vertical, 6)
                }
                .onAppear { reader.scrollTo(skin, anchor: .center) }
            }
        }
    }
}

private struct LogoIllustration: View {
    var body: some View {
        TimelineView(.animation) { ctx in
            let t = ctx.date.timeIntervalSinceReferenceDate
            ZStack {
                ForEach(0..<3, id: \.self) { i in
                    Ellipse()
                        .stroke([Neon.cyan, Neon.violet, Neon.magenta][i].opacity(0.7), lineWidth: 1.5)
                        .frame(width: 230, height: 90)
                        .rotationEffect(.degrees(Double(i) * 60 + t * 20))
                }
                RoundedRectangle(cornerRadius: 34, style: .continuous)
                    .fill(LinearGradient(colors: [Walnut.woodLight, Neon.base], startPoint: .top, endPoint: .bottom))
                    .frame(width: 110, height: 110)
                    .overlay(RoundedRectangle(cornerRadius: 34, style: .continuous).stroke(Neon.cyan.opacity(0.5)))
                    .shadow(color: Neon.cyan.opacity(0.4 + 0.3 * sin(t * 2)), radius: 30)
                Image(systemName: "av.remote")
                    .font(.system(size: 50, weight: .medium))
                    .foregroundStyle(LinearGradient(colors: [Neon.cyan, Neon.magenta], startPoint: .top, endPoint: .bottom))
                    .shadow(color: Neon.cyan, radius: 8)
            }
        }
    }
}

private struct CodeIllustration: View {
    private let code = Array("7A3F1C")
    var body: some View {
        TimelineView(.periodic(from: .now, by: 0.45)) { ctx in
            let step = Int(ctx.date.timeIntervalSinceReferenceDate / 0.45) % 10
            VStack(spacing: 14) {
                // The boy squints through binoculars: "What does it say?.."
                BinocularsScene().frame(width: 300, height: 140)
                HStack(spacing: 8) {
                    ForEach(0..<6, id: \.self) { i in
                        let filled = i < min(step, 6)
                        Text(filled ? String(code[i]) : "")
                            .font(.system(size: 22, weight: .semibold, design: .rounded))
                            .foregroundStyle(Neon.ink)
                            .frame(width: 40, height: 50)
                            .background(RoundedRectangle(cornerRadius: 12).fill(Neon.panel))
                            .overlay(RoundedRectangle(cornerRadius: 12).stroke(filled ? Neon.cyan : Neon.line, lineWidth: 1.5))
                            .shadow(color: filled ? Neon.cyan.opacity(0.6) : .clear, radius: 8)
                            .scaleEffect(filled ? 1 : 0.92)
                            .animation(.spring(response: 0.3, dampingFraction: 0.5), value: filled)
                    }
                }
                Image(systemName: step >= 7 ? "checkmark.seal.fill" : "lock.fill")
                    .font(.system(size: 26))
                    .foregroundStyle(step >= 7 ? Neon.cyan : Neon.muted)
                    .shadow(color: step >= 7 ? Neon.cyan : .clear, radius: 10)
                    .contentTransition(.symbolEffect(.replace))
            }
        }
    }
}

/// The brass knob turns by itself and the keys next to it press in and out.
private struct DialIllustration: View {
    var body: some View {
        TimelineView(.animation) { ctx in
            let t = ctx.date.timeIntervalSinceReferenceDate
            let level = 0.5 + 0.4 * sin(t * 0.9)
            let pressed = Int(t / 0.7) % 3
            HStack(spacing: 18) {
                VolumeDial(size: 200, fraction: level, label: L("Громкость"), value: "") { _ in }
                    .allowsHitTesting(false)
                VStack(spacing: 14) {
                    ForEach(0..<3, id: \.self) { i in
                        RoundedRectangle(cornerRadius: 7, style: .continuous)
                            .fill(LinearGradient(colors: i == 0 ? [Walnut.redLight, Walnut.red] : [Walnut.cream, Walnut.creamShade],
                                                 startPoint: .top, endPoint: .bottom))
                            .frame(width: 48, height: 28)
                            .offset(y: pressed == i ? 4 : 0)
                            .padding(3)
                            .padding(.bottom, 4)
                            .background(RoundedRectangle(cornerRadius: 10, style: .continuous).fill(Walnut.well))
                            .animation(.spring(response: 0.12, dampingFraction: 0.5), value: pressed)
                    }
                }
            }
        }
        .accessibilityHidden(true)
    }
}

private struct SwipeIllustration: View {
    var body: some View {
        TimelineView(.animation) { ctx in
            let t = ctx.date.timeIntervalSinceReferenceDate
            let p = (t / 1.6).truncatingRemainder(dividingBy: 1)
            let s = 0.5 + 0.5 * sin(t * 0.9)
            VStack(spacing: 18) {
                ZStack {
                    RoundedRectangle(cornerRadius: 26, style: .continuous)
                        .fill(Neon.panel)
                        .overlay(RoundedRectangle(cornerRadius: 26, style: .continuous)
                            .stroke(LinearGradient(colors: [Neon.cyan.opacity(0.5), Neon.magenta.opacity(0.5)], startPoint: .topLeading, endPoint: .bottomTrailing)))
                    ForEach(0..<8, id: \.self) { i in
                        let q = max(0, p - Double(i) * 0.03)
                        Circle()
                            .fill(RadialGradient(colors: [Neon.magenta, .clear], center: .center, startRadius: 0, endRadius: 18))
                            .frame(width: 36, height: 36)
                            .offset(x: -80 + q * 160)
                            .opacity((1 - Double(i) / 8) * sin(p * .pi))
                    }
                    Image(systemName: "hand.point.up.left.fill")
                        .font(.system(size: 34))
                        .foregroundStyle(Neon.ink)
                        .offset(x: -80 + p * 160, y: 26)
                        .opacity(sin(p * .pi))
                }
                .frame(width: 250, height: 170)
                HStack(spacing: 10) {
                    Image(systemName: "tortoise").foregroundStyle(Neon.muted)
                    ZStack(alignment: .leading) {
                        Capsule().fill(Color.white.opacity(0.1)).frame(height: 5)
                        Capsule().fill(LinearGradient(colors: [Neon.violet, Neon.cyan], startPoint: .leading, endPoint: .trailing))
                            .frame(width: 170 * s, height: 5)
                        Circle().fill(.white).frame(width: 22, height: 22)
                            .shadow(color: Neon.cyan, radius: 8)
                            .offset(x: 170 * s - 11)
                    }
                    .frame(width: 170)
                    Image(systemName: "hare").foregroundStyle(Neon.muted)
                }
            }
        }
    }
}

private struct AppsIllustration: View {
    var body: some View {
        TimelineView(.animation) { ctx in
            let t = ctx.date.timeIntervalSinceReferenceDate
            VStack(spacing: 20) {
                HStack(spacing: 6) {
                    Text("Interstellar")
                        .font(.system(size: 18, weight: .medium))
                        .foregroundStyle(Neon.ink)
                    Rectangle().fill(Neon.cyan).frame(width: 2, height: 22)
                        .opacity(sin(t * 6) > 0 ? 1 : 0)
                }
                .padding(.horizontal, 18)
                .frame(width: 250, height: 50, alignment: .leading)
                .background(RoundedRectangle(cornerRadius: 14).fill(Color.black.opacity(0.4)))
                .overlay(RoundedRectangle(cornerRadius: 14).stroke(Neon.cyan, lineWidth: 1.5))
                .shadow(color: Neon.cyan.opacity(0.4), radius: 12)
                HStack(spacing: 12) {
                    ForEach(Array(TVApp.all.prefix(4).enumerated()), id: \.offset) { i, app in
                        Text(app.short)
                            .font(.system(size: 16, weight: .heavy, design: .rounded))
                            .foregroundStyle(.white)
                            .frame(width: 54, height: 54)
                            .background(RoundedRectangle(cornerRadius: 16).fill(LinearGradient(colors: app.colors, startPoint: .topLeading, endPoint: .bottomTrailing)))
                            .shadow(color: app.colors[0].opacity(0.5), radius: 10)
                            .offset(y: -8 * max(0, sin(t * 3 - Double(i) * 0.6)))
                    }
                }
            }
        }
    }
}

private struct VolumeIllustration: View {
    var body: some View {
        TimelineView(.animation) { ctx in
            let t = ctx.date.timeIntervalSinceReferenceDate
            let phase = (t / 2.4).truncatingRemainder(dividingBy: 1)
            let upPressed = phase < 0.5 && phase.truncatingRemainder(dividingBy: 0.25) < 0.08
            let downPressed = phase >= 0.5 && phase.truncatingRemainder(dividingBy: 0.25) < 0.08
            let level = phase < 0.5 ? 0.35 + phase * 0.9 : 0.8 - (phase - 0.5) * 0.9
            HStack(spacing: 34) {
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 22, style: .continuous)
                        .stroke(Neon.ink.opacity(0.8), lineWidth: 2)
                        .frame(width: 92, height: 180)
                    VStack(spacing: 10) {
                        Capsule().fill(upPressed ? Neon.cyan : Neon.ink.opacity(0.7))
                            .frame(width: 6, height: 34)
                            .shadow(color: upPressed ? Neon.cyan : .clear, radius: 8)
                            .offset(x: upPressed ? 2 : 0)
                        Capsule().fill(downPressed ? Neon.magenta : Neon.ink.opacity(0.7))
                            .frame(width: 6, height: 34)
                            .shadow(color: downPressed ? Neon.magenta : .clear, radius: 8)
                            .offset(x: downPressed ? 2 : 0)
                    }
                    .offset(x: -5, y: -30)
                    Image(systemName: "av.remote")
                        .font(.system(size: 30))
                        .foregroundStyle(Neon.cyan.opacity(0.8))
                        .frame(width: 92)
                }
                VStack(spacing: 14) {
                    Image(systemName: "tv")
                        .font(.system(size: 64, weight: .light))
                        .foregroundStyle(Neon.ink)
                    HStack(spacing: 8) {
                        Image(systemName: "speaker.wave.2.fill").foregroundStyle(Neon.muted)
                        ZStack(alignment: .leading) {
                            Capsule().fill(Color.white.opacity(0.1)).frame(width: 100, height: 6)
                            Capsule()
                                .fill(LinearGradient(colors: [Neon.violet, Neon.cyan], startPoint: .leading, endPoint: .trailing))
                                .frame(width: 100 * level, height: 6)
                                .shadow(color: Neon.cyan, radius: 6)
                        }
                    }
                    Text("\(Int(level * 100))")
                        .font(.system(size: 28, weight: .semibold, design: .rounded))
                        .monospacedDigit()
                        .foregroundStyle(Neon.ink)
                }
            }
        }
    }
}

private struct SettingsIllustration: View {
    var body: some View {
        TimelineView(.animation) { ctx in
            let t = ctx.date.timeIntervalSinceReferenceDate
            let step = Int(t / 1.1) % 3
            ZStack {
                Image(systemName: "gearshape.fill")
                    .font(.system(size: 150))
                    .foregroundStyle(Neon.violet.opacity(0.18))
                    .rotationEffect(.degrees(t * 12))
                VStack(spacing: 12) {
                    ForEach(0..<3, id: \.self) { i in
                        let on = (i + step) % 3 != 0
                        HStack(spacing: 12) {
                            RoundedRectangle(cornerRadius: 8, style: .continuous)
                                .fill([Neon.cyan, Neon.violet, Neon.magenta][i])
                                .frame(width: 28, height: 28)
                                .overlay(Image(systemName: ["speaker.wave.2.fill", "iphone.radiowaves.left.and.right", "paintpalette.fill"][i])
                                    .font(.system(size: 13, weight: .semibold)).foregroundStyle(.white))
                            Capsule().fill(Neon.ink.opacity(0.25)).frame(width: 90, height: 8)
                            Spacer(minLength: 0)
                            Capsule()
                                .fill(on ? Neon.cyan : Color.white.opacity(0.15))
                                .frame(width: 46, height: 28)
                                .overlay(Circle().fill(.white).padding(3).offset(x: on ? 9 : -9))
                                .shadow(color: on ? Neon.cyan.opacity(0.6) : .clear, radius: 8)
                                .animation(.spring(response: 0.35, dampingFraction: 0.7), value: on)
                        }
                        .padding(.horizontal, 14)
                        .frame(width: 250, height: 50)
                        .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(Neon.panel))
                        .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(Neon.line))
                    }
                }
            }
        }
    }
}
