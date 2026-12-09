import SwiftUI

/// Hand-drawn characters of the app: the boy with a stick, the old TV with a face,
/// the grumpy old remote, a spring and a spider. Everything is drawn in code with
/// Canvas paths: no third-party images.
enum Doodle {
    static let skin = Color(red: 0.98, green: 0.80, blue: 0.64)
    static let skinShade = Color(red: 0.88, green: 0.62, blue: 0.48)
    static let hair = Color(red: 0.36, green: 0.20, blue: 0.10)
    static let shirt = Color(red: 1.0, green: 0.54, blue: 0.24)
    static let shirtStripe = Color(red: 1.0, green: 0.78, blue: 0.36)
    static let jeans = Color(red: 0.25, green: 0.36, blue: 0.66)
    static let shoe = Color(red: 0.16, green: 0.12, blue: 0.14)
    static let stick = Color(red: 0.55, green: 0.36, blue: 0.18)
    static let outline = Color(red: 0.12, green: 0.08, blue: 0.10)
    static let tvBody = Color(red: 0.55, green: 0.38, blue: 0.24)
    static let tvBodyDark = Color(red: 0.36, green: 0.24, blue: 0.15)

    enum BoyPose {
        /// Standing with a stick; `armAngle` in radians (0 points right, negative is up).
        case poking(armAngle: Double)
        /// Looking through binoculars; `squint` 0...1.
        case binoculars(squint: Double)
        /// Sitting on the floor with the stick down.
        case sad
    }

    /// Draws the boy inside a 100 x 140 box whose top-left corner is `origin`.
    static func drawBoy(_ ctx: GraphicsContext, at origin: CGPoint, pose: BoyPose, bounce: Double = 0) {
        var c = ctx
        c.translateBy(x: origin.x, y: origin.y + CGFloat(pose.isSad ? 24 : -bounce))
        let line = StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round)

        // Legs and shoes
        if pose.isSad {
            // Sitting: legs stretched forward.
            c.fill(Path(roundedRect: CGRect(x: 36, y: 86, width: 40, height: 10), cornerRadius: 5), with: .color(jeans))
            c.fill(Path(roundedRect: CGRect(x: 38, y: 98, width: 36, height: 10), cornerRadius: 5), with: .color(jeans.opacity(0.85)))
            c.fill(Path(ellipseIn: CGRect(x: 72, y: 82, width: 10, height: 16)), with: .color(shoe))
            c.fill(Path(ellipseIn: CGRect(x: 70, y: 96, width: 10, height: 15)), with: .color(shoe))
        } else {
            c.fill(Path(roundedRect: CGRect(x: 31, y: 86, width: 9, height: 32), cornerRadius: 3), with: .color(jeans))
            c.fill(Path(roundedRect: CGRect(x: 43, y: 86, width: 9, height: 32), cornerRadius: 3), with: .color(jeans))
            c.fill(Path(ellipseIn: CGRect(x: 28, y: 114, width: 15, height: 8)), with: .color(shoe))
            c.fill(Path(ellipseIn: CGRect(x: 41, y: 114, width: 16, height: 8)), with: .color(shoe))
        }

        // Back arm (hangs down, or holds the binoculars)
        if case .binoculars = pose {
            var arm = Path()
            arm.move(to: CGPoint(x: 34, y: 54)); arm.addLine(to: CGPoint(x: 56, y: 40))
            c.stroke(arm, with: .color(skinShade), style: StrokeStyle(lineWidth: 6, lineCap: .round))
        } else {
            var arm = Path()
            arm.move(to: CGPoint(x: 32, y: 54)); arm.addLine(to: CGPoint(x: 26, y: 78))
            c.stroke(arm, with: .color(skinShade), style: StrokeStyle(lineWidth: 6, lineCap: .round))
        }

