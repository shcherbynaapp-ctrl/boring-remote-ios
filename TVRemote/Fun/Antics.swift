import SwiftUI
import UIKit

/// Easter eggs and jokes of the remote. Nothing here ever blocks a command:
/// every key press still goes to the TV first.
final class RemoteAntics: ObservableObject {
    static let shared = RemoteAntics()

    /// The remote fell asleep after Mute was pressed 10 times in a row. Shake (or tap) to wake it.
    @Published private(set) var asleep = false
    /// A boring fact shown on the radio scale for a few seconds.
    @Published private(set) var fact: String?

    private var mutePresses: [Date] = []
    private var pressesSinceFact = 0
    private var factHide: DispatchWorkItem?
    private let defaults = UserDefaults.standard

    private init() {
        NotificationCenter.default.addObserver(forName: .deviceDidShake, object: nil, queue: .main) { [weak self] _ in
            self?.wake()
        }
    }

    /// Called by AppModel for every key sent to the TV.
    func record(_ key: TVKey) {
        guard !ScreenshotMode.isOn else { return }
        countToday(key)
        if key == .mute {
            let now = Date()
            mutePresses = mutePresses.filter { now.timeIntervalSince($0) < 8 } + [now]
            if mutePresses.count >= 10 {
                mutePresses = []
                fallAsleep()
            }
        } else {
            mutePresses = []
        }
        pressesSinceFact += 1
        if pressesSinceFact >= 25, Int.random(in: 0..<4) == 0 {
            pressesSinceFact = 0
            showFact()
        }
    }

    /// Screenshot mode only: show the sleeping remote without pressing Mute 10 times.
    func showAsleepForScreenshot() { asleep = true }

    func wake() {
        guard asleep else { return }
        withAnimation(.spring(response: 0.4, dampingFraction: 0.6)) { asleep = false }
        FeedbackEngine.shared.play(.toggle)
    }

    private func fallAsleep() {
        withAnimation(.easeInOut(duration: 0.6)) { asleep = true }
        UIAccessibility.post(notification: .announcement,
                             argument: L("Хррр…") + " " + L("Встряхните телефон, чтобы разбудить пульт"))
    }

    // MARK: Boring facts

    private var todayKey: String {
        let c = Calendar.current.dateComponents([.year, .month, .day], from: Date())
        return "\(c.year ?? 0)-\(c.month ?? 0)-\(c.day ?? 0)"
    }

    private func countToday(_ key: TVKey) {
        if defaults.string(forKey: "statsDay") != todayKey {
            let lastOK = defaults.integer(forKey: "statsOK")
            defaults.set(max(defaults.integer(forKey: "statsBestOK"), lastOK), forKey: "statsBestOK")
            defaults.set(todayKey, forKey: "statsDay")
            for k in ["statsOK", "statsVolume", "statsAll"] { defaults.set(0, forKey: k) }
        }
        defaults.set(defaults.integer(forKey: "statsAll") + 1, forKey: "statsAll")
        if key == .dpadCenter { defaults.set(defaults.integer(forKey: "statsOK") + 1, forKey: "statsOK") }
        if key == .volumeUp || key == .volumeDown {
            defaults.set(defaults.integer(forKey: "statsVolume") + 1, forKey: "statsVolume")
        }
    }

    private func showFact() {
        let ok = defaults.integer(forKey: "statsOK")
        let best = defaults.integer(forKey: "statsBestOK")
        var facts = [
            String(format: L("Нажатий за сегодня: %d. Пальцы целы?"), defaults.integer(forKey: "statsAll")),
            L("Этот пульт не варит кофе. Пока."),
            L("Скучно? Значит, всё работает."),
            L("Ничего не происходит. Как и задумано.")
        ]
        if ok > 0 {
            facts.append(String(format: ok > best && best > 0 ? L("Нажатий OK сегодня: %d. Рекорд!") : L("Нажатий OK сегодня: %d"), ok))
        }
        let volume = defaults.integer(forKey: "statsVolume")
        if volume > 0 { facts.append(String(format: L("Щелчков громкости сегодня: %d"), volume)) }
        withAnimation(.easeInOut(duration: 0.3)) { fact = facts.randomElement() }
        factHide?.cancel()
        let hide = DispatchWorkItem { [weak self] in
            withAnimation(.easeInOut(duration: 0.3)) { self?.fact = nil }
        }
        factHide = hide
        DispatchQueue.main.asyncAfter(deadline: .now() + 4.5, execute: hide)
    }
}

extension Notification.Name {
    static let deviceDidShake = Notification.Name("deviceDidShake")
}

extension UIWindow {
    /// Shaking the phone wakes the sleeping remote.
    open override func motionEnded(_ motion: UIEvent.EventSubtype, with event: UIEvent?) {
        if motion == .motionShake {
            NotificationCenter.default.post(name: .deviceDidShake, object: nil)
        }
        super.motionEnded(motion, with: event)
    }
}

