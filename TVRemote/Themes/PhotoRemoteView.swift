import SwiftUI

/// A drawn theme: the picture of the remote fills the screen and every drawn key is an
/// invisible hit area laid exactly over it. Pressed, the piece of the picture under the
/// finger sinks in; the volume cap turns with the finger; the D-pad tilts toward the arrow.
/// Only the display has live text, written in the theme's own lettering.
struct PhotoRemoteView: View {
    let theme: PhotoTheme
    @EnvironmentObject var model: AppModel
    @ObservedObject private var antics = RemoteAntics.shared

    @State private var flash: String?
    @State private var flashHide: DispatchWorkItem?

    private var lay: PhotoLayout { theme.layout }
    private var shadow: Color { Palette.current.light ? Color.black.opacity(0.6) : Color.black }

    var body: some View {
        GeometryReader { safe in
            let full = CGSize(width: safe.size.width + safe.safeAreaInsets.leading + safe.safeAreaInsets.trailing,
                              height: safe.size.height + safe.safeAreaInsets.top + safe.safeAreaInsets.bottom)
            let map = PhotoMap(screen: full, photo: PhotoTheme.size, content: lay.content,
                               safeTop: safe.safeAreaInsets.top, safeBottom: safe.safeAreaInsets.bottom)
            ZStack(alignment: .topLeading) {
                backdrop(full)

                Image(theme.image)
                    .resizable()
                    .frame(width: map.image.width, height: map.image.height)
                    .position(x: map.image.midX, y: map.image.midY)
                    .accessibilityHidden(true)

                display(map)

                key(map, lay.top[0], L("Питание")) { send(.power, L("Питание")) }
                key(map, lay.top[1], L("Без звука")) { send(.mute, L("Без звука")) }
                key(map, lay.top[2], L("Домой")) { send(.home, L("Домой")) }
                key(map, lay.top[3], L("Вход")) { send(.tvInput, L("Вход")) }
                key(map, lay.top[4], L("Дизайн")) { model.panel = .design }

                key(map, lay.back, L("Назад")) { send(.back, L("Назад")) }
                key(map, lay.menu, L("Меню")) { send(.menu, L("Меню")) }

                PlushKnob(map: map, center: CGPoint(x: lay.knob.x, y: lay.knob.y), radius: lay.knob.r,
                          value: model.muted ? "—" : "\(model.volume)", image: theme.image) { volumeStep($0) }

                channel(map)

                PlushDPad(map: map, center: CGPoint(x: lay.dpad.x, y: lay.dpad.y), radius: lay.dpad.r,
                          okRadius: lay.ok.r, image: theme.image, okCenter: CGPoint(x: lay.ok.x, y: lay.ok.y)) { key in
                    send(key, PlushRemoteView.name(of: key))
                }

                capsule(map, lay.bottom[0], L("Тачпад")) { model.panel = .touchpad }
                capsule(map, lay.bottom[1], L("Клавиатура")) { model.panel = .keyboard }
                capsule(map, lay.bottom[2], L("Приложения")) { model.panel = .apps }
                capsule(map, lay.bottom[3], L("Настройки")) { model.showSettings = true }

                if ScreenshotMode.showHitAreas { HitAreaOutlines(map: map, layout: lay) }
            }
            .frame(width: full.width, height: full.height)
            .clipped()
            .offset(x: -safe.safeAreaInsets.leading, y: -safe.safeAreaInsets.top)
        }
        .onAppear { FeedbackEngine.shared.prepare() }
    }

    /// Behind the picture on screens wider than it (iPhone SE): the same picture, blurred.
    private func backdrop(_ size: CGSize) -> some View {
        Image(theme.thumbnail)
            .resizable()
            .scaledToFill()
            .frame(width: size.width, height: size.height)
            .blur(radius: 18)
            .overlay(Palette.current.wood.opacity(0.35))
            .clipped()
            .accessibilityHidden(true)
    }

    // MARK: Display

