import SwiftUI

// MARK: - Volume dial

/// The big brass volume knob in a scale from 0 to 10. Turn it with one finger: every
/// `stepDegrees` is one step with a click. An amber dot on the scale shows the TV's
/// real volume. VoiceOver: swipe up or down to adjust.
struct VolumeDial: View {
    let size: CGFloat
    let fraction: Double
    let label: String
    let value: String
    var stepDegrees: Double = 15
    var maxStepsPerSecond: Double = 12
    let onStep: (Int) -> Void

    @State private var angle: Double = -48
    @State private var lastTouchAngle: Double?
    @State private var accumulated: Double = 0
    @State private var lastStep = Date.distantPast

    private var ringRadius: CGFloat { size * 0.33 }

    var body: some View {
        ZStack {
            scale
            knob
                .frame(width: ringRadius * 2, height: ringRadius * 2)
                .contentShape(Circle().scale(1.25))
                .gesture(turn)
            EngravedLabel(text: label, size: 11)
                .frame(width: size * 0.42)
                .offset(y: size * 0.44)
        }
        .frame(width: size, height: size)
        .accessibilityElement()
        .accessibilityLabel(label)
        .accessibilityValue(value)
        .accessibilityAdjustableAction { direction in
            switch direction {
            case .increment: step(1)
            case .decrement: step(-1)
            @unknown default: break
            }
        }
    }