        // T-shirt with stripes
        let shirtRect = CGRect(x: 26, y: 46, width: 30, height: 42)
        let shirtPath = Path(roundedRect: shirtRect, cornerRadius: 9)
        c.fill(shirtPath, with: .color(shirt))
        var stripes = c
        stripes.clip(to: shirtPath)
        for y in stride(from: 56.0, to: 88.0, by: 10.0) {
            stripes.fill(Path(CGRect(x: 26, y: y, width: 30, height: 4)), with: .color(shirtStripe))
        }
        c.stroke(shirtPath, with: .color(outline.opacity(0.5)), style: line)

        // Head
        let tilt: CGFloat = pose.isSad ? 6 : 0
        let head = CGRect(x: 24, y: 12 + tilt, width: 34, height: 34)
        c.fill(Path(ellipseIn: CGRect(x: 54, y: 26 + tilt, width: 7, height: 9)), with: .color(skinShade)) // nose
        c.fill(Path(ellipseIn: head), with: .color(skin))
        c.stroke(Path(ellipseIn: head), with: .color(outline.opacity(0.5)), style: line)
        // Hair with a cowlick
        var hairPath = Path()
        hairPath.move(to: CGPoint(x: 24, y: 30 + tilt))
        hairPath.addCurve(to: CGPoint(x: 58, y: 24 + tilt), control1: CGPoint(x: 22, y: 6 + tilt), control2: CGPoint(x: 52, y: 4 + tilt))
        hairPath.addLine(to: CGPoint(x: 48, y: 20 + tilt))
        hairPath.addLine(to: CGPoint(x: 40, y: 24 + tilt))
        hairPath.addLine(to: CGPoint(x: 30, y: 21 + tilt))
        hairPath.closeSubpath()
        c.fill(hairPath, with: .color(hair))
        var cowlick = Path()
        cowlick.move(to: CGPoint(x: 38, y: 12 + tilt))
        cowlick.addQuadCurve(to: CGPoint(x: 44, y: 2 + tilt), control: CGPoint(x: 36, y: 4 + tilt))
        c.stroke(cowlick, with: .color(hair), style: StrokeStyle(lineWidth: 3, lineCap: .round))
        // Cheek
        c.fill(Path(ellipseIn: CGRect(x: 44, y: 33 + tilt, width: 7, height: 4)), with: .color(Color.red.opacity(0.25)))

