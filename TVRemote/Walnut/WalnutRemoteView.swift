import SwiftUI

/// Panels that open over the remote from its keys and slide switches.
enum RemotePanel: String, Identifiable {
    case touchpad, keyboard, apps, design
    var id: String { rawValue }

    var title: String {
        switch self {
        case .touchpad: return L("Тачпад")
        case .keyboard: return L("Клавиатура")
        case .apps: return L("Приложения")
        case .design: return L("Дизайн")
        }
    }
}

/// The whole phone is the remote: a walnut body with a dot-matrix display, a row of
/// labelled keys, the big brass volume knob, a channel rocker, a bakelite D-pad and
/// slide switches for the other panels.
///
/// It is laid out once at a fixed design size and scaled to the screen, so it looks
/// the same on an iPhone SE and on a Pro Max and never needs to scroll.
struct WalnutRemoteView: View {
    var snowy = false
    @EnvironmentObject var model: AppModel
    @ObservedObject private var antics = RemoteAntics.shared

    static let designSize = CGSize(width: 366, height: 718)

    /// The last key pressed, shown on the display for a moment.
    @State private var flash: String?
    @State private var flashHide: DispatchWorkItem?
    /// Hits of the volume knob against its top stop in a row; the third one pops a spring out.
    @State private var stopHits: [Date] = []
    @State private var spring: UUID?
    @State private var shake = false
    @State private var sparks: UUID?
    @State private var tube: (date: Date, on: Bool)?

    var body: some View {
        GeometryReader { geo in
            let size = Self.designSize
            let scale = min(geo.size.width / size.width, geo.size.height / size.height, 1.6)
            remote
                .frame(width: size.width, height: size.height)
                .scaleEffect(scale)
                .frame(width: size.width * scale, height: size.height * scale)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .onAppear { FeedbackEngine.shared.prepare() }
        .onChange(of: model.isOn) { on in
            guard !Motion.reduced else { return }
            let change = (date: Date(), on: on)
            tube = change
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.7) { if tube?.date == change.date { tube = nil } }
        }
    }

    private var remote: some View {
        VStack(spacing: 10) {
            display.frame(height: 112).zIndex(1)
            mainPanel.frame(height: 494)
            switches.frame(height: 92)
                .modifier(SnowIf(on: snowy, cornerRadius: 18, seed: 11))
        }
        .overlay {
            if snowy && !Motion.reduced {
                Snowfall().allowsHitTesting(false).accessibilityHidden(true)
            }
        }
    }

    // MARK: Display