    /// Ticks, numbers and the amber volume marker.
    private var scale: some View {
        Canvas { ctx, canvas in
            drawScale(ctx, canvas: canvas)
        }
        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: fraction)
        .allowsHitTesting(false)
    }

    /// A point on a circle around `c`; `degrees` is 0 at 3 o'clock, clockwise.
    private static func point(_ c: CGPoint, _ radius: CGFloat, _ degrees: Double) -> CGPoint {
        let a: Double = degrees * Double.pi / 180
        let x: CGFloat = c.x + radius * CGFloat(cos(a))
        let y: CGFloat = c.y + radius * CGFloat(sin(a))
        return CGPoint(x: x, y: y)
    }

    private func drawScale(_ ctx: GraphicsContext, canvas: CGSize) {
        let c = CGPoint(x: canvas.width / 2, y: canvas.height / 2)
        let r1: CGFloat = size * 0.36
        let r2: CGFloat = size * 0.385
        let r3: CGFloat = size * 0.40
        let rText: CGFloat = size * 0.455
        var ticks = Path()
        var bigTicks = Path()
        for i in 0...40 {
            let degrees: Double = -225 + Double(i) * 6.75
            let big: Bool = i % 4 == 0
            let outer: CGFloat = big ? r3 : r2
            var tick = Path()
            tick.move(to: Self.point(c, r1, degrees))
            tick.addLine(to: Self.point(c, outer, degrees))
            if big {
                bigTicks.addPath(tick)
                let label = Text(String(i / 4)).font(WFont.label(size * 0.06)).foregroundColor(Walnut.label)
                ctx.draw(ctx.resolve(label), at: Self.point(c, rText, degrees))
            } else {
                ticks.addPath(tick)
            }
        }
        ctx.stroke(ticks, with: .color(Walnut.label.opacity(0.85)), lineWidth: 1.2)
        ctx.stroke(bigTicks, with: .color(Walnut.label), lineWidth: 2.2)
        // The real volume of the TV
        let f: Double = min(1, max(0, fraction))
        let p = Self.point(c, r1 - 7, -225 + f * 270)
        ctx.fill(Path(ellipseIn: CGRect(x: p.x - 6, y: p.y - 6, width: 12, height: 12)), with: .color(Walnut.amberGlow.opacity(0.35)))
        ctx.fill(Path(ellipseIn: CGRect(x: p.x - 3, y: p.y - 3, width: 6, height: 6)), with: .color(Walnut.amber))
    }

    private var knob: some View {
        let r = ringRadius
        return ZStack {
            Circle().fill(Walnut.brassGradient)
            Circle().fill(Color(red: 0.23, green: 0.12, blue: 0.05)).padding(r * 0.08)
            // Knurled grip, turns with the knob
            Canvas { ctx, s in
                let c = CGPoint(x: s.width / 2, y: s.height / 2)
                var dark = Path(), light = Path()
                for i in 0..<72 {
                    let degrees = Double(i) * 5
                    var seg = Path()
                    seg.move(to: Self.point(c, r * 0.74, degrees))
                    seg.addLine(to: Self.point(c, r * 0.89, degrees))
                    if i % 2 == 0 { dark.addPath(seg) } else { light.addPath(seg) }
                }
                ctx.stroke(dark, with: .color(Color(red: 0.12, green: 0.05, blue: 0.02)), lineWidth: 2.2)
                ctx.stroke(light, with: .color(Color(red: 0.42, green: 0.25, blue: 0.15)), lineWidth: 2.2)
            }
            .rotationEffect(.degrees(angle))
            Circle()
                .fill(RadialGradient(colors: [Color(red: 1, green: 0.95, blue: 0.77), Color(red: 0.85, green: 0.71, blue: 0.41), Color(red: 0.49, green: 0.36, blue: 0.13)],
                                     center: UnitPoint(x: 0.4, y: 0.35), startRadius: 0, endRadius: r * 0.9))
                .padding(r * 0.32)
                .shadow(color: .black.opacity(0.5), radius: 4, y: 3)
            // Brushed-metal rings on the cap
            Circle()
                .fill(AngularGradient(colors: [.white.opacity(0.25), .clear, .white.opacity(0.18), .clear, .white.opacity(0.25)], center: .center))
                .padding(r * 0.32)
            Capsule()
                .fill(Color(red: 0.23, green: 0.12, blue: 0.05))
                .frame(width: max(3, r * 0.07), height: r * 0.3)
                .offset(y: -r * 0.42)
                .rotationEffect(.degrees(angle))
        }
        .shadow(color: .black.opacity(0.55), radius: 10, y: 8)
    }

    private var turn: some Gesture {
        DragGesture(minimumDistance: 0)
            .onChanged { drag in
                let center = CGPoint(x: ringRadius, y: ringRadius)
                let touch = Double(atan2(drag.location.y - center.y, drag.location.x - center.x)) * 180 / .pi
                if let last = lastTouchAngle {
                    var delta = touch - last
                    if delta > 180 { delta -= 360 }
                    if delta < -180 { delta += 360 }
                    angle += delta
                    accumulated += delta
                    while abs(accumulated) >= stepDegrees {
                        let direction = accumulated > 0 ? 1 : -1
                        accumulated -= Double(direction) * stepDegrees
                        if Date().timeIntervalSince(lastStep) >= 1 / maxStepsPerSecond {
                            lastStep = Date()
                            onStep(direction)
                        }
                    }
                } else {
                    FeedbackEngine.shared.prepare()
                }
                lastTouchAngle = touch
            }
            .onEnded { _ in
                lastTouchAngle = nil
                accumulated = 0
            }
    }

    private func step(_ direction: Int) {
        withAnimation(.spring(response: 0.2, dampingFraction: 0.6)) { angle += Double(direction) * stepDegrees }
        onStep(direction)
    }
}

// MARK: - Bakelite D-pad

/// A dark bakelite disc in a brass ring with four sectors and a brass OK in the middle.
/// Pressing a sector tilts the whole disc towards it and lights its arrow.
struct BakeliteDPad: View {
    let size: CGFloat
    let press: (TVKey) -> Void
    @State private var pressed: TVKey?

    private struct SectorInfo: Hashable {
        let key: TVKey
        let angle: Double
        let name: String
    }

    private let sectors: [SectorInfo] = [
        SectorInfo(key: .dpadUp, angle: -90, name: "up"), SectorInfo(key: .dpadRight, angle: 0, name: "right"),
        SectorInfo(key: .dpadDown, angle: 90, name: "down"), SectorInfo(key: .dpadLeft, angle: 180, name: "left")
    ]

