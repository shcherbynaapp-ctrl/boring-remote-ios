import SwiftUI

// MARK: Wood

/// Walnut board with grain, drawn in code (the same pattern every time).
struct WoodGrain: View {
    var body: some View {
        Canvas { ctx, size in
            ctx.fill(Path(CGRect(origin: .zero, size: size)),
                     with: .linearGradient(Gradient(colors: [WoodSkin.grainLight, WoodSkin.grainDark]),
                                           startPoint: .zero, endPoint: CGPoint(x: size.width * 0.6, y: size.height)))
            var rng = SeededRandom(seed: 7)
            var y: CGFloat = 0
            while y < size.height {
                let amplitude = 2 + rng.next() * 7
                let phase = rng.next() * 6.28
                let frequency = 0.004 + rng.next() * 0.012
                var path = Path()
                path.move(to: CGPoint(x: 0, y: y))
                var x: CGFloat = 0
                while x <= size.width + 8 {
                    path.addLine(to: CGPoint(x: x, y: y + amplitude * sin(x * frequency + phase)))
                    x += 8
                }
                ctx.stroke(path, with: .color(WoodSkin.grainDark.opacity(0.12 + rng.next() * 0.35)),
                           lineWidth: 0.6 + rng.next() * 1.8)
                y += 3 + rng.next() * 5
            }
        }
        .allowsHitTesting(false)
    }
}

struct SeededRandom {
    private var state: UInt64
    init(seed: UInt64) { state = seed }
    mutating func next() -> CGFloat {
        state = state &* 6_364_136_223_846_793_005 &+ 1_442_695_040_888_963_407
        return CGFloat((state >> 33) % 10_000) / 10_000
    }
}

// MARK: Rotary knob

/// A brass knob turned with one finger. Every `stepDegrees` of rotation is one step:
/// `onStep(+1)` clockwise, `onStep(-1)` counter-clockwise. Steps faster than
/// `maxStepsPerSecond` are dropped, so a fast spin never floods the TV with commands.
/// VoiceOver: swipe up or down to adjust.
struct RotaryKnob: View {
    let label: String
    var value: String? = nil
    var size: CGFloat = 110
    var stepDegrees: Double = 15
    var maxStepsPerSecond: Double = 12
    let onStep: (Int) -> Void

    @State private var angle: Double = 0
    @State private var lastTouchAngle: Double?
    @State private var accumulated: Double = 0
    @State private var lastStep = Date.distantPast

    var body: some View {
        face
            .rotationEffect(.degrees(angle))
            .frame(width: size, height: size)
            .shadow(color: .black.opacity(0.45), radius: 8, y: 6)
            .contentShape(Circle())
            .gesture(turn)
            .accessibilityElement()
            .accessibilityLabel(label)
            .accessibilityValue(value ?? "")
            .accessibilityAdjustableAction { direction in
                switch direction {
                case .increment: step(1)
                case .decrement: step(-1)
                @unknown default: break
                }
            }
    }

    private var face: some View {
        ZStack {
            Circle()
                .fill(RadialGradient(colors: [WoodSkin.brassLight, WoodSkin.brassDark],
                                     center: UnitPoint(x: 0.35, y: 0.3), startRadius: 0, endRadius: size * 0.75))
            ForEach(0..<48, id: \.self) { i in
                Capsule()
                    .fill(Color.black.opacity(0.28))
                    .frame(width: 2, height: size * 0.09)
                    .offset(y: -size * 0.455)
                    .rotationEffect(.degrees(Double(i) * 7.5))
            }
            Circle()
                .fill(RadialGradient(colors: [Color(red: 1, green: 0.95, blue: 0.75), WoodSkin.brass],
                                     center: UnitPoint(x: 0.35, y: 0.3), startRadius: 0, endRadius: size * 0.45))
                .frame(width: size * 0.74, height: size * 0.74)
            Capsule()
                .fill(WoodSkin.ink)
                .frame(width: max(3, size * 0.055), height: size * 0.24)
                .offset(y: -size * 0.2)
        }
    }

