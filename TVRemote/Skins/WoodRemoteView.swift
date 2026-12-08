import SwiftUI

/// The remote in the "Wooden radio" skin: a walnut board with a glowing scale,
/// a power lever, brass knobs for volume and channels, a cream D-pad and
/// mechanical buttons.
struct WoodRemoteView: View {
    /// The winter version: snow on the board and knobs, holiday lights and snowfall.
    var snowy = false
    @EnvironmentObject var model: AppModel
    @Environment(\.compactLayout) private var compact
    @ObservedObject private var antics = RemoteAntics.shared
    @State private var glow = 0.0
    /// Hits of the volume knob against its top stop in a row; the third one pops a spring out.
    @State private var stopHits: [Date] = []
    @State private var spring: UUID?
    @State private var trembling = false

    var body: some View {
        ScrollView(showsIndicators: false) {
            board
                .padding(.horizontal, 14)
                .padding(.vertical, 6)
        }
        .scrollDisabled(!compact)
        .scrollBounceBehavior(.basedOnSize)
        .onAppear { FeedbackEngine.shared.prepare() }
    }

    private var board: some View {
        VStack(spacing: compact ? 12 : 18) {
            HStack(alignment: .center, spacing: 14) {
                DialScale(fraction: volumeFraction, glow: glow,
                          caption: antics.fact ?? (model.muted ? "—" : "\(model.volume)"),
                          isOn: model.isOn, trembling: trembling)
                    .overlay(alignment: .top) {
                        if snowy { SnowCap().fill(WoodSkin.snow).frame(height: 9).padding(.horizontal, 6).offset(y: -4) }
                    }
                ToggleSwitch(isOn: model.isOn, label: L("Питание")) { send(.power, feedback: false) }
            }

            HStack(alignment: .top, spacing: 0) {
                knob(title: L("Громкость"), value: model.muted ? "—" : "\(model.volume)") { volumeStep($0) }
                    .overlay {
                        if let spring {
                            FlyingSpring().id(spring).allowsHitTesting(false)
                        }
                    }
                    .zIndex(2)
                    .frame(maxWidth: .infinity)
                knob(title: L("Каналы"), value: nil) { direction in
                    FeedbackEngine.shared.play(.detent)
                    send(direction > 0 ? .channelUp : .channelDown, feedback: false)
                }
                .frame(maxWidth: .infinity)
            }

            WoodDPad(size: compact ? 186 : 226) { send($0, feedback: false) }

            HStack(spacing: 10) {
                key(.back, "arrow.uturn.backward")
                key(.home, "house.fill")
                key(.menu, "line.3.horizontal")
                key(.mute, model.muted ? "speaker.slash.fill" : "speaker.wave.2.fill")
            }
        }
        .padding(compact ? 16 : 20)
        .background(WoodGrain())
        .overlay(alignment: .top) {
            if snowy {
                VStack(spacing: 0) {
                    SnowCap().fill(WoodSkin.snow).frame(height: 16)
                    Garland().padding(.horizontal, 18).offset(y: -6)
                }
                .allowsHitTesting(false)
                .accessibilityHidden(true)
            }
        }
        .overlay {
            if snowy && !Motion.reduced { Snowfall().allowsHitTesting(false).accessibilityHidden(true) }
        }
        .clipShape(RoundedRectangle(cornerRadius: 34, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 34, style: .continuous)
            .stroke(LinearGradient(colors: [WoodSkin.brassLight.opacity(0.7), WoodSkin.brassDark.opacity(0.7)],
                                   startPoint: .top, endPoint: .bottom), lineWidth: 2))
        .shadow(color: .black.opacity(0.5), radius: 18, y: 10)
    }