        switch pose {
        case .poking(let angle):
            face(c, tilt: 0, sad: false)
            // Front arm with the stick
            let shoulder = CGPoint(x: 46, y: 55)
            let dir = CGPoint(x: cos(angle), y: sin(angle))
            let hand = CGPoint(x: shoulder.x + dir.x * 20, y: shoulder.y + dir.y * 20)
            var stickPath = Path()
            stickPath.move(to: CGPoint(x: hand.x - dir.x * 8, y: hand.y - dir.y * 8))
            stickPath.addLine(to: CGPoint(x: hand.x + dir.x * 64, y: hand.y + dir.y * 64))
            c.stroke(stickPath, with: .color(stick), style: StrokeStyle(lineWidth: 3.5, lineCap: .round))
            var arm = Path()
            arm.move(to: shoulder); arm.addLine(to: hand)
            c.stroke(arm, with: .color(skin), style: StrokeStyle(lineWidth: 6, lineCap: .round))
            c.fill(Path(ellipseIn: CGRect(x: hand.x - 4, y: hand.y - 4, width: 8, height: 8)), with: .color(skin))
        case .binoculars(let squint):
            // Squinting brow above the binoculars
            var brow = Path()
            brow.move(to: CGPoint(x: 44, y: 20 + 2 * squint)); brow.addLine(to: CGPoint(x: 54, y: 22 + 3 * squint))
            c.stroke(brow, with: .color(hair), style: StrokeStyle(lineWidth: 2.5, lineCap: .round))
            // Mouth pursed in concentration
            c.fill(Path(ellipseIn: CGRect(x: 48, y: 38, width: 4, height: 3)), with: .color(outline.opacity(0.7)))
            // Binoculars
            for y in [21.0, 31.0] {
                let barrel = CGRect(x: 50, y: y, width: 18, height: 8)
                c.fill(Path(roundedRect: barrel, cornerRadius: 3), with: .color(Color(white: 0.18)))
                c.fill(Path(ellipseIn: CGRect(x: 65, y: y, width: 5, height: 8)), with: .color(Color(red: 0.55, green: 0.8, blue: 1).opacity(0.9)))
            }
            c.fill(Path(CGRect(x: 56, y: 28, width: 6, height: 4)), with: .color(Color(white: 0.3)))
            // Front arm holding them
            var arm = Path()
            arm.move(to: CGPoint(x: 46, y: 56)); arm.addLine(to: CGPoint(x: 58, y: 40))
            c.stroke(arm, with: .color(skin), style: StrokeStyle(lineWidth: 6, lineCap: .round))
        case .sad:
            face(c, tilt: tilt, sad: true)
            // Stick lying on the floor
            var stickPath = Path()
            stickPath.move(to: CGPoint(x: 52, y: 70)); stickPath.addLine(to: CGPoint(x: 100, y: 108))
            c.stroke(stickPath, with: .color(stick), style: StrokeStyle(lineWidth: 3.5, lineCap: .round))
            var arm = Path()
            arm.move(to: CGPoint(x: 46, y: 56)); arm.addLine(to: CGPoint(x: 54, y: 72))
            c.stroke(arm, with: .color(skin), style: StrokeStyle(lineWidth: 6, lineCap: .round))
        }
    }

    private static func face(_ c: GraphicsContext, tilt: CGFloat, sad: Bool) {
        let eye = Color(red: 0.12, green: 0.08, blue: 0.10)
        c.fill(Path(ellipseIn: CGRect(x: 44, y: 25 + tilt, width: 4, height: 5)), with: .color(eye))
        c.fill(Path(ellipseIn: CGRect(x: 51, y: 25 + tilt, width: 4, height: 5)), with: .color(eye))
        var mouth = Path()
        if sad {
            mouth.move(to: CGPoint(x: 45, y: 40 + tilt))
            mouth.addQuadCurve(to: CGPoint(x: 53, y: 40 + tilt), control: CGPoint(x: 49, y: 35 + tilt))
            var brows = Path()
            brows.move(to: CGPoint(x: 42, y: 22 + tilt)); brows.addLine(to: CGPoint(x: 47, y: 20 + tilt))
            brows.move(to: CGPoint(x: 51, y: 20 + tilt)); brows.addLine(to: CGPoint(x: 56, y: 22 + tilt))
            c.stroke(brows, with: .color(hair), style: StrokeStyle(lineWidth: 2, lineCap: .round))
            // A tear
            c.fill(Path(ellipseIn: CGRect(x: 54, y: 31 + tilt, width: 3, height: 5)), with: .color(Color(red: 0.5, green: 0.8, blue: 1)))
        } else {
            mouth.move(to: CGPoint(x: 46, y: 37 + tilt))
            mouth.addQuadCurve(to: CGPoint(x: 54, y: 36 + tilt), control: CGPoint(x: 50, y: 41 + tilt))
        }
        c.stroke(mouth, with: .color(eye), style: StrokeStyle(lineWidth: 2, lineCap: .round))
    }

    enum TVMood { case asleep, ouch, awake, wink }

    /// An old TV on legs with rabbit-ear antennas and a face on the screen,
    /// inside a 110 x 100 box whose top-left corner is `origin`.
    static func drawTV(_ ctx: GraphicsContext, at origin: CGPoint, mood: TVMood, code: String? = nil) {
        var c = ctx
        c.translateBy(x: origin.x, y: origin.y)
        let line = StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round)
        // Antennas
        var ears = Path()
        ears.move(to: CGPoint(x: 55, y: 18)); ears.addLine(to: CGPoint(x: 36, y: 0))
        ears.move(to: CGPoint(x: 55, y: 18)); ears.addLine(to: CGPoint(x: 78, y: 2))
        c.stroke(ears, with: .color(Color(white: 0.75)), style: StrokeStyle(lineWidth: 2, lineCap: .round))
        c.fill(Path(ellipseIn: CGRect(x: 33, y: -3, width: 6, height: 6)), with: .color(Color(white: 0.85)))
        c.fill(Path(ellipseIn: CGRect(x: 75, y: -1, width: 6, height: 6)), with: .color(Color(white: 0.85)))
        // Legs
        var legs = Path()
        legs.move(to: CGPoint(x: 22, y: 86)); legs.addLine(to: CGPoint(x: 16, y: 100))
        legs.move(to: CGPoint(x: 88, y: 86)); legs.addLine(to: CGPoint(x: 94, y: 100))
        c.stroke(legs, with: .color(tvBodyDark), style: StrokeStyle(lineWidth: 4, lineCap: .round))
        // Cabinet
        let body = Path(roundedRect: CGRect(x: 4, y: 16, width: 102, height: 72), cornerRadius: 12)
        c.fill(body, with: .linearGradient(Gradient(colors: [tvBody, tvBodyDark]),
                                           startPoint: CGPoint(x: 0, y: 16), endPoint: CGPoint(x: 0, y: 88)))
        c.stroke(body, with: .color(outline.opacity(0.6)), style: line)
        // Knobs on the side
        c.fill(Path(ellipseIn: CGRect(x: 88, y: 30, width: 10, height: 10)), with: .color(Color(white: 0.85)))
        c.fill(Path(ellipseIn: CGRect(x: 88, y: 46, width: 10, height: 10)), with: .color(Color(white: 0.85)))
        // Screen
        let screenRect = CGRect(x: 12, y: 24, width: 72, height: 56)
        let screen = Path(roundedRect: screenRect, cornerRadius: 10)
        let lit = mood != .asleep
        c.fill(screen, with: .radialGradient(
            Gradient(colors: lit ? [Color(red: 0.75, green: 0.95, blue: 1), Color(red: 0.25, green: 0.55, blue: 0.75)]
                                 : [Color(white: 0.28), Color(white: 0.12)]),
            center: CGPoint(x: 48, y: 48), startRadius: 0, endRadius: 50))
        c.stroke(screen, with: .color(outline.opacity(0.7)), style: line)

        let ink = lit ? Color(red: 0.05, green: 0.15, blue: 0.25) : Color(white: 0.6)
        if let code {
            let text = c.resolve(Text(code).font(.system(size: 9, weight: .heavy, design: .rounded)).foregroundColor(ink.opacity(0.8)))
            c.draw(text, at: CGPoint(x: 48, y: 52))
            return
        }
        var eyes = Path()
        switch mood {
        case .asleep:
            eyes.move(to: CGPoint(x: 30, y: 46)); eyes.addQuadCurve(to: CGPoint(x: 40, y: 46), control: CGPoint(x: 35, y: 50))
            eyes.move(to: CGPoint(x: 56, y: 46)); eyes.addQuadCurve(to: CGPoint(x: 66, y: 46), control: CGPoint(x: 61, y: 50))
        case .ouch:
            eyes.move(to: CGPoint(x: 30, y: 42)); eyes.addLine(to: CGPoint(x: 39, y: 46)); eyes.addLine(to: CGPoint(x: 30, y: 50))
            eyes.move(to: CGPoint(x: 66, y: 42)); eyes.addLine(to: CGPoint(x: 57, y: 46)); eyes.addLine(to: CGPoint(x: 66, y: 50))
        case .awake:
            c.fill(Path(ellipseIn: CGRect(x: 31, y: 40, width: 8, height: 10)), with: .color(ink))
            c.fill(Path(ellipseIn: CGRect(x: 57, y: 40, width: 8, height: 10)), with: .color(ink))
        case .wink:
            c.fill(Path(ellipseIn: CGRect(x: 31, y: 40, width: 8, height: 10)), with: .color(ink))
            eyes.move(to: CGPoint(x: 56, y: 46)); eyes.addQuadCurve(to: CGPoint(x: 66, y: 46), control: CGPoint(x: 61, y: 41))
        }
        c.stroke(eyes, with: .color(ink), style: StrokeStyle(lineWidth: 2.5, lineCap: .round))
        var mouth = Path()
        switch mood {
        case .ouch:
            mouth.addEllipse(in: CGRect(x: 44, y: 58, width: 8, height: 10))
            c.fill(mouth, with: .color(ink))
        case .asleep:
            mouth.move(to: CGPoint(x: 44, y: 63)); mouth.addLine(to: CGPoint(x: 52, y: 63))
            c.stroke(mouth, with: .color(ink), style: StrokeStyle(lineWidth: 2, lineCap: .round))
        default:
            mouth.move(to: CGPoint(x: 38, y: 59)); mouth.addQuadCurve(to: CGPoint(x: 58, y: 59), control: CGPoint(x: 48, y: 70))
            c.stroke(mouth, with: .color(ink), style: StrokeStyle(lineWidth: 2.5, lineCap: .round))
        }
    }

    /// A speech bubble with text, centred at `center`, tail pointing to `tail`.
    static func drawBubble(_ ctx: GraphicsContext, text: String, center: CGPoint, tail: CGPoint, size: CGFloat = 13) {
        let resolved = ctx.resolve(Text(text).font(.system(size: size, weight: .heavy, design: .rounded))
            .foregroundColor(outline))
        let measured = resolved.measure(in: CGSize(width: 160, height: 60))
        let rect = CGRect(x: center.x - measured.width / 2 - 8, y: center.y - measured.height / 2 - 5,
                          width: measured.width + 16, height: measured.height + 10)
        var bubble = Path(roundedRect: rect, cornerRadius: rect.height / 2)
        var tailPath = Path()
        tailPath.move(to: CGPoint(x: center.x - 5, y: center.y))
        tailPath.addLine(to: tail)
        tailPath.addLine(to: CGPoint(x: center.x + 5, y: center.y))
        tailPath.closeSubpath()
        bubble.addPath(tailPath)
        ctx.fill(bubble, with: .color(.white))
        ctx.draw(resolved, in: CGRect(x: center.x - measured.width / 2, y: center.y - measured.height / 2,
                                     width: measured.width, height: measured.height))
    }
}