    private var display: some View {
        BrassPanel(cornerRadius: 18, screws: false, padding: 7) {
            Button { model.showDevices = true } label: {
                VFDGlass {
                    VStack(alignment: .leading, spacing: 5) {
                        HStack(spacing: 8) {
                            VFDText(text: L("ТВ") + ": " + (model.current?.name ?? "—"), size: 17)
                            Spacer(minLength: 4)
                            LED(color: statusColor, on: true, size: 9)
                        }
                        VFDText(text: line2, size: 15, dim: !model.isConnected)
                            .id(line2)
                            .transition(.asymmetric(insertion: .move(edge: .bottom).combined(with: .opacity), removal: .opacity))
                        HStack(spacing: 8) {
                            VFDText(text: L("Громк.") + " " + (model.muted ? "—" : "\(model.volume)"), size: 15)
                            Spacer(minLength: 4)
                            volumeBars
                        }
                    }
                    .clipped()
                }
                .opacity(model.isOn ? 1 : 0.35)
                .overlay {
                    if let tube {
                        PictureTube(start: tube.date, turningOn: tube.on)
                            .id(tube.date)
                            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                    }
                }
                .animation(.easeInOut(duration: 0.35), value: model.isOn)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(L("Выбрать ТВ"))
            .accessibilityValue(statusText)
        }
        .overlay(alignment: .bottom) {
            // Holiday lights hang from the bottom of the display, in the gap above the keys.
            if snowy {
                Garland().padding(.horizontal, 26).offset(y: 12)
                    .allowsHitTesting(false).accessibilityHidden(true)
            }
        }
        .modifier(SnowIf(on: snowy, cornerRadius: 18, seed: 3))
        .overlay(alignment: .topTrailing) {
            // No TV yet: a spider has had time to weave a web in the corner.
            if model.current == nil {
                SpiderWeb().offset(x: 6, y: -4).transition(.opacity)
            }
        }
    }

    private var volumeBars: some View {
        let lit = Int((volumeFraction * 10).rounded(.up))
        return HStack(spacing: 2) {
            ForEach(0..<10, id: \.self) { i in
                Rectangle()
                    .fill(Walnut.amber.opacity(i < lit ? 1 : 0.16))
                    .frame(width: 7, height: 11)
                    .shadow(color: i < lit ? Walnut.amberGlow : .clear, radius: 3)
            }
        }
        .animation(.easeOut(duration: 0.15), value: lit)
        .accessibilityHidden(true)
    }

    private var line2: String {
        if let flash { return flash }
        if let fact = antics.fact { return fact }
        if antics.asleep { return L("Хррр…") }
        return statusText
    }

    private var statusText: String {
        switch model.connection {
        case .connected: return model.isOn ? L("Подключено") : L("Подключено · экран выключен")
        case .connecting: return L("Подключение…")
        case .pairing: return L("Сопряжение…")
        case .failed: return L("Нет связи")
        case .idle: return model.current == nil ? L("Выберите ТВ") : L("Не подключено")
        }
    }

    private var statusColor: Color {
        switch model.connection {
        case .connected: return Walnut.green
        case .connecting, .pairing: return Walnut.amber
        case .failed, .idle: return Walnut.red
        }
    }

    // MARK: Main panel

    private var mainPanel: some View {
        BrassPanel(cornerRadius: 22, padding: 12) {
            VStack(spacing: 6) {
                topKeys
                HStack(alignment: .center, spacing: 0) {
                    VStack(spacing: 14) {
                        LabeledKey(label: L("Назад"), height: 34, action: { send(.back, L("Назад")) }) {
                            Image(systemName: "arrow.uturn.backward").font(.system(size: 16, weight: .bold))
                        }
                        LabeledKey(label: L("Меню"), height: 34, action: { send(.menu, L("Меню")) }) {
                            Image(systemName: "line.3.horizontal").font(.system(size: 16, weight: .bold))
                        }
                    }
                    .frame(width: 62)
                    Spacer(minLength: 0)
                    VolumeDial(size: 206, fraction: volumeFraction, label: L("Громкость"),
                               value: model.muted ? "—" : "\(model.volume)") { volumeStep($0) }
                        .offset(x: shake ? 3 : 0)
                        .animation(shake ? .linear(duration: 0.05).repeatCount(6, autoreverses: true) : .default, value: shake)
                        .overlay {
                            if let spring { FlyingSpring().id(spring).allowsHitTesting(false) }
                        }
                        .overlay {
                            if snowy {
                                KnobSnow(radius: 206 * 0.33)
                                    .fill(LinearGradient(colors: [.white, WoodSkin.snowShade], startPoint: .top, endPoint: .center))
                                    .shadow(color: Color(red: 0.1, green: 0.15, blue: 0.3).opacity(0.4), radius: 2, y: 2)
                                    .allowsHitTesting(false).accessibilityHidden(true)
                            }
                        }
                        .zIndex(2)
                    Spacer(minLength: 0)
                    ChannelRocker(label: L("Канал"),
                                  up: { send(.channelUp, L("Канал") + " +", feedback: false) },
                                  down: { send(.channelDown, L("Канал") + " −", feedback: false) })
                        .frame(width: 62)
                }
                .frame(height: 206)
                BakeliteDPad(size: 174) { key in send(key, name(of: key), feedback: false) }
                    .frame(maxHeight: .infinity)
            }
        }
        .modifier(SnowIf(on: snowy, cornerRadius: 22, seed: 5))
        .overlay {
            if antics.asleep {
                SleepOverlay { antics.wake() }
                    .transition(.opacity)
            }
        }
    }

    private var topKeys: some View {
        HStack(alignment: .top, spacing: 7) {
            LabeledKey(label: L("Питание"), finish: .red, ledColor: Walnut.red, ledOn: model.isOn, height: 34, labelSize: 9.5, labelTracking: 0.8, action: power) {
                Image(systemName: "power").font(.system(size: 17, weight: .heavy))
            }
            .overlay { if let sparks { SparkBurst().id(sparks).allowsHitTesting(false) } }
            LabeledKey(label: L("Без звука"), ledColor: Walnut.amber, ledOn: model.muted, height: 34, labelSize: 9.5, labelTracking: 0.8,
                       action: { send(.mute, L("Без звука")) }) {
                Image(systemName: model.muted ? "speaker.slash.fill" : "speaker.wave.2.fill")
                    .font(.system(size: 15, weight: .bold))
                    .contentTransition(.symbolEffect(.replace))
            }
            LabeledKey(label: L("Домой"), height: 34, labelSize: 9.5, labelTracking: 0.8, action: { send(.home, L("Домой")) }) {
                Image(systemName: "house.fill").font(.system(size: 15, weight: .bold))
            }
            LabeledKey(label: L("Вход"), height: 34, labelSize: 9.5, labelTracking: 0.8, action: { send(.tvInput, L("Вход")) }) {
                Image(systemName: "tv").font(.system(size: 15, weight: .bold))
            }
            LabeledKey(label: L("Дизайн"), finish: .dark, ledColor: Walnut.amber, ledOn: true, height: 34, labelSize: 9.5, labelTracking: 0.8,
                       action: { model.panel = .design }) {
                Image(systemName: "paintpalette.fill").font(.system(size: 15, weight: .bold))
            }
        }
        .frame(height: 74, alignment: .top)
    }

    // MARK: Slide switches

    private var switches: some View {
        BrassPanel(cornerRadius: 18, screws: false, padding: 10) {
            HStack(spacing: 4) {
                SlideSwitch(label: L("Тачпад"), isOn: model.panel == .touchpad) { model.panel = .touchpad }
                SlideSwitch(label: L("Клавиатура"), isOn: model.panel == .keyboard) { model.panel = .keyboard }
                SlideSwitch(label: L("Приложения"), isOn: model.panel == .apps) { model.panel = .apps }
                SlideSwitch(label: L("Настройки"), isOn: model.showSettings) { model.showSettings = true }
            }
        }
    }

    // MARK: Actions

    private func power() {
        send(.power, L("Питание"))
        guard !Motion.reduced else { return }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.06) { FeedbackEngine.shared.play(.spark) }
        let id = UUID()
        sparks = id
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.7) { if sparks == id { sparks = nil } }
    }

    /// Key caps click by themselves; `feedback` adds a click for controls that don't.
    private func send(_ key: TVKey, _ label: String, feedback: Bool = false) {
        if feedback { FeedbackEngine.shared.play(.button) }
        model.press(key, haptic: false)
        show(label)
    }

    private func show(_ text: String) {
        withAnimation(.spring(response: 0.25, dampingFraction: 0.8)) { flash = "▶ " + text.uppercased(with: appLocale) }
        flashHide?.cancel()
        let hide = DispatchWorkItem { withAnimation(.easeOut(duration: 0.25)) { flash = nil } }
        flashHide = hide
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.1, execute: hide)
    }

    private func name(of key: TVKey) -> String {
        switch key {
        case .dpadUp: return "▲"
        case .dpadDown: return "▼"
        case .dpadLeft: return "◀"
        case .dpadRight: return "▶"
        default: return "OK"
        }
    }

    /// One step of the volume knob. At 0 or at the maximum the knob "hits the stop"
    /// instead of sending a command.
    private func volumeStep(_ direction: Int) {
        let atTop = model.volumeMax > 0 && model.volume >= model.volumeMax && !model.muted
        let atBottom = model.volume <= 0 && model.connection == .connected
        if (direction > 0 && atTop) || (direction < 0 && atBottom) {
            FeedbackEngine.shared.play(.stop)
            if direction > 0 { hitTopStop() }
            return
        }
        stopHits = []
        FeedbackEngine.shared.play(.detent)
        model.press(direction > 0 ? .volumeUp : .volumeDown, haptic: false)
        show(L("Громк.") + (direction > 0 ? " +" : " −"))
    }

    /// Keep turning past the maximum and the knob shakes; the third hit pops a spring out.
    private func hitTopStop() {
        let now = Date()
        stopHits = stopHits.filter { now.timeIntervalSince($0) < 2 } + [now]
        if !Motion.reduced {
            shake = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) { shake = false }
        }
        guard stopHits.count >= 3 else { return }
        stopHits = []
        FeedbackEngine.shared.play(.boing)
        guard !Motion.reduced else { return }
        let id = UUID()
        spring = id
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) { if spring == id { spring = nil } }
    }

    private var volumeFraction: Double {
        guard model.volumeMax > 0, !model.muted else { return 0 }
        return min(1, Double(model.volume) / Double(model.volumeMax))
    }
}