    private func display(_ map: PhotoMap) -> some View {
        let glass = map.rect(x0: lay.screen.x0, y0: lay.screen.y0, x1: lay.screen.x1, y1: lay.screen.y1)
        let rect = glass.insetBy(dx: glass.width * 0.09, dy: glass.height * 0.13)
        let unit = rect.height / 100
        let style = theme.display
        return Button { model.showDevices = true } label: {
            VStack(alignment: .leading, spacing: 6 * unit) {
                HStack(spacing: 7 * unit) {
                    Circle()
                        .fill(statusColor)
                        .frame(width: 10 * unit, height: 10 * unit)
                        .shadow(color: statusColor.opacity(0.8), radius: 3 * unit)
                    DisplayText(text: model.current?.name ?? L("Выберите ТВ"), size: 25 * unit, style: style)
                }
                DisplayText(text: line2, size: 17 * unit, style: style, dim: true)
                    .id(line2)
                    .transition(.opacity)
                HStack(spacing: 7 * unit) {
                    Image(systemName: model.muted ? "speaker.slash.fill" : "speaker.wave.2.fill")
                        .font(.system(size: 14 * unit, weight: .bold))
                        .foregroundStyle(style.ink)
                        .shadow(color: style.glow ? style.ink.opacity(0.8) : .clear, radius: 4 * unit)
                    VolumeSegments(lit: litSegments, unit: unit, style: style)
                    DisplayText(text: model.muted ? "—" : "\(model.volume)", size: 17 * unit, style: style)
                        .frame(minWidth: 30 * unit, alignment: .trailing)
                }
            }
            .lineLimit(1)
            .frame(width: rect.width, height: rect.height, alignment: .leading)
            .contentShape(Rectangle())
            .opacity(model.isOn ? 1 : 0.45)
            .animation(.easeInOut(duration: 0.3), value: model.isOn)
        }
        .buttonStyle(.plain)
        .environment(\.layoutDirection, .leftToRight)
        .position(x: rect.midX, y: rect.midY)
        .accessibilityLabel(L("Выбрать ТВ"))
        .accessibilityValue(statusText)
    }

    private var litSegments: Int {
        guard model.volumeMax > 0, !model.muted else { return 0 }
        return Int((Double(model.volume) / Double(model.volumeMax) * 12).rounded(.up))
    }

    private var statusColor: Color {
        switch model.connection {
        case .connected: return Color(hex: 0x4CD964)
        case .connecting, .pairing: return Color(hex: 0xFFB020)
        case .failed: return Color(hex: 0xFF453A)
        case .idle: return Color(hex: 0x8E8E93)
        }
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

    // MARK: Keys

    private func key(_ map: PhotoMap, _ c: PhotoCircle, _ label: String, action: @escaping () -> Void) -> some View {
        let side = c.r * 2 * map.image.width
        let center = map.point(c.x, c.y)
        let frame = CGRect(x: center.x - side / 2, y: center.y - side / 2, width: side, height: side)
        return Button(action: action) {
            PhotoPiece(map: map, frame: frame, image: theme.image)
        }
        .buttonStyle(PlushPressStyle(shape: AnyShape(Circle()), shadow: shadow))
        .frame(width: side, height: side)
        .position(x: frame.midX, y: frame.midY)
        .accessibilityLabel(label)
    }

    private func capsule(_ map: PhotoMap, _ box: PhotoBox, _ label: String, action: @escaping () -> Void) -> some View {
        let frame = map.rect(x0: box.x0, y0: box.y0, x1: box.x1, y1: box.y1)
        return Button(action: action) {
            PhotoPiece(map: map, frame: frame, image: theme.image)
        }
        .buttonStyle(PlushPressStyle(shape: AnyShape(Capsule()), shadow: shadow))
        .frame(width: frame.width, height: frame.height)
        .position(x: frame.midX, y: frame.midY)
        .accessibilityLabel(label)
    }

    private func channel(_ map: PhotoMap) -> some View {
        let whole = map.rect(x0: lay.channel.x0, y0: lay.channel.y0, x1: lay.channel.x1, y1: lay.channel.y1)
        let top = CGRect(x: whole.minX, y: whole.minY, width: whole.width, height: whole.height / 2)
        let bottom = CGRect(x: whole.minX, y: whole.midY, width: whole.width, height: whole.height / 2)
        let r = whole.width / 2
        return ZStack(alignment: .topLeading) {
            Button { send(.channelUp, L("Канал") + " +") } label: { PhotoPiece(map: map, frame: top, image: theme.image) }
                .buttonStyle(PlushPressStyle(shape: AnyShape(UnevenRoundedRectangle(topLeadingRadius: r, topTrailingRadius: r)),
                                             anchor: .bottom, shadow: shadow))
                .frame(width: top.width, height: top.height)
                .position(x: top.midX, y: top.midY)
                .accessibilityLabel(L("Канал") + " +")
            Button { send(.channelDown, L("Канал") + " −") } label: { PhotoPiece(map: map, frame: bottom, image: theme.image) }
                .buttonStyle(PlushPressStyle(shape: AnyShape(UnevenRoundedRectangle(bottomLeadingRadius: r, bottomTrailingRadius: r)),
                                             anchor: .top, shadow: shadow))
                .frame(width: bottom.width, height: bottom.height)
                .position(x: bottom.midX, y: bottom.midY)
                .accessibilityLabel(L("Канал") + " −")
        }
    }

    // MARK: Actions

    private func send(_ key: TVKey, _ label: String) {
        model.press(key, haptic: false)
        show(label)
    }

    private func show(_ text: String) {
        withAnimation(.easeOut(duration: 0.2)) { flash = text }
        flashHide?.cancel()
        let hide = DispatchWorkItem { withAnimation(.easeOut(duration: 0.25)) { flash = nil } }
        flashHide = hide
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.1, execute: hide)
    }