// MARK: - Sleeping remote

/// Covers the remote while it snores. Shake the phone or tap to wake it up.
struct SleepOverlay: View {
    let onWake: () -> Void

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(Walnut.wellDeep.opacity(0.9))
                .padding(3)
            VStack(spacing: 14) {
                DoodleCanvas(designSize: CGSize(width: 160, height: 110)) { ctx, t in
                    for i in 0..<3 {
                        let p = (t / 2.2 + Double(i) / 3).truncatingRemainder(dividingBy: 1)
                        let z = ctx.resolve(Text("Z").font(.system(size: 18 + 20 * p, weight: .heavy, design: .rounded))
                            .foregroundColor(Walnut.amber.opacity(1 - p)))
                        ctx.draw(z, at: CGPoint(x: 60 + 60 * p + 8 * sin(t * 3 + Double(i)), y: 96 - 86 * p))
                    }
                }
                .frame(width: 160, height: 110)
                Text(L("Хррр…"))
                    .font(WFont.title(36))
                    .foregroundStyle(Walnut.amber)
                    .shadow(color: Walnut.amberGlow.opacity(0.6), radius: 8)
                Text(L("Встряхните телефон, чтобы разбудить пульт"))
                    .font(WFont.note(16))
                    .foregroundStyle(Walnut.label)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 24)
            }
        }
        .contentShape(Rectangle())
        .onTapGesture(perform: onWake)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
        .accessibilityAction { onWake() }
    }
}

// MARK: - Spider

/// A spider that has woven a web in the corner while no TV is connected.
struct SpiderWeb: View {
    var body: some View {
        DoodleCanvas(designSize: CGSize(width: 120, height: 150)) { ctx, t in
            let web = Color.white.opacity(0.35)
            let corner = CGPoint(x: 120, y: 0)
            // Radial threads
            var threads = Path()
            for i in 0...5 {
                let a = Double.pi / 2 + Double(i) * (Double.pi / 2) / 5
                threads.move(to: corner)
                threads.addLine(to: CGPoint(x: 120 + 110 * cos(a), y: 110 * sin(a)))
            }
            // Spiral rings
            for r in stride(from: 20.0, through: 100.0, by: 20.0) {
                var first = true
                for i in 0...5 {
                    let a = Double.pi / 2 + Double(i) * (Double.pi / 2) / 5
                    let sag = (i == 0 || i == 5) ? 0 : 4.0
                    let pt = CGPoint(x: 120 + (r - sag) * cos(a), y: (r - sag) * sin(a))
                    if first { threads.move(to: pt); first = false } else { threads.addLine(to: pt) }
                }
            }
            ctx.stroke(threads, with: .color(web), lineWidth: 0.8)
            // The spider slowly goes up and down on its thread
            let y = 70 + 28 * sin(t * 0.7)
            var silk = Path()
            silk.move(to: CGPoint(x: 78, y: 30)); silk.addLine(to: CGPoint(x: 78, y: y))
            ctx.stroke(silk, with: .color(web), lineWidth: 0.8)
            let legs = 2 * sin(t * 6)
            var legPath = Path()
            for side in [-1.0, 1.0] {
                for k in 0..<4 {
                    let ky = y + Double(k) * 3 - 3
                    legPath.move(to: CGPoint(x: 78, y: ky))
                    legPath.addQuadCurve(to: CGPoint(x: 78 + side * 13, y: ky + 6 + (k % 2 == 0 ? legs : -legs)),
                                         control: CGPoint(x: 78 + side * 9, y: ky - 6))
                }
            }
            ctx.stroke(legPath, with: .color(Color(white: 0.85)), lineWidth: 1.2)
            ctx.fill(Path(ellipseIn: CGRect(x: 72, y: y - 6, width: 12, height: 14)), with: .color(Color(white: 0.2)))
            ctx.fill(Path(ellipseIn: CGRect(x: 74, y: y - 1, width: 3, height: 3)), with: .color(.white))
            ctx.fill(Path(ellipseIn: CGRect(x: 79, y: y - 1, width: 3, height: 3)), with: .color(.white))
        }
        .frame(width: 96, height: 120)
    }
}

// MARK: - Sparks and spring

/// A short burst of sparks, played once from the moment it appears.
struct SparkBurst: View {
    @State private var start = Date()