    var body: some View {
        ZStack {
            Circle().fill(Walnut.brassGradient)
            Circle()
                .fill(RadialGradient(colors: [Walnut.bakeliteLight, Walnut.bakelite, Color(red: 0.16, green: 0.08, blue: 0.03)],
                                     center: UnitPoint(x: 0.4, y: 0.28), startRadius: 0, endRadius: size * 0.6))
                .padding(5)
                .overlay(Circle().stroke(Color.white.opacity(0.18), lineWidth: 1).padding(6).mask(LinearGradient(colors: [.white, .clear], startPoint: .top, endPoint: .center)))
            // Grooves between the sectors
            ForEach(0..<4, id: \.self) { i in
                Rectangle()
                    .fill(Color.black.opacity(0.45))
                    .frame(width: 2, height: size / 2 - 5)
                    .offset(y: -(size / 4 - 2.5))
                    .rotationEffect(.degrees(45 + Double(i) * 90))
            }
            ForEach(sectors, id: \.name) { sector in
                Button { press(sector.key) } label: {
                    Sector(angle: sector.angle)
                        .fill(Color.black.opacity(pressed == sector.key ? 0.18 : 0.001))
                        .overlay(arrow(sector))
                }
                .buttonStyle(SectorPressStyle(key: sector.key, pressed: $pressed))
                .contentShape(Sector(angle: sector.angle))
                .accessibilityLabel(sector.name)
            }
            Button { press(.dpadCenter) } label: { Text("OK") }
                .buttonStyle(BrassOKStyle(diameter: size * 0.44))
        }
        .frame(width: size, height: size)
        .rotation3DEffect(.degrees(tilt.angle), axis: tilt.axis, perspective: 0.5)
        .shadow(color: .black.opacity(0.55), radius: 12, y: 8)
        .animation(.spring(response: 0.16, dampingFraction: 0.55), value: pressed)
        // The arrows are physical directions on the TV: keep them in place in Arabic, Hebrew and Urdu.
        .environment(\.layoutDirection, .leftToRight)
    }

    private var tilt: (angle: Double, axis: (x: CGFloat, y: CGFloat, z: CGFloat)) {
        switch pressed {
        case .dpadUp: return (7, (1, 0, 0))
        case .dpadDown: return (-7, (1, 0, 0))
        case .dpadLeft: return (-7, (0, 1, 0))
        case .dpadRight: return (7, (0, 1, 0))
        default: return (0, (1, 0, 0))
        }
    }

    private func arrow(_ sector: SectorInfo) -> some View {
        let lit = pressed == sector.key
        let r = size * 0.39
        let a = sector.angle * .pi / 180
        return Triangle()
            .fill(lit ? Walnut.amber : Walnut.brassLight.opacity(0.9))
            .frame(width: 13, height: 10)
            .rotationEffect(.degrees(sector.angle + 90))
            .shadow(color: lit ? Walnut.amberGlow : .black.opacity(0.6), radius: lit ? 6 : 0, y: lit ? 0 : 1)
            .offset(x: r * CGFloat(cos(a)), y: r * CGFloat(sin(a)))
    }
}

/// One quarter of the disc, centred on `angle` (degrees, 0 = right, 90 = down).
private struct Sector: Shape {
    let angle: Double
    func path(in rect: CGRect) -> Path {
        let c = CGPoint(x: rect.midX, y: rect.midY)
        var p = Path()
        p.move(to: c)
        p.addArc(center: c, radius: rect.width / 2 - 5, startAngle: .degrees(angle - 45), endAngle: .degrees(angle + 45), clockwise: false)
        p.closeSubpath()
        return p
    }
}

struct Triangle: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: rect.midX, y: rect.minY))
        p.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        p.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        p.closeSubpath()
        return p
    }
}

private struct SectorPressStyle: ButtonStyle {
    let key: TVKey
    @Binding var pressed: TVKey?

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .onChange(of: configuration.isPressed) { isPressed in
                if isPressed {
                    pressed = key
                    FeedbackEngine.shared.play(.button)
                } else {
                    if pressed == key { pressed = nil }
                    FeedbackEngine.shared.play(.release)
                }
            }
    }
}

/// The round brass OK button: sinks into its ring when pressed.
struct BrassOKStyle: ButtonStyle {
    let diameter: CGFloat

