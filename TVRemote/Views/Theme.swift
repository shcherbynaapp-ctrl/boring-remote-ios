import SwiftUI

/// Reduced motion: the user's switch in Settings or the system accessibility setting.
enum Motion {
    static var reduced: Bool {
        UserDefaults.standard.bool(forKey: "reduceMotion") || UIAccessibility.isReduceMotionEnabled
    }
}

/// Shared colour names used by every screen. They used to be the neon palette;
/// now they map to the walnut design so all windows share one look.
enum Neon {
    /// Main accent: the amber glow of the display.
    static var cyan: Color { Walnut.amber }
    /// A walnut panel under content.
    static var panel: Color { Walnut.wellDeep.opacity(0.55) }
    /// Warning and power red.
    static var magenta: Color { Walnut.red }
    /// Brass for secondary icons.
    static var violet: Color { Walnut.brass }
    static var ink: Color { Walnut.cream }
    static var muted: Color { Walnut.labelDim }
    static var base: Color { Walnut.woodDark }
    static var glass: Color { Color.white.opacity(0.04) }
    static var line: Color { Walnut.brass.opacity(0.35) }
}

/// The walnut body behind every screen.
struct NeonBackground: View {
    var body: some View { WalnutBackground() }
}

/// A key cap for the other windows: dark walnut by default, cream for the main action, red for warnings.
struct GlassKeyStyle: ButtonStyle {
    var glow: Color = Neon.cyan
    var cornerRadius: CGFloat = 10
    var height: CGFloat = 52
    var finish: KeyFinish? = nil

    func makeBody(configuration: Configuration) -> some View {
        KeyCapStyle(finish: finish ?? (glow == Neon.magenta ? .red : .dark),
                    height: max(34, height - 10),
                    cornerRadius: min(cornerRadius, 12))
            .makeBody(configuration: configuration)
    }
}

/// The status LED.
struct PulseDot: View {
    var color: Color
    var body: some View { LED(color: color, on: true, size: 9) }
}

struct SectionLabel: View {
    let text: String
    var body: some View {
        EngravedLabel(text: text, size: 11, color: Walnut.labelDim)
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// A recessed wooden panel in a thin brass frame.
struct GlassCard<Content: View>: View {
    @ViewBuilder var content: Content
    var body: some View {
        content
            .padding(14)
            .background(BrassFrame(cornerRadius: 18))
    }
}

/// Background for panels: dark wood with grain inside a brass rim.
struct BrassFrame: View {
    var cornerRadius: CGFloat = 18

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
        ZStack {
            ThemedPanelFill()
                .clipShape(shape)
            shape.stroke(Color.black.opacity(Palette.current.light ? 0.1 : 0.55), lineWidth: 6).blur(radius: 5).clipShape(shape)
            shape.strokeBorder(Walnut.brassGradient, lineWidth: 2.5)
        }
        .shadow(color: .black.opacity(Palette.current.light ? 0.15 : 0.45), radius: 6, y: 4)
    }
}

/// The header of a sheet: a big engraved serif title and a small square close key.
struct SheetHeader: View {
    let title: String
    var subtitle: String? = nil
    let onClose: () -> Void

    var body: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(WFont.title(30))
                    .foregroundStyle(Walnut.cream)
                    .shadow(color: Palette.current.engrave, radius: 0, y: 2)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                if let subtitle {
                    Text(subtitle)
                        .font(WFont.note(15))
                        .foregroundStyle(Walnut.labelDim)
                        .lineLimit(1)
                }
            }
            Spacer()
            Button(action: onClose) {
                Image(systemName: "xmark").font(.system(size: 14, weight: .heavy))
            }
            .buttonStyle(KeyCapStyle(finish: .dark, height: 34))
            .frame(width: 48)
            .accessibilityLabel(L("Закрыть"))
        }
        .padding(.horizontal, 18)
        .padding(.top, 18)
        .padding(.bottom, 10)
    }
}

/// A slot with a bakelite knob and engraved ends. Clicks at every tenth.
struct BrassSlider: View {
    @Binding var value: Double
    let left: String
    let right: String
    @State private var lastTick = -1

    var body: some View {
        HStack(spacing: 10) {
            EngravedLabel(text: left, size: 10).fixedSize()
            GeometryReader { geo in
                let knob: CGFloat = 26
                let travel = geo.size.width - knob
                ZStack(alignment: .leading) {
                    Capsule().fill(Walnut.wellDeep).frame(height: 8)
                        .overlay(Capsule().stroke(Palette.current.lift, lineWidth: 1).offset(y: 1))
                    Capsule().fill(Walnut.amber.opacity(0.8)).frame(width: knob / 2 + travel * CGFloat(value), height: 4)
                        .padding(.leading, 2)
                        .shadow(color: Walnut.amberGlow, radius: 3)
                    Circle()
                        .fill(RadialGradient(colors: [Walnut.bakeliteLight, Walnut.keySide],
                                             center: UnitPoint(x: 0.35, y: 0.3), startRadius: 0, endRadius: 14))
                        .overlay(Circle().stroke(Walnut.brass, lineWidth: 2))
                        .frame(width: knob, height: knob)
                        .shadow(color: .black.opacity(0.6), radius: 3, y: 3)
                        .offset(x: travel * CGFloat(value))
                }
                .frame(height: geo.size.height)
                .contentShape(Rectangle())
                .gesture(DragGesture(minimumDistance: 0).onChanged { drag in
                    let v = min(1, max(0, (drag.location.x - knob / 2) / max(1, travel)))
                    value = Double(v)
                    let tick = Int(v * 10)
                    if tick != lastTick { lastTick = tick; FeedbackEngine.shared.play(.detent) }
                })
            }
            .frame(height: 30)
            .environment(\.layoutDirection, .leftToRight)
            EngravedLabel(text: right, size: 10).fixedSize()
        }
        .accessibilityElement()
        .accessibilityLabel(L("Чувствительность"))
        .accessibilityValue("\(Int(value * 100))%")
        .accessibilityAdjustableAction { direction in
            switch direction {
            case .increment: value = min(1, value + 0.1)
            case .decrement: value = max(0, value - 0.1)
            @unknown default: break
            }
        }
    }
}

struct SpringPressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.88 : 1)
            .offset(y: configuration.isPressed ? 2 : 0)
            .animation(.spring(response: 0.25, dampingFraction: 0.45), value: configuration.isPressed)
            .onChange(of: configuration.isPressed) { p in FeedbackEngine.shared.play(p ? .button : .release) }
    }
}

/// True on small windows. Views use it to tighten their layout.
private struct CompactLayoutKey: EnvironmentKey {
    static let defaultValue = false
}

extension EnvironmentValues {
    var compactLayout: Bool {
        get { self[CompactLayoutKey.self] }
        set { self[CompactLayoutKey.self] = newValue }
    }
}