    var body: some View {
        DoodleCanvas(designSize: CGSize(width: 80, height: 80)) { ctx, t in
            let age = Date().timeIntervalSince(start)
            guard age < 0.6 else { return }
            var rng = SeededRandom(seed: 11)
            for _ in 0..<14 {
                let a = Double(rng.next()) * 2 * .pi
                let speed = 30 + Double(rng.next()) * 40
                let x = 40 + cos(a) * speed * age
                let y = 40 + sin(a) * speed * age + 60 * age * age
                let s = 3 * (1 - age / 0.6)
                ctx.fill(Path(ellipseIn: CGRect(x: x - s / 2, y: y - s / 2, width: s, height: s)),
                         with: .color(Color(red: 1, green: 0.85, blue: 0.4)))
            }
        }
        .frame(width: 80, height: 80)
    }
}

/// A coil spring that pops out of the volume knob, spins and falls away.
struct FlyingSpring: View {
    @State private var start = Date()

    var body: some View {
        DoodleCanvas(designSize: CGSize(width: 200, height: 260)) { ctx, t in
            let age = Date().timeIntervalSince(start)
            guard age < 1.4 else { return }
            let x = 100 + 70 * age
            let y = 130 - 260 * age + 300 * age * age
            var c = ctx
            c.translateBy(x: x, y: y)
            c.rotate(by: .radians(age * 9))
            var coil = Path()
            coil.move(to: CGPoint(x: -14, y: 0))
            for i in 0..<7 {
                let xx = -14 + Double(i) * 4
                coil.addQuadCurve(to: CGPoint(x: xx + 4, y: 0), control: CGPoint(x: xx + 2, y: i % 2 == 0 ? -10 : 10))
            }
            c.stroke(coil, with: .color(Color(white: 0.85)), style: StrokeStyle(lineWidth: 2.5, lineCap: .round))
        }
        .frame(width: 200, height: 260)
    }
}

// MARK: - Winter

/// Snowflakes falling over the winter radio.
struct Snowfall: View {
    var body: some View {
        GeometryReader { geo in
            DoodleCanvas(designSize: geo.size) { ctx, t in
                let width = Double(geo.size.width), height = Double(geo.size.height)
                var rng = SeededRandom(seed: 21)
                for _ in 0..<36 {
                    let x0 = Double(rng.next()) * width
                    let speed = 18 + Double(rng.next()) * 26
                    let size = 2 + Double(rng.next()) * 3.5
                    let offset = Double(rng.next()) * height
                    let y = (offset + t * speed).truncatingRemainder(dividingBy: height + 10) - 5
                    let x = x0 + 8 * sin(t * 0.8 + offset)
                    ctx.fill(Path(ellipseIn: CGRect(x: x, y: y, width: size, height: size)),
                             with: .color(Color.white.opacity(0.75)))
                }
            }
        }
    }
}

/// A wavy cap of snow for the top edge of something.
struct SnowCap: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: rect.minX, y: rect.maxY * 0.5))
        p.addLine(to: CGPoint(x: rect.minX, y: rect.minY))
        p.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
        p.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY * 0.5))
        let bumps = max(3, Int(rect.width / 26))
        let step = rect.width / CGFloat(bumps)
        for i in (0..<bumps).reversed() {
            let x0 = rect.minX + CGFloat(i) * step
            let depth = i % 2 == 0 ? rect.maxY : rect.maxY * 0.75
            p.addQuadCurve(to: CGPoint(x: x0, y: rect.maxY * 0.5), control: CGPoint(x: x0 + step / 2, y: depth))
        }
        p.closeSubpath()
        return p
    }
}

/// Blinking holiday lights along the top of the winter radio.
struct Garland: View {
    var body: some View {
        GeometryReader { geo in
            DoodleCanvas(designSize: geo.size) { ctx, t in
                let count = max(6, Int(geo.size.width / 28))
                var wire = Path()
                wire.move(to: CGPoint(x: 0, y: 4))
                let step = geo.size.width / CGFloat(count)
                for i in 0..<count {
                    wire.addQuadCurve(to: CGPoint(x: CGFloat(i + 1) * step, y: 4),
                                      control: CGPoint(x: (CGFloat(i) + 0.5) * step, y: 16))
                }
                ctx.stroke(wire, with: .color(Color(red: 0.1, green: 0.3, blue: 0.15)), lineWidth: 1.5)
                let colors: [Color] = [.red, .yellow, Color(red: 0.3, green: 0.9, blue: 0.4), Color(red: 0.4, green: 0.7, blue: 1)]
                for i in 0..<count {
                    let x = (CGFloat(i) + 0.5) * step
                    let on = (Int(t * 2) + i) % 3 != 0
                    let color = colors[i % colors.count]
                    if on {
                        ctx.fill(Path(ellipseIn: CGRect(x: x - 7, y: 4, width: 14, height: 14)), with: .color(color.opacity(0.35)))
                    }
                    ctx.fill(Path(ellipseIn: CGRect(x: x - 3.5, y: 7.5, width: 7, height: 9)),
                             with: .color(on ? color : color.opacity(0.35)))
                }
            }
        }
        .frame(height: 20)
    }
}
