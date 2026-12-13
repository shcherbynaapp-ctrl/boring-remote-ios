import SwiftUI

/// The "Walnut" design: the whole phone is one wooden remote. Walnut body, brass frames
/// on little screws, cream key caps, a dark bakelite D-pad and an amber dot-matrix display.
/// Everything is drawn in code. Fonts: Oswald (labels) and Playfair Display (titles),
/// both SIL Open Font License, bundled in TVRemote/Fonts.
enum Walnut {
    static var woodLight: Color { Palette.current.woodLight }
    static var wood: Color { Palette.current.wood }
    static var woodDark: Color { Palette.current.woodDark }
    static var panelWood: Color { Palette.current.panelWood }
    static var brassLight: Color { Palette.current.brassLight }
    static var brass: Color { Palette.current.brass }
    static var brassDark: Color { Palette.current.brassDark }
    static var cream: Color { Palette.current.cream }
    static var creamShade: Color { Palette.current.creamShade }
    static var well: Color { Palette.current.well }
    static var wellDeep: Color { Palette.current.wellDeep }
    static var ink: Color { Palette.current.ink }
    static var label: Color { Palette.current.label }
    static var labelDim: Color { Palette.current.labelDim }
    static var amber: Color { Palette.current.amber }
    static var amberGlow: Color { Palette.current.amberGlow }
    static var red: Color { Palette.current.red }
    static var redLight: Color { Palette.current.redLight }
    static var green: Color { Palette.current.green }
    static var bakeliteLight: Color { Palette.current.bakeliteLight }
    static var bakelite: Color { Palette.current.bakelite }
    static var creamSide: Color { Palette.current.creamSide }
    static var keySide: Color { Palette.current.keySide }

    static var brassGradient: LinearGradient {
        LinearGradient(colors: [brassLight, brass, brassDark, brassLight.opacity(0.9)], startPoint: .top, endPoint: .bottom)
    }
}

/// Bundled fonts. Letters a font lacks (Arabic, Hindi, Thai…) fall back to the system font.
enum WFont {
    /// Narrow engraved labels: "VOLUME", "POWER".
    /// The lettering follows the chosen design: serif for wood and paint, narrow capitals
    /// for neon and metal, rounded letters for the soft designs.
    static func label(_ size: CGFloat) -> Font {
        Palette.current.lettering == .soft ? .system(size: size, weight: .bold, design: .rounded) : .custom("Oswald-SemiBold", size: size)
    }
    static func labelMedium(_ size: CGFloat) -> Font {
        Palette.current.lettering == .soft ? .system(size: size, weight: .semibold, design: .rounded) : .custom("Oswald-Medium", size: size)
    }
    /// Big titles.
    static func title(_ size: CGFloat) -> Font { Palette.current.titleFont(size) }
    static func titleBold(_ size: CGFloat) -> Font {
        switch Palette.current.lettering {
        case .classic: return .custom("PlayfairDisplay-Bold", size: size)
        case .tech: return .custom("Oswald-Medium", size: size)
        case .soft: return .system(size: size * 0.94, weight: .bold, design: .rounded)
        }
    }
    /// Handwritten-looking notes of the grumpy old remote.
    static func note(_ size: CGFloat) -> Font {
        switch Palette.current.lettering {
        case .classic: return .custom("PlayfairDisplay-SemiBoldItalic", size: size)
        case .tech: return .system(size: size * 0.9, weight: .medium, design: .monospaced).italic()
        case .soft: return .system(size: size * 0.95, weight: .semibold, design: .rounded).italic()
        }
    }
    /// The dot-matrix display.
    static func display(_ size: CGFloat) -> Font { .system(size: size, weight: .heavy, design: .monospaced) }
}

// MARK: - Wood

/// Full-screen walnut with vertical grain. Drawn once (same pattern every time).
struct WalnutBackground: View {
    var body: some View {
        if let image = Palette.current.backdrop {
            ThemeBackdrop(palette: Palette.current, image: image)
                .ignoresSafeArea()
                .allowsHitTesting(false)
                .accessibilityHidden(true)
        } else {
            walnut
        }
    }

    private var walnut: some View {
        WalnutGrain(base: [Walnut.woodLight, Walnut.wood, Walnut.woodLight.opacity(0.9), Walnut.woodDark], seed: 5)
            .overlay(RadialGradient(colors: [.clear, .black.opacity(0.45)], center: UnitPoint(x: 0.5, y: 0.42),
                                    startRadius: 180, endRadius: 620))
            .ignoresSafeArea()
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }
}