    private var turn: some Gesture {
        DragGesture(minimumDistance: 0)
            .onChanged { drag in
                let center = CGPoint(x: size / 2, y: size / 2)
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

// MARK: Buttons

/// A chunky button that sinks in when pressed, with a click and a vibration.
struct MechanicalButtonStyle: ButtonStyle {
    var face = WoodSkin.cream
    var shade = WoodSkin.creamShade
    var width: CGFloat? = nil
    var height: CGFloat = 50
    var cornerRadius: CGFloat = 14

    func makeBody(configuration: Configuration) -> some View {
        MechanicalButton(configuration: configuration, face: face, shade: shade,
                         width: width, height: height, cornerRadius: cornerRadius)
    }
}

private struct MechanicalButton: View {
    let configuration: ButtonStyleConfiguration
    let face: Color
    let shade: Color
    let width: CGFloat?
    let height: CGFloat
    let cornerRadius: CGFloat

    var body: some View {
        let pressed = configuration.isPressed
        let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
        configuration.label
            .font(.system(size: 18, weight: .bold, design: .rounded))
            .foregroundStyle(WoodSkin.ink)
            .frame(width: width, height: height)
            .frame(maxWidth: width == nil ? .infinity : nil)
            .background(shape.fill(LinearGradient(colors: [face, face.opacity(0.82)], startPoint: .top, endPoint: .bottom)))
            .overlay(shape.stroke(Color.white.opacity(0.35), lineWidth: 1).padding(1))
            .offset(y: pressed ? 4 : 0)
            .background(shape.fill(shade).offset(y: 5))
            .shadow(color: .black.opacity(pressed ? 0.2 : 0.4), radius: pressed ? 2 : 5, y: pressed ? 2 : 5)
            .animation(.spring(response: 0.14, dampingFraction: 0.65), value: pressed)
            .onChange(of: pressed) { isPressed in
                if isPressed { FeedbackEngine.shared.play(.button) }
            }
    }
}

// MARK: Power lever

struct ToggleSwitch: View {
    let isOn: Bool
    let label: String
    let action: () -> Void

    var body: some View {
        Button {
            FeedbackEngine.shared.play(.toggle)
            action()
        } label: {
            ZStack {
                Capsule()
                    .fill(LinearGradient(colors: [Color.black.opacity(0.75), Color.black.opacity(0.45)],
                                         startPoint: .top, endPoint: .bottom))
                    .frame(width: 38, height: 70)
                    .overlay(Capsule().stroke(WoodSkin.brass.opacity(0.7), lineWidth: 2))
                Capsule()
                    .fill(LinearGradient(colors: [WoodSkin.brassLight, WoodSkin.brassDark],
                                         startPoint: .top, endPoint: .bottom))
                    .frame(width: 26, height: 36)
                    .shadow(color: .black.opacity(0.5), radius: 3, y: 2)
                    .offset(y: isOn ? -13 : 13)
                Circle()
                    .fill(isOn ? WoodSkin.needle : Color.black.opacity(0.4))
                    .frame(width: 8, height: 8)
                    .shadow(color: isOn ? WoodSkin.needle : .clear, radius: 5)
                    .offset(y: 46)
            }
            .frame(width: 44, height: 104)
            .contentShape(Rectangle())
            .animation(.spring(response: 0.22, dampingFraction: 0.55), value: isOn)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
    }
}

// MARK: Dial scale

/// The glowing tuning scale of the radio. The needle shows `fraction` (0...1);
/// `glow` (0...1) briefly brightens the lamp after a press.
struct DialScale: View {
    let fraction: Double
    var glow: Double = 0
    var caption: String = ""

    var body: some View {
        GeometryReader { geo in
            let inset: CGFloat = 16
            let travel = geo.size.width - inset * 2
            ZStack(alignment: .topLeading) {
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(RadialGradient(colors: [WoodSkin.lamp, WoodSkin.lampDim], center: .center,
                                         startRadius: 0, endRadius: geo.size.width * 0.6))
                    .brightness(glow * 0.12)
                HStack(spacing: 0) {
                    ForEach(0..<21, id: \.self) { i in
                        Rectangle()
                            .fill(WoodSkin.ink.opacity(0.7))
                            .frame(width: i % 5 == 0 ? 2 : 1, height: i % 5 == 0 ? 16 : 9)
                            .frame(maxWidth: .infinity)
                    }
                }
                .padding(.horizontal, inset - 6)
                .padding(.top, 10)
                Text(caption)
                    .font(.system(size: 11, weight: .bold, design: .serif))
                    .foregroundStyle(WoodSkin.ink.opacity(0.75))
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
                    .padding(.bottom, 8)
                Rectangle()
                    .fill(WoodSkin.needle)
                    .frame(width: 3, height: geo.size.height - 12)
                    .offset(x: inset + travel * min(1, max(0, fraction)) - 1.5, y: 6)
                    .animation(.spring(response: 0.3, dampingFraction: 0.7), value: fraction)
            }
        }
        .frame(height: 70)
        .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).stroke(WoodSkin.brass, lineWidth: 3))
        .shadow(color: WoodSkin.lamp.opacity(0.35 + glow * 0.4), radius: 10 + glow * 8)
        .accessibilityHidden(true)
    }
}