    private func volumeStep(_ direction: Int) {
        let atTop = model.volumeMax > 0 && model.volume >= model.volumeMax && !model.muted
        let atBottom = model.volume <= 0 && model.connection == .connected
        if (direction > 0 && atTop) || (direction < 0 && atBottom) {
            FeedbackEngine.shared.play(.stop)
            return
        }
        FeedbackEngine.shared.play(.detent)
        model.press(direction > 0 ? .volumeUp : .volumeDown, haptic: false)
        show(L("Громк.") + (direction > 0 ? " +" : " −"))
    }
}

/// Text on a drawn display: glowing on lit screens, printed on paper and LCD.
struct DisplayText: View {
    let text: String
    let size: CGFloat
    let style: DisplayStyle
    var dim = false

    var body: some View {
        let color = dim ? style.dim : style.ink
        Text(text)
            .font(style.font(size))
            .foregroundStyle(color)
            .lineLimit(1)
            .minimumScaleFactor(0.5)
            .shadow(color: style.glow ? color.opacity(0.85) : .clear, radius: size * 0.18)
            .shadow(color: style.glow ? color.opacity(0.4) : .clear, radius: size * 0.5)
    }
}

/// Twelve segments showing the volume level, in the display's ink.
struct VolumeSegments: View {
    let lit: Int
    let unit: CGFloat
    let style: DisplayStyle

    var body: some View {
        HStack(spacing: 3.2 * unit) {
            ForEach(0..<12, id: \.self) { i in
                RoundedRectangle(cornerRadius: 1.6 * unit, style: .continuous)
                    .fill(i < lit ? style.ink : style.ink.opacity(0.16))
                    .frame(width: 7.5 * unit, height: (8 + CGFloat(i) * 0.9) * unit)
                    .shadow(color: style.glow && i < lit ? style.ink.opacity(0.8) : .clear, radius: 3 * unit)
            }
        }
        .frame(height: 19 * unit, alignment: .bottom)
        .animation(.easeOut(duration: 0.15), value: lit)
        .accessibilityHidden(true)
    }
}

/// Debug outlines of every hit area (see `ScreenshotMode.showHitAreas`).
private struct HitAreaOutlines: View {
    let map: PhotoMap
    let layout: PhotoLayout

    private func circle(_ c: PhotoCircle) -> Path {
        let p = map.point(c.x, c.y)
        let r = c.r * map.image.width
        return Path(ellipseIn: CGRect(x: p.x - r, y: p.y - r, width: r * 2, height: r * 2))
    }

    private func box(_ b: PhotoBox, capsule: Bool) -> Path {
        let r = map.rect(x0: b.x0, y0: b.y0, x1: b.x1, y1: b.y1)
        return Path(roundedRect: r, cornerRadius: capsule ? min(r.width, r.height) / 2 : 0)
    }

    private var outlines: [(Path, Color)] {
        var list: [(Path, Color)] = [(box(layout.screen, capsule: false), .cyan)]
        list += layout.top.map { (circle($0), Color.green) }
        list.append((circle(layout.back), .green))
        list.append((circle(layout.menu), .green))
        list.append((circle(layout.knob), .yellow))
        list.append((box(layout.channel, capsule: true), .red))
        list.append((circle(layout.dpad), .pink))
        list.append((circle(layout.ok), .pink))
        list += layout.bottom.map { (box($0, capsule: true), Color.orange) }
        return list
    }

    var body: some View {
        Canvas { ctx, _ in
            for (path, color) in outlines {
                ctx.stroke(path, with: .color(color), lineWidth: 1.5)
            }
        }
        .allowsHitTesting(false)
    }
}