/// Vertical wood grain: long wavy lines of different darkness, with a few knots of flame.
struct WalnutGrain: View {
    var base: [Color] = [Walnut.panelWood, Walnut.woodDark]
    var seed: UInt64 = 9

    var body: some View {
        Canvas { ctx, size in
            ctx.fill(Path(CGRect(origin: .zero, size: size)),
                     with: .linearGradient(Gradient(colors: base), startPoint: .zero,
                                           endPoint: CGPoint(x: size.width, y: size.height * 0.4)))
            var rng = SeededRandom(seed: seed)
            var x: CGFloat = -4
            while x < size.width + 4 {
                let amplitude = 1.5 + rng.next() * 6
                let phase = rng.next() * 6.28
                let frequency = 0.006 + rng.next() * 0.02
                let bend = (rng.next() - 0.5) * 14
                var path = Path()
                path.move(to: CGPoint(x: x, y: -4))
                var y: CGFloat = -4
                while y <= size.height + 8 {
                    let flame = bend * sin(y / max(size.height, 1) * .pi)
                    path.addLine(to: CGPoint(x: x + amplitude * sin(y * frequency + phase) + flame, y: y))
                    y += 6
                }
                let dark = rng.next()
                ctx.stroke(path, with: .color(Walnut.wellDeep.opacity(0.10 + dark * 0.35)),
                           lineWidth: 0.5 + rng.next() * 2.2)
                if rng.next() > 0.82 {
                    ctx.stroke(path.offsetBy(dx: 1.2, dy: 0), with: .color(Color.white.opacity(0.05)), lineWidth: 0.8)
                }
                x += 2 + rng.next() * 5
            }
        }
        .allowsHitTesting(false)
    }
}

// MARK: - Brass frame

/// A recessed wooden panel in a brass frame, with optional screws in the corners.
struct BrassPanel<Content: View>: View {
    var cornerRadius: CGFloat = 18
    var screws = true
    var padding: CGFloat = 0
    @ViewBuilder var content: Content

    var body: some View {
        content
            .padding(padding)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background {
                ZStack {
                    ThemedPanelFill()
                    // Inner shadow: the panel sits below the body
                    RoundedRectangle(cornerRadius: cornerRadius - 3, style: .continuous)
                        .stroke(Color.black.opacity(Palette.current.light ? 0.12 : 0.6), lineWidth: 6)
                        .blur(radius: 5)
                }
                .clipShape(RoundedRectangle(cornerRadius: cornerRadius - 3, style: .continuous))
            }
            .overlay {
                if screws {
                    GeometryReader { geo in
                        ForEach(0..<4, id: \.self) { i in
                            Screw(angle: Double(i) * 37 + 20)
                                .position(x: i % 2 == 0 ? 10 : geo.size.width - 10,
                                          y: i < 2 ? 10 : geo.size.height - 10)
                        }
                    }
                    .allowsHitTesting(false)
                }
            }
            .padding(3)
            .background(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous).fill(Walnut.brassGradient))
            .shadow(color: .black.opacity(0.55), radius: 8, y: 5)
    }
}

struct Screw: View {
    var angle: Double = 30
    var body: some View {
        Circle()
            .fill(RadialGradient(colors: [Walnut.brassLight, Walnut.brassDark], center: UnitPoint(x: 0.35, y: 0.3),
                                 startRadius: 0, endRadius: 6))
            .frame(width: 9, height: 9)
            .overlay(Capsule().fill(Walnut.brassDark.opacity(0.9)).frame(width: 7, height: 1.4).rotationEffect(.degrees(angle)))
            .shadow(color: .black.opacity(0.6), radius: 1, y: 1)
            .accessibilityHidden(true)
    }
}

// MARK: - Labels and LEDs

/// Narrow capitals engraved into the wood.
struct EngravedLabel: View {
    let text: String
    var size: CGFloat = 10.5
    var color: Color = Walnut.label
    var tracking: CGFloat = 1.6