/// An old picture tube switching off (the picture collapses to a line, then a dot)
/// or on (the reverse), drawn over the display.
struct PictureTube: View {
    let start: Date
    let turningOn: Bool

    var body: some View {
        TimelineView(.animation) { timeline in
            let raw = min(1, timeline.date.timeIntervalSince(start) / 0.55)
            let p = turningOn ? 1 - raw : raw
            let lineAlpha: Double = raw >= 1 ? 0 : (turningOn ? 1 - raw * 0.9 : 1)
            GeometryReader { geo in
                let height = p < 0.5 ? geo.size.height * (1 - p * 1.94) : 2.5
                let width = p < 0.5 ? geo.size.width : max(3, geo.size.width * (1 - (p - 0.5) * 2.1))
                ZStack {
                    Color.black.opacity(0.55 * p)
                    Capsule()
                        .fill(Walnut.amber)
                        .frame(width: width, height: height)
                        .shadow(color: Walnut.amberGlow, radius: 6)
                        .opacity(lineAlpha)
                }
                .frame(width: geo.size.width, height: geo.size.height)
            }
        }
        .allowsHitTesting(false)
    }
}

/// Seeded pseudo-random numbers: the same wood grain and sparks every time.
struct SeededRandom {
    private var state: UInt64
    init(seed: UInt64) { state = seed }
    mutating func next() -> CGFloat {
        state = state &* 6_364_136_223_846_793_005 &+ 1_442_695_040_888_963_407
        return CGFloat((state >> 33) % 10_000) / 10_000
    }
}

/// Adds a snow drift on top of a panel only in the winter design.
private struct SnowIf: ViewModifier {
    let on: Bool
    let cornerRadius: CGFloat
    let seed: UInt64

    func body(content: Content) -> some View {
        if on {
            content.snowDrift(cornerRadius: cornerRadius, seed: seed)
        } else {
            content
        }
    }
}
