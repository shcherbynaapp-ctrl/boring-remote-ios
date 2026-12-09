import SwiftUI

/// A drift of snow lying on the top edge of a rounded panel. Its base follows the
/// panel's top edge and rounded corners, its top is a soft lumpy mound, and a few
/// drips hang over the front edge. The same seed always gives the same drift.
struct SnowDrift: Shape {
    /// Corner radius of the panel the snow lies on.
    var cornerRadius: CGFloat = 18
    /// Where the panel's top edge is, from the top of this shape.
    var base: CGFloat = 12
    var seed: UInt64 = 3

    func path(in rect: CGRect) -> Path {
        var rng = SeededRandom(seed: seed)
        let w = rect.width
        let r = min(cornerRadius, w / 4)
        var p = Path()
        // Left end: the snow thins out going down the rounded corner.
        let leftEnd = CGPoint(x: r * 0.18, y: base + r * 0.45)
        p.move(to: leftEnd)
        p.addQuadCurve(to: CGPoint(x: r * 0.9, y: base * 0.45), control: CGPoint(x: r * 0.05, y: base * 0.2))
        // Lumpy top: wide soft mounds, a little higher in the middle.
        var x = r * 0.9
        let end = w - r * 0.9
        while x < end - 1 {
            let step = min(end - x, 34 + rng.next() * 40)
            let t = (x + step / 2) / w
            let lift = base * (0.35 + 0.5 * sin(t * .pi)) + rng.next() * 3
            let next = CGPoint(x: x + step, y: base * 0.45 - (rng.next() - 0.5) * 3)
            p.addQuadCurve(to: next, control: CGPoint(x: x + step / 2, y: base * 0.45 - lift))
            x += step
        }
        let rightEnd = CGPoint(x: w - r * 0.18, y: base + r * 0.45)
        p.addQuadCurve(to: rightEnd, control: CGPoint(x: w - r * 0.05, y: base * 0.2))
        // Underside: hugs the corner, then runs along the top edge with a few drips.
        p.addQuadCurve(to: CGPoint(x: w - r, y: base + 2), control: CGPoint(x: w - r * 0.35, y: base + 1))
        x = w - r
        while x > r {
            let step = min(x - r, 22 + rng.next() * 46)
            if rng.next() > 0.45 && step > 18 {
                // A rounded drip hanging over the edge
                let width = 8 + rng.next() * 8
                let depth = 5 + rng.next() * 8
                let mid = x - step / 2
                p.addLine(to: CGPoint(x: mid + width / 2, y: base + 2))
                p.addCurve(to: CGPoint(x: mid - width / 2, y: base + 2),
                           control1: CGPoint(x: mid + width / 2, y: base + depth * 1.3),
                           control2: CGPoint(x: mid - width / 2, y: base + depth * 1.3))
            }
            x -= step
            p.addLine(to: CGPoint(x: x, y: base + 2 + rng.next() * 1.5))
        }
        p.addQuadCurve(to: leftEnd, control: CGPoint(x: r * 0.35, y: base + 1))
        p.closeSubpath()
        return p
    }
}

/// A cap of snow on a round knob: thick on top, thinning towards the sides.
struct KnobSnow: Shape {
    /// Radius of the circle the snow lies on, centred in the rect.
    var radius: CGFloat
    var thickness: CGFloat = 13
    var seed: UInt64 = 8

    func path(in rect: CGRect) -> Path {
        var rng = SeededRandom(seed: seed)
        let c = CGPoint(x: rect.midX, y: rect.midY)
        func point(_ degrees: Double, _ r: CGFloat) -> CGPoint {
            let a = degrees * Double.pi / 180
            return CGPoint(x: c.x + r * CGFloat(cos(a)), y: c.y + r * CGFloat(sin(a)))
        }
        let from = 205.0, to = 335.0
        var p = Path()
        p.move(to: point(from, radius - 1))
        // Outer, lumpy contour
        var d = from
        while d < to {
            let next = min(to, d + 10)
            let mid = (d + next) / 2
            let t = (mid - from) / (to - from)
            let h = thickness * CGFloat(pow(sin(t * Double.pi), 0.7)) + rng.next() * 2.5
            p.addQuadCurve(to: point(next, radius + h * 0.75), control: point(mid, radius + h))
            d = next
        }
        p.addLine(to: point(to, radius - 1))
        // Inner contour along the knob, with two small drips
        d = to
        while d > from {
            let next = max(from, d - 13)
            let drip: CGFloat = rng.next() > 0.6 ? 5 + rng.next() * 4 : 1
            p.addQuadCurve(to: point(next, radius - 1), control: point((d + next) / 2, radius - drip))
            d = next
        }
        p.closeSubpath()
        return p
    }
}

extension View {
    /// Snow lying on top of a rounded panel of this view's width.
    func snowDrift(cornerRadius: CGFloat, seed: UInt64) -> some View {
        overlay(alignment: .top) {
            SnowDrift(cornerRadius: cornerRadius, base: 12, seed: seed)
                .fill(LinearGradient(colors: [.white, WoodSkin.snow, WoodSkin.snowShade], startPoint: .top, endPoint: .bottom))
                .overlay(SnowDrift(cornerRadius: cornerRadius, base: 12, seed: seed)
                    .stroke(Color.white.opacity(0.9), lineWidth: 1)
                    .blur(radius: 0.5))
                .shadow(color: Color(red: 0.1, green: 0.15, blue: 0.3).opacity(0.35), radius: 2, y: 2)
                .frame(height: 30)
                .padding(.horizontal, -2)
                .offset(y: -12)
                .allowsHitTesting(false)
                .accessibilityHidden(true)
        }
    }
}