    var body: some View {
        Text(text.uppercased(with: appLocale))
            .font(WFont.label(size))
            .tracking(tracking)
            .foregroundStyle(color)
            .shadow(color: Palette.current.light ? .clear : .black.opacity(0.7), radius: 0, y: -1)
            .shadow(color: Palette.current.lift, radius: 0, y: 1)
            .lineLimit(1)
            .minimumScaleFactor(0.6)
    }
}

struct LED: View {
    var color: Color
    var on: Bool
    var size: CGFloat = 8

    var body: some View {
        Circle()
            .fill(on ? color : Palette.current.ledOff)
            .overlay(Circle().fill(RadialGradient(colors: [.white.opacity(on ? 0.7 : 0.15), .clear],
                                                  center: UnitPoint(x: 0.35, y: 0.3), startRadius: 0, endRadius: size * 0.5)))
            .frame(width: size, height: size)
            .shadow(color: on ? color : .clear, radius: on ? 5 : 0)
            .overlay(Circle().stroke(Color.black.opacity(0.5), lineWidth: 0.8))
            .animation(.easeOut(duration: 0.12), value: on)
            .accessibilityHidden(true)
    }
}

// MARK: - Key caps

enum KeyFinish {
    case cream, red, dark

    var top: Color {
        switch self {
        case .cream: return Walnut.cream
        case .red: return Walnut.redLight
        case .dark: return Walnut.bakeliteLight
        }
    }
    var bottom: Color {
        switch self {
        case .cream: return Walnut.creamShade
        case .red: return Walnut.red
        case .dark: return Walnut.bakelite
        }
    }
    var side: Color {
        switch self {
        case .cream: return Walnut.creamSide
        case .red: return Color(red: 0.55, green: 0.10, blue: 0.05)
        case .dark: return Walnut.keySide
        }
    }
    var ink: Color {
        switch self {
        case .cream: return Walnut.ink
        case .red: return .white
        case .dark: return Walnut.label
        }
    }
}

/// A chunky key cap sitting in a dark well. Pressed, it sinks into the well
/// (its side disappears and the shadow shrinks), clicks and vibrates.
/// Held for more than two seconds it starts to sweat and complain.
struct KeyCapStyle: ButtonStyle {
    var finish: KeyFinish = .cream
    var height: CGFloat = 32
    var cornerRadius: CGFloat = 8
    var onPress: ((Bool) -> Void)? = nil

    func makeBody(configuration: Configuration) -> some View {
        KeyCap(configuration: configuration, finish: finish, height: height, cornerRadius: cornerRadius, onPress: onPress)
    }
}

private struct KeyCap: View {
    let configuration: ButtonStyleConfiguration
    let finish: KeyFinish
    let height: CGFloat
    let cornerRadius: CGFloat
    let onPress: ((Bool) -> Void)?
    @Environment(\.isEnabled) private var enabled
    @State private var tired = false
    @State private var tiring: DispatchWorkItem?

    private let travel: CGFloat = 4

    var body: some View {
        let pressed = configuration.isPressed
        let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
        ZStack(alignment: .top) {
            // The side of the cap, visible below it while it is up
            shape.fill(finish.side)
                .offset(y: travel)
            configuration.label
                .font(WFont.label(16))
                .foregroundStyle(finish.ink.opacity(enabled ? 1 : 0.4))
                .frame(maxWidth: .infinity)
                .frame(height: height)
                .background(shape.fill(LinearGradient(colors: [finish.top, finish.bottom], startPoint: .top, endPoint: .bottom)))
                .overlay(shape.stroke(Color.white.opacity(0.45), lineWidth: 1).mask(LinearGradient(colors: [.white, .clear], startPoint: .top, endPoint: .center)))
                .overlay(shape.fill(Color.black.opacity(pressed ? 0.08 : 0)))
                .offset(y: pressed ? travel : 0)
        }
        .frame(height: height + travel)
        .padding(3)
        .background(RoundedRectangle(cornerRadius: cornerRadius + 3, style: .continuous).fill(Walnut.well)
            .shadow(color: Palette.current.lift, radius: 0, y: 1))
        .shadow(color: finish == .red ? Walnut.red.opacity(pressed ? 0.9 : 0.5) : .clear, radius: pressed ? 14 : 8)
        .contentShape(Rectangle())
        .animation(.spring(response: 0.12, dampingFraction: 0.55), value: pressed)
        .overlay(alignment: .top) {
            if tired {
                Text(L("Ну хватит…"))
                    .font(.system(size: 12, weight: .heavy, design: .rounded))
                    .foregroundStyle(Walnut.ink)
                    .lineLimit(1)
                    .fixedSize()
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(Capsule().fill(Walnut.cream))
                    .shadow(color: .black.opacity(0.4), radius: 3, y: 2)
                    .offset(y: -30)
                    .transition(.scale(scale: 0.5, anchor: .bottom).combined(with: .opacity))
                    .allowsHitTesting(false)
                    .accessibilityHidden(true)
            }
        }
        .overlay(alignment: .topTrailing) {
            if tired {
                Image(systemName: "drop.fill")
                    .font(.system(size: 10))
                    .foregroundStyle(Color(red: 0.55, green: 0.85, blue: 1))
                    .offset(x: 2, y: -4)
                    .transition(.opacity)
                    .accessibilityHidden(true)
            }
        }
        .onChange(of: pressed) { isPressed in
            onPress?(isPressed)
            if isPressed {
                FeedbackEngine.shared.play(.button)
                let work = DispatchWorkItem {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) { tired = true }
                    FeedbackEngine.shared.play(.stop)
                }
                tiring = work
                DispatchQueue.main.asyncAfter(deadline: .now() + 2.2, execute: work)
            } else {
                FeedbackEngine.shared.play(.release)
                tiring?.cancel()
                tiring = nil
                if tired {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
                        withAnimation(.easeOut(duration: 0.3)) { tired = false }
                    }
                }
            }
        }
    }
}