    private func knob(title: String, value: String?, onStep: @escaping (Int) -> Void) -> some View {
        VStack(spacing: 8) {
            RotaryKnob(label: title, value: value, size: compact ? 92 : 112, onStep: onStep)
                .overlay(alignment: .top) {
                    if snowy {
                        SnowCap().fill(WoodSkin.snow)
                            .frame(width: (compact ? 92 : 112) * 0.55, height: 12)
                            .offset(y: 2)
                            .allowsHitTesting(false)
                    }
                }
            Text(title.uppercased(with: appLocale))
                .font(.system(size: 11, weight: .heavy, design: .serif))
                .tracking(1.2)
                .foregroundStyle(WoodSkin.engraving.opacity(0.85))
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
    }

    private func key(_ k: TVKey, _ icon: String) -> some View {
        Button { send(k, feedback: false) } label: { Image(systemName: icon) }
            .buttonStyle(MechanicalButtonStyle(height: compact ? 46 : 52))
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
        send(direction > 0 ? .volumeUp : .volumeDown, feedback: false)
    }

    /// Keep turning past the maximum and the needle shakes; the third hit pops a spring out.
    private func hitTopStop() {
        let now = Date()
        stopHits = stopHits.filter { now.timeIntervalSince($0) < 2 } + [now]
        if !Motion.reduced {
            trembling = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { trembling = false }
        }
        guard stopHits.count >= 3 else { return }
        stopHits = []
        FeedbackEngine.shared.play(.boing)
        guard !Motion.reduced else { return }
        let id = UUID()
        spring = id
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) { if spring == id { spring = nil } }
    }

    private func send(_ key: TVKey, feedback: Bool) {
        if feedback { FeedbackEngine.shared.play(.button) }
        model.press(key, haptic: false)
        flash()
    }

    /// The lamp behind the scale flickers a little on every action.
    private func flash() {
        guard !Motion.reduced else { return }
        withAnimation(.easeOut(duration: 0.05)) { glow = 1 }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.08) {
            withAnimation(.easeOut(duration: 0.4)) { glow = 0 }
        }
    }

    private var volumeFraction: Double {
        guard model.volumeMax > 0, !model.muted else { return 0 }
        return min(1, Double(model.volume) / Double(model.volumeMax))
    }
}

/// Cream D-pad with arrow pads and a brass OK button.
struct WoodDPad: View {
    let size: CGFloat
    let press: (TVKey) -> Void

    var body: some View {
        ZStack {
            Circle()
                .fill(RadialGradient(colors: [WoodSkin.cream, WoodSkin.creamShade],
                                     center: UnitPoint(x: 0.4, y: 0.3), startRadius: 0, endRadius: size * 0.7))
                .overlay(Circle().stroke(WoodSkin.brass, lineWidth: 3))
                .shadow(color: .black.opacity(0.45), radius: 10, y: 7)
            arrow(.dpadUp, "arrowtriangle.up.fill", "up").offset(y: -size * 0.34)
            arrow(.dpadDown, "arrowtriangle.down.fill", "down").offset(y: size * 0.34)
            arrow(.dpadLeft, "arrowtriangle.left.fill", "left").offset(x: -size * 0.34)
            arrow(.dpadRight, "arrowtriangle.right.fill", "right").offset(x: size * 0.34)
            Button { press(.dpadCenter) } label: {
                Text("OK").font(.system(size: 20, weight: .heavy, design: .rounded))
            }
            .buttonStyle(MechanicalButtonStyle(face: WoodSkin.brass, shade: WoodSkin.brassDark,
                                               width: size * 0.38, height: size * 0.38, cornerRadius: size * 0.19))
        }
        .frame(width: size, height: size)
        // The arrows are physical directions on the TV: keep them in place in Arabic, Hebrew and Urdu.
        .environment(\.layoutDirection, .leftToRight)
    }

    private func arrow(_ key: TVKey, _ icon: String, _ name: String) -> some View {
        Button { press(key) } label: {
            Image(systemName: icon)
                .font(.system(size: 22, weight: .bold))
                .foregroundStyle(WoodSkin.ink.opacity(0.7))
                .frame(width: size * 0.27, height: size * 0.27)
                .contentShape(Rectangle())
        }
        .buttonStyle(PadPressStyle())
        .accessibilityLabel(name)
    }
}

/// Arrow pads dip in and click.
struct PadPressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        PadPress(configuration: configuration)
    }
}

private struct PadPress: View {
    let configuration: ButtonStyleConfiguration
    var body: some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.86 : 1)
            .offset(y: configuration.isPressed ? 2 : 0)
            .animation(.spring(response: 0.14, dampingFraction: 0.6), value: configuration.isPressed)
            .onChange(of: configuration.isPressed) { pressed in
                if pressed { FeedbackEngine.shared.play(.button) }
            }
    }
}
