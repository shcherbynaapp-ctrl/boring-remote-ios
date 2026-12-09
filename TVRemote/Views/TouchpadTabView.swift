import SwiftUI

struct TouchpadTabView: View {
    @EnvironmentObject var model: AppModel
    /// Slider position 0…1, mapped exponentially to 0.5×…50× speed.
    @AppStorage("touchSensitivityLevel") private var level = 0.5

    private var sensitivity: Double { 0.5 * pow(100, level) }

    var body: some View {
        VStack(spacing: 12) {
            BrassPanel(cornerRadius: 16, screws: false, padding: 6) {
                VFDGlass {
                    HStack {
                        VFDText(text: L("Тачпад").uppercased(with: appLocale), size: 14)
                        Spacer(minLength: 8)
                        VFDText(text: L("Чувствительность").uppercased(with: appLocale) + " "
                                + String(format: sensitivity < 10 ? "%.1f×" : "%.0f×", sensitivity), size: 13)
                            .fixedSize()
                    }
                    .frame(maxHeight: .infinity)
                }
            }
            .frame(height: 58)

            BrassPanel(cornerRadius: 22, padding: 12) {
                VStack(spacing: 14) {
                    // Swipes are physical directions on the TV: never mirror them in right-to-left languages.
                    TouchSurface(sensitivity: sensitivity)
                        .environment(\.layoutDirection, .leftToRight)
                    BrassSlider(value: $level, left: L("Медленно"), right: L("Быстро"))
                        .padding(.horizontal, 4)
                    HStack(alignment: .top, spacing: 10) {
                        media(.rewind, "backward.fill", L("Назад"))
                        media(.playPause, "playpause.fill", L("Пауза"), finish: .red)
                        media(.fastForward, "forward.fill", L("Вперёд"))
                        media(.tvInput, "arrow.right.to.line", L("Вход"))
                    }
                    // Playback controls keep their order in every language (Apple HIG).
                    .environment(\.layoutDirection, .leftToRight)
                }
            }
        }
    }

    private func media(_ key: TVKey, _ icon: String, _ label: String, finish: KeyFinish = .cream) -> some View {
        LabeledKey(label: label, finish: finish, height: 36, action: { model.press(key, haptic: false) }) {
            Image(systemName: icon).font(.system(size: 16, weight: .heavy))
        }
    }
}

private struct TrailDot: Identifiable {
    let id = UUID()
    let point: CGPoint
}

/// Swipe to move, tap for OK, hold for a long press.
struct TouchSurface: View {
    @EnvironmentObject var model: AppModel
    let sensitivity: Double

    @State private var anchor: CGPoint?
    @State private var start: CGPoint?
    @State private var moved = false
    @State private var longActive = false
    @State private var longTask: DispatchWorkItem?
    @State private var trail: [TrailDot] = []
    @State private var hint: String?
    @State private var hintID = UUID()
    @State private var glow = false

    private var threshold: CGFloat { CGFloat(70 / sensitivity) }