/// A key with an engraved label above it and, optionally, an LED below that blinks on every press.
struct LabeledKey<Icon: View>: View {
    let label: String
    var finish: KeyFinish = .cream
    var ledColor: Color? = nil
    var ledOn = false
    var height: CGFloat = 32
    var labelSize: CGFloat = 10.5
    var labelTracking: CGFloat = 1.6
    let action: () -> Void
    @ViewBuilder var icon: Icon
    @State private var blink = false

    var body: some View {
        VStack(spacing: 5) {
            EngravedLabel(text: label, size: labelSize, tracking: labelTracking)
            Button(action: action) { icon }
                .buttonStyle(KeyCapStyle(finish: finish, height: height, onPress: { p in
                    if p { blink = true } else { DispatchQueue.main.asyncAfter(deadline: .now() + 0.12) { blink = false } }
                }))
                .accessibilityLabel(label)
            if let ledColor {
                LED(color: ledColor, on: ledOn != blink)
                    .padding(.top, 2)
            }
        }
    }
}

// MARK: - Dot-matrix display

/// Amber dots in a grid. Used as the "ink" of the display: text is cut out of it.
struct DotGrid: View {
    var pitch: CGFloat = 2.5
    var color: Color = Walnut.amber

    var body: some View {
        Canvas { ctx, size in
            var path = Path()
            let r = pitch * 0.42
            var y: CGFloat = pitch / 2
            while y < size.height {
                var x: CGFloat = pitch / 2
                while x < size.width {
                    path.addEllipse(in: CGRect(x: x - r, y: y - r, width: r * 2, height: r * 2))
                    x += pitch
                }
                y += pitch
            }
            ctx.fill(path, with: .color(color))
        }
    }
}

/// Text made of glowing amber dots, like a vacuum fluorescent display.
struct VFDText: View {
    let text: String
    var size: CGFloat = 16
    var dim = false

    var body: some View {
        let shaped = Text(text).font(WFont.display(size)).tracking(1)
        shaped
            .lineLimit(1)
            .minimumScaleFactor(0.55)
            .foregroundStyle(.clear)
            .overlay {
                DotGrid(pitch: max(2, size * 0.155), color: Walnut.amber.opacity(dim ? 0.35 : 1))
                    .mask(shaped.lineLimit(1).minimumScaleFactor(0.55).frame(maxWidth: .infinity, alignment: .leading))
                    .shadow(color: Walnut.amberGlow.opacity(dim ? 0.2 : 0.9), radius: 3)
                    .shadow(color: Walnut.amberGlow.opacity(dim ? 0 : 0.45), radius: 9)
            }
            .accessibilityLabel(text)
    }
}

/// The dark glass of the display, with scan lines and a soft reflection.
struct VFDGlass<Content: View>: View {
    @ViewBuilder var content: Content
    private var glassIsLight: Bool { Palette.current.lightGlass }