extension Doodle.BoyPose {
    var isSad: Bool {
        if case .sad = self { return true }
        return false
    }
}

/// Draws into a fixed design space and scales it to fit the frame it is given.
struct DoodleCanvas: View {
    let designSize: CGSize
    var paused = false
    let draw: (GraphicsContext, Double) -> Void

    var body: some View {
        TimelineView(.animation(minimumInterval: 1 / 30, paused: paused || Motion.reduced)) { timeline in
            let t = timeline.date.timeIntervalSinceReferenceDate
            Canvas { ctx, size in
                guard designSize.width > 0, designSize.height > 0 else { return }
                let scale = min(size.width / designSize.width, size.height / designSize.height)
                var c = ctx
                c.translateBy(x: (size.width - designSize.width * scale) / 2,
                              y: (size.height - designSize.height * scale) / 2)
                c.scaleBy(x: scale, y: scale)
                draw(c, t)
            }
        }
        .accessibilityHidden(true)
        .allowsHitTesting(false)
    }
}

// MARK: - Scenes

/// The boy pokes the TV with a stick: three pokes ("Ouch!"), then the TV wakes up and winks.
/// Used in the onboarding (instead of a Wi-Fi icon) and while connecting.
struct PokeTVScene: View {
    var body: some View {
        DoodleCanvas(designSize: CGSize(width: 300, height: 170)) { ctx, t in
            let cycle = t.truncatingRemainder(dividingBy: 5)
            let poking = cycle < 3
            let p = cycle.truncatingRemainder(dividingBy: 1)
            var angle = -0.55
            var contact = false
            if poking {
                if p < 0.3 { angle = -0.55 - 0.25 * (p / 0.3) }
                else if p < 0.45 { angle = -0.8 + 0.68 * ((p - 0.3) / 0.15) }
                else if p < 0.7 { angle = -0.12; contact = true }
                else { angle = -0.12 - 0.43 * ((p - 0.7) / 0.3) }
            }
            let mood: Doodle.TVMood = poking ? (contact ? .ouch : .asleep) : (cycle > 3.6 && cycle < 4.3 ? .wink : .awake)
            let shake = contact ? 3 * sin(t * 70) : 0
            let hop = poking ? 0 : 6 * abs(sin((cycle - 3) * 6))
            // Floor
            ctx.fill(Path(ellipseIn: CGRect(x: 40, y: 150, width: 240, height: 14)), with: .color(Color.black.opacity(0.25)))
            Doodle.drawTV(ctx, at: CGPoint(x: 180 + shake, y: 54), mood: mood)
            Doodle.drawBoy(ctx, at: CGPoint(x: 58, y: 24), pose: .poking(armAngle: angle), bounce: hop)
            if contact {
                Doodle.drawBubble(ctx, text: L("Ой!"), center: CGPoint(x: 250, y: 22), tail: CGPoint(x: 236, y: 50))
            }
            if !poking {
                // Little sparkles around the happy TV
                for i in 0..<3 {
                    let a = Double(i) * 2.1 + t * 2
                    let r = 64.0
                    let x = 235 + r * cos(a), y = 104 + r * 0.6 * sin(a)
                    ctx.fill(Path(ellipseIn: CGRect(x: x, y: y, width: 5, height: 5)), with: .color(Neon.cyan))
                }
            }
        }
    }
}