    var body: some View {
        ZStack {
            // A bakelite screen in a brass bezel; it glows amber while touched.
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(RadialGradient(colors: [Color(red: 0.32, green: 0.19, blue: 0.11), Walnut.bakelite, Color(red: 0.12, green: 0.05, blue: 0.02)],
                                     center: UnitPoint(x: 0.5, y: 0.35), startRadius: 0, endRadius: 320))
                .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).stroke(Color.black.opacity(0.6), lineWidth: 8).blur(radius: 6)
                    .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous)))
                .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).strokeBorder(Walnut.brassGradient, lineWidth: 3))
                .shadow(color: Walnut.amberGlow.opacity(glow ? 0.45 : 0), radius: 16)

            ForEach(trail) { dot in
                TrailView().position(dot.point)
            }

            if let hint {
                Text(hint)
                    .font(WFont.display(15))
                    .foregroundStyle(Walnut.amber)
                    .shadow(color: Walnut.amberGlow, radius: 8)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 6)
                    .background(Capsule().fill(Color.black.opacity(0.4)))
                    .id(hintID)
                    .transition(.scale(scale: 0.6).combined(with: .opacity))
                    .frame(maxHeight: .infinity, alignment: .top)
                    .padding(.top, 14)
            }

            VStack(spacing: 8) {
                Image(systemName: "hand.point.up.left")
                    .font(.system(size: 24))
                Text(L("Свайп — стрелки · Тап — OK · Удержание — долгое OK").uppercased(with: appLocale))
                    .font(WFont.label(11))
                    .tracking(1.5)
                    .multilineTextAlignment(.center)
            }
            .foregroundStyle(Walnut.labelDim.opacity(0.7))
            .opacity(trail.isEmpty ? 1 : 0.2)
            .animation(.easeInOut(duration: 0.3), value: trail.isEmpty)
            .padding()
            .allowsHitTesting(false)
        }
        .contentShape(Rectangle())
        .gesture(
            DragGesture(minimumDistance: 0, coordinateSpace: .local)
                .onChanged(changed)
                .onEnded(ended)
        )
        .frame(maxHeight: .infinity)
    }

    private func changed(_ value: DragGesture.Value) {
        let p = value.location
        if start == nil {
            start = p
            anchor = p
            moved = false
            withAnimation(.easeOut(duration: 0.2)) { glow = true }
            let task = DispatchWorkItem {
                guard !moved else { return }
                longActive = true
                model.longPress(.dpadCenter, began: true)
                show(L("● Долгое OK"))
            }
            longTask = task
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.6, execute: task)
        }
        addTrail(p)
        guard let a = anchor else { return }
        let dx = p.x - a.x, dy = p.y - a.y
        if hypot(p.x - (start?.x ?? p.x), p.y - (start?.y ?? p.y)) > 10 { moved = true }
        if abs(dx) > threshold || abs(dy) > threshold {
            let key: TVKey
            let label: String
            let steps: Int
            var next = a
            if abs(dx) > abs(dy) {
                key = dx > 0 ? .dpadRight : .dpadLeft
                label = dx > 0 ? L("→ Вправо") : L("← Влево")
                steps = Int(abs(dx) / threshold)
                next.x += CGFloat(steps) * threshold * (dx > 0 ? 1 : -1)
                next.y = p.y
            } else {
                key = dy > 0 ? .dpadDown : .dpadUp
                label = dy > 0 ? L("↓ Вниз") : L("↑ Вверх")
                steps = Int(abs(dy) / threshold)
                next.y += CGFloat(steps) * threshold * (dy > 0 ? 1 : -1)
                next.x = p.x
            }
            // A fast swipe can cover several steps between two touch events.
            for i in 0..<min(steps, 25) {
                model.press(key, haptic: i == 0)
            }
            show(label)
            anchor = next
        }
    }

    private func ended(_ value: DragGesture.Value) {
        longTask?.cancel()
        if longActive {
            model.longPress(.dpadCenter, began: false)
        } else if !moved {
            model.press(.dpadCenter)
            show("● OK")
        }
        longActive = false
        start = nil
        anchor = nil
        withAnimation(.easeOut(duration: 0.4)) { glow = false }
    }

    private func addTrail(_ p: CGPoint) {
        if let last = trail.last, hypot(last.point.x - p.x, last.point.y - p.y) < 6 { return }
        let dot = TrailDot(point: p)
        trail.append(dot)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) { trail.removeAll { $0.id == dot.id } }
    }

    private func show(_ text: String) {
        withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
            hint = text
            hintID = UUID()
        }
        let id = hintID
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
            if hintID == id { withAnimation(.easeOut(duration: 0.25)) { hint = nil } }
        }
    }
}

private struct TrailView: View {
    @State private var fade = false
    var body: some View {
        Circle()
            .fill(RadialGradient(colors: [Walnut.amber, Walnut.amberGlow.opacity(0)], center: .center, startRadius: 0, endRadius: 24))
            .frame(width: 48, height: 48)
            .scaleEffect(fade ? 0.2 : 1)
            .opacity(fade ? 0 : 0.9)
            .allowsHitTesting(false)
            .onAppear { withAnimation(.easeOut(duration: 0.55)) { fade = true } }
    }
}