    var body: some View {
        content
            .padding(.horizontal, 14)
            .padding(.vertical, 9)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .background(RadialGradient(colors: [Palette.current.glassTop, Palette.current.glassBottom],
                                       center: .top, startRadius: 0, endRadius: 260))
            .overlay {
                Canvas { ctx, size in
                    var y: CGFloat = 0
                    var lines = Path()
                    while y < size.height { lines.addRect(CGRect(x: 0, y: y, width: size.width, height: 1)); y += 3 }
                    ctx.fill(lines, with: .color(.black.opacity(glassIsLight ? 0.04 : 0.22)))
                }
                .allowsHitTesting(false)
            }
            .overlay(LinearGradient(colors: [.white.opacity(0.07), .clear], startPoint: .top, endPoint: .center).allowsHitTesting(false))
            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).stroke(Color.black.opacity(glassIsLight ? 0.25 : 0.8), lineWidth: 2))
    }
}

// MARK: - Settings toggle

/// A chrome lever toggle like on an old amplifier: up is on, down is off.
struct LeverToggleStyle: ToggleStyle {
    func makeBody(configuration: Configuration) -> some View {
        Button {
            FeedbackEngine.shared.play(.toggle)
            configuration.isOn.toggle()
        } label: {
            HStack(spacing: 12) {
                configuration.label
                Spacer(minLength: 8)
                ZStack {
                    Circle()
                        .fill(RadialGradient(colors: [Walnut.brassLight, Walnut.brassDark], center: UnitPoint(x: 0.35, y: 0.3),
                                             startRadius: 0, endRadius: 14))
                        .frame(width: 24, height: 24)
                        .shadow(color: .black.opacity(0.6), radius: 2, y: 1)
                    Capsule()
                        .fill(LinearGradient(colors: [Color(white: 0.55), .white, Color(white: 0.5)], startPoint: .leading, endPoint: .trailing))
                        .frame(width: 6, height: 22)
                        .overlay(alignment: configuration.isOn ? .top : .bottom) {
                            Circle()
                                .fill(RadialGradient(colors: [.white, Color(white: 0.55)], center: UnitPoint(x: 0.35, y: 0.3),
                                                     startRadius: 0, endRadius: 7))
                                .frame(width: 12, height: 12)
                                .offset(y: configuration.isOn ? -5 : 5)
                        }
                        .offset(y: configuration.isOn ? -10 : 10)
                        .shadow(color: .black.opacity(0.5), radius: 2, y: 2)
                }
                .frame(width: 30, height: 50)
                .animation(.spring(response: 0.2, dampingFraction: 0.5), value: configuration.isOn)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        // VoiceOver reads it as a normal switch with its on/off state.
        .accessibilityRepresentation { Toggle(isOn: configuration.$isOn) { configuration.label } }
    }
}

// MARK: - Slide switch

/// A slider in a slot: tap it and the knob slides to the right with a click.
struct SlideSwitch: View {
    let label: String
    let isOn: Bool
    let action: () -> Void

    var body: some View {
        Button {
            FeedbackEngine.shared.play(.toggle)
            action()
        } label: {
            VStack(spacing: 12) {
                EngravedLabel(text: label, size: 10, color: isOn ? Walnut.amber : Walnut.label)
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(Walnut.wellDeep)
                        .frame(height: 8)
                        .overlay(Capsule().stroke(Color.white.opacity(0.12), lineWidth: 1).offset(y: 1))
                    Circle()
                        .fill(RadialGradient(colors: [Walnut.bakeliteLight, Walnut.keySide],
                                             center: UnitPoint(x: 0.35, y: 0.3), startRadius: 0, endRadius: 14))
                        .overlay(Circle().stroke(Walnut.brass, lineWidth: 2))
                        .overlay(Capsule().fill(Walnut.brassLight.opacity(0.7)).frame(width: 2, height: 10))
                        .frame(width: 26, height: 26)
                        .shadow(color: .black.opacity(0.6), radius: 3, y: 3)
                        .offset(x: isOn ? 44 : -4)
                }
                .frame(width: 66)
                .animation(.spring(response: 0.3, dampingFraction: 0.6), value: isOn)
            }
            .frame(maxWidth: .infinity)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
        .accessibilityAddTraits(isOn ? [.isButton, .isSelected] : .isButton)
    }
}