/// The boy squints through binoculars at the code on the TV.
struct BinocularsScene: View {
    var showsBubble = true
    var body: some View {
        DoodleCanvas(designSize: CGSize(width: 300, height: 150)) { ctx, t in
            let squint = 0.5 + 0.5 * sin(t * 2.2)
            let lean = 2 * sin(t * 1.3)
            ctx.fill(Path(ellipseIn: CGRect(x: 30, y: 136, width: 250, height: 12)), with: .color(Color.black.opacity(0.25)))
            Doodle.drawTV(ctx, at: CGPoint(x: 182, y: 42), mood: .awake, code: "7A3F1C")
            Doodle.drawBoy(ctx, at: CGPoint(x: 40 + lean, y: 12), pose: .binoculars(squint: squint))
            if showsBubble {
                Doodle.drawBubble(ctx, text: L("Что там написано?.."), center: CGPoint(x: 150, y: 12),
                                  tail: CGPoint(x: 110, y: 30), size: 12)
            }
        }
    }
}

/// The boy sits on the floor with his stick: the TV wasn't found.
struct SadBoyScene: View {
    var body: some View {
        DoodleCanvas(designSize: CGSize(width: 220, height: 130)) { ctx, t in
            ctx.fill(Path(ellipseIn: CGRect(x: 20, y: 116, width: 190, height: 10)), with: .color(Color.black.opacity(0.25)))
            Doodle.drawTV(ctx, at: CGPoint(x: 110, y: 22), mood: .asleep)
            Doodle.drawBoy(ctx, at: CGPoint(x: 0, y: -14), pose: .sad)
            // "z" floating out of the sleeping TV
            let p = (t / 2.4).truncatingRemainder(dividingBy: 1)
            let z = ctx.resolve(Text("z").font(.system(size: 12 + 6 * p, weight: .heavy, design: .rounded))
                .foregroundColor(Color.white.opacity(1 - p)))
            ctx.draw(z, at: CGPoint(x: 200 + 8 * p, y: 30 - 24 * p))
        }
    }
}