    func makeBody(configuration: Configuration) -> some View {
        let pressed = configuration.isPressed
        return ZStack {
            Circle().fill(Walnut.brassGradient)
            Circle()
                .fill(RadialGradient(colors: [Color(red: 1, green: 0.95, blue: 0.78), Color(red: 0.77, green: 0.6, blue: 0.29), Color(red: 0.55, green: 0.42, blue: 0.17)],
                                     center: UnitPoint(x: 0.4, y: 0.3), startRadius: 0, endRadius: diameter * 0.6))
                .padding(4)
                .overlay(Circle().fill(Color.black.opacity(pressed ? 0.15 : 0)).padding(4))
                .scaleEffect(pressed ? 0.93 : 1)
            configuration.label
                .font(WFont.title(diameter * 0.27))
                .foregroundStyle(Color(red: 0.29, green: 0.18, blue: 0.06))
                .shadow(color: .white.opacity(0.5), radius: 0, y: 1)
                .scaleEffect(pressed ? 0.93 : 1)
        }
        .frame(width: diameter, height: diameter)
        .shadow(color: .black.opacity(pressed ? 0.3 : 0.6), radius: pressed ? 2 : 6, y: pressed ? 1 : 5)
        .offset(y: pressed ? 2 : 0)
        .animation(.spring(response: 0.12, dampingFraction: 0.55), value: pressed)
        .onChange(of: pressed) { p in FeedbackEngine.shared.play(p ? .button : .release) }
    }
}

// MARK: - Channel rocker

/// A bakelite rocker: press the top or the bottom half and it tips that way.
struct ChannelRocker: View {
    let label: String
    let up: () -> Void
    let down: () -> Void
    @State private var tilt: Double = 0

    var body: some View {
        VStack(spacing: 6) {
            EngravedLabel(text: label)
            VStack(spacing: 0) {
                half(up: true)
                VStack(spacing: 2) {
                    ForEach(0..<8, id: \.self) { _ in
                        Rectangle().fill(Color.black.opacity(0.5)).frame(height: 1.5)
                            .overlay(Rectangle().fill(Color.white.opacity(0.12)).frame(height: 0.8).offset(y: 1.2))
                    }
                }
                .frame(width: 30)
                .padding(.vertical, 2)
                half(up: false)
            }
            .frame(width: 52, height: 124)
            .background(RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(LinearGradient(colors: [Color(red: 0.36, green: 0.22, blue: 0.14), Color(red: 0.23, green: 0.12, blue: 0.06)],
                                     startPoint: .top, endPoint: .bottom)))
            .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).stroke(Color.white.opacity(0.18), lineWidth: 1)
                .mask(LinearGradient(colors: [.white, .clear], startPoint: .top, endPoint: .center)))
            .rotation3DEffect(.degrees(tilt), axis: (x: 1, y: 0, z: 0), perspective: 0.6)
            .padding(3)
            .background(RoundedRectangle(cornerRadius: 15, style: .continuous).fill(Walnut.wellDeep))
            .shadow(color: .black.opacity(0.5), radius: 6, y: 4)
            .animation(.spring(response: 0.14, dampingFraction: 0.5), value: tilt)
        }
    }

    private func half(up isUp: Bool) -> some View {
        Button(action: isUp ? up : down) {
            Triangle()
                .fill(Walnut.cream)
                .frame(width: 18, height: 14)
                .rotationEffect(.degrees(isUp ? 0 : 180))
                .shadow(color: .black.opacity(0.6), radius: 0, y: 1)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .contentShape(Rectangle())
        }
        .buttonStyle(RockerHalfStyle { pressed in tilt = pressed ? (isUp ? 12 : -12) : 0 })
        .accessibilityLabel(isUp ? "\(label) +" : "\(label) −")
    }
}

private struct RockerHalfStyle: ButtonStyle {
    let onPress: (Bool) -> Void
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .onChange(of: configuration.isPressed) { p in
                onPress(p)
                FeedbackEngine.shared.play(p ? .button : .release)
            }
    }
}