/// The grumpy old remote that comments on the onboarding.
struct GrumpyRemote: View {
    var body: some View {
        DoodleCanvas(designSize: CGSize(width: 40, height: 60)) { ctx, t in
            let frown = 0.5 + 0.5 * sin(t * 1.5)
            let body = Path(roundedRect: CGRect(x: 4, y: 4, width: 32, height: 54), cornerRadius: 7)
            ctx.fill(body, with: .linearGradient(Gradient(colors: [Color(red: 0.86, green: 0.80, blue: 0.66), Color(red: 0.62, green: 0.55, blue: 0.42)]),
                                                 startPoint: .zero, endPoint: CGPoint(x: 0, y: 58)))
            ctx.stroke(body, with: .color(Doodle.outline.opacity(0.6)), lineWidth: 1.5)
            // Grumpy brows and eyes
            var brows = Path()
            brows.move(to: CGPoint(x: 10, y: 12 + frown)); brows.addLine(to: CGPoint(x: 18, y: 15))
            brows.move(to: CGPoint(x: 30, y: 12 + frown)); brows.addLine(to: CGPoint(x: 22, y: 15))
            ctx.stroke(brows, with: .color(Doodle.outline), style: StrokeStyle(lineWidth: 2, lineCap: .round))
            ctx.fill(Path(ellipseIn: CGRect(x: 12, y: 17, width: 4, height: 4)), with: .color(Doodle.outline))
            ctx.fill(Path(ellipseIn: CGRect(x: 24, y: 17, width: 4, height: 4)), with: .color(Doodle.outline))
            // Moustache
            var tache = Path()
            tache.move(to: CGPoint(x: 9, y: 28))
            tache.addQuadCurve(to: CGPoint(x: 20, y: 25), control: CGPoint(x: 14, y: 22))
            tache.addQuadCurve(to: CGPoint(x: 31, y: 28), control: CGPoint(x: 26, y: 22))
            ctx.stroke(tache, with: .color(Color(white: 0.95)), style: StrokeStyle(lineWidth: 3, lineCap: .round))
            // Its only two buttons
            ctx.fill(Path(ellipseIn: CGRect(x: 11, y: 36, width: 8, height: 8)), with: .color(Color(red: 0.8, green: 0.2, blue: 0.15)))
            ctx.fill(Path(ellipseIn: CGRect(x: 22, y: 36, width: 8, height: 8)), with: .color(Color(white: 0.3)))
        }
        .frame(width: 30, height: 45)
    }
}

/// A grumpy line from the old remote, in a speech bubble.
struct GrumpyTip: View {
    let text: String

    var body: some View {
        HStack(alignment: .bottom, spacing: 8) {
            GrumpyRemote()
            // A paper note pinned to the wood with a red pin
            Text(text)
                .font(WFont.note(14))
                .foregroundStyle(Walnut.ink)
                .lineLimit(3)
                .minimumScaleFactor(0.8)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, 14)
                .padding(.top, 12)
                .padding(.bottom, 9)
                .background(
                    Rectangle()
                        .fill(LinearGradient(colors: [Color(red: 0.98, green: 0.95, blue: 0.86), Color(red: 0.90, green: 0.85, blue: 0.72)],
                                             startPoint: .top, endPoint: .bottom))
                        .shadow(color: .black.opacity(0.45), radius: 4, x: 1, y: 3)
                )
                .overlay(alignment: .top) {
                    Circle()
                        .fill(RadialGradient(colors: [Walnut.redLight, Walnut.red], center: UnitPoint(x: 0.35, y: 0.3), startRadius: 0, endRadius: 6))
                        .frame(width: 10, height: 10)
                        .shadow(color: .black.opacity(0.5), radius: 1, y: 1)
                        .offset(y: -3)
                }
                .rotationEffect(.degrees(-1.5))
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(text)
    }
}
