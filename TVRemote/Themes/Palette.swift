import SwiftUI

/// The colours and lettering of every window (settings, TVs, pairing, touchpad, keyboard,
/// apps, onboarding) for the chosen design, so nothing looks out of place next to the remote.
/// The walnut windows read their colours through `Walnut.*`, which comes from here.
struct Palette {
    enum Lettering {
        /// Playfair titles, Oswald labels: wood, paper, paint.
        case classic
        /// Oswald everywhere: neon, metal.
        case tech
        /// Rounded system letters: soft, cute and clean designs.
        case soft
    }

    var light = false
    /// A blurred picture of the design behind every window; nil draws walnut grain.
    var backdrop: String? = nil
    var lettering = Lettering.classic
    /// Panels are walnut with grain (the walnut designs).
    var grain = true
    /// The display glass and text fields are light (paper, LCD), not dark glass.
    var lightGlass = false

    // Wood: backgrounds and panels.
    var woodLight: Color
    var wood: Color
    var woodDark: Color
    var panelWood: Color
    // Frames and fittings.
    var brassLight: Color
    var brass: Color
    var brassDark: Color
    // Main text and the main key.
    var cream: Color
    var creamShade: Color
    var creamSide: Color
    var ink: Color
    // Recesses.
    var well: Color
    var wellDeep: Color
    // Secondary text.
    var label: Color
    var labelDim: Color
    // Accent glow.
    var amber: Color
    var amberGlow: Color
    var red: Color
    var redLight: Color
    var green: Color
    // Dark keys, knobs and the touchpad.
    var bakeliteLight: Color
    var bakelite: Color
    var keySide: Color
    // Display glass and text fields.
    var glassTop: Color
    var glassBottom: Color
    var ledOff: Color

    static var current: Palette { SkinStore.current.palette }

    /// Shadow under engraved and title text: dark on dark designs, a light lift on light ones.
    var engrave: Color { light ? Color.white.opacity(0.75) : Color.black.opacity(0.6) }
    var lift: Color { light ? Color.white.opacity(0.5) : Color.white.opacity(0.12) }
    var scheme: ColorScheme { light ? .light : .dark }
}

private func c(_ hex: UInt32) -> Color { Color(hex: hex) }

extension Palette {
    static let walnut = Palette(
        woodLight: Color(red: 0.42, green: 0.23, blue: 0.11), wood: Color(red: 0.33, green: 0.17, blue: 0.08),
        woodDark: Color(red: 0.22, green: 0.11, blue: 0.05), panelWood: Color(red: 0.30, green: 0.16, blue: 0.07),
        brassLight: Color(red: 0.95, green: 0.89, blue: 0.68), brass: Color(red: 0.79, green: 0.64, blue: 0.35),
        brassDark: Color(red: 0.49, green: 0.36, blue: 0.13),
        cream: Color(red: 0.96, green: 0.92, blue: 0.82), creamShade: Color(red: 0.83, green: 0.75, blue: 0.60),
        creamSide: Color(red: 0.56, green: 0.48, blue: 0.33), ink: Color(red: 0.23, green: 0.14, blue: 0.07),
        well: Color(red: 0.16, green: 0.08, blue: 0.04), wellDeep: Color(red: 0.11, green: 0.05, blue: 0.02),
        label: Color(red: 0.92, green: 0.84, blue: 0.66), labelDim: Color(red: 0.78, green: 0.68, blue: 0.53),
        amber: Color(red: 1.0, green: 0.66, blue: 0.27), amberGlow: Color(red: 1.0, green: 0.54, blue: 0.11),
        red: Color(red: 0.85, green: 0.19, blue: 0.11), redLight: Color(red: 1.0, green: 0.48, blue: 0.39),
        green: Color(red: 0.38, green: 0.88, blue: 0.42),
        bakeliteLight: Color(red: 0.42, green: 0.27, blue: 0.19), bakelite: Color(red: 0.26, green: 0.14, blue: 0.08),
        keySide: Color(red: 0.13, green: 0.06, blue: 0.03),
        glassTop: Color(red: 0.17, green: 0.07, blue: 0.02), glassBottom: Color(red: 0.07, green: 0.02, blue: 0.0),
        ledOff: Color(red: 0.2, green: 0.1, blue: 0.05))

    /// Builds a palette from a few base colours.
    private static func make(light: Bool = false, backdrop: String, lettering: Lettering,
                             bg: UInt32, panel: UInt32, panelDark: UInt32,
                             frame: (UInt32, UInt32, UInt32),
                             text: UInt32, textShade: UInt32, textSide: UInt32, onText: UInt32,
                             label: UInt32, labelDim: UInt32,
                             accent: UInt32, glow: UInt32, red: UInt32,
                             key: (UInt32, UInt32, UInt32),
                             well: UInt32, wellDeep: UInt32,
                             glass: (UInt32, UInt32), ledOff: UInt32) -> Palette {
        let g = glass.1
        let glassLuma = 0.3 * Double((g >> 16) & 0xFF) + 0.59 * Double((g >> 8) & 0xFF) + 0.11 * Double(g & 0xFF)
        return Palette(light: light, backdrop: backdrop, lettering: lettering, grain: false, lightGlass: glassLuma > 128,
                woodLight: c(panel), wood: c(bg), woodDark: c(panelDark), panelWood: c(panel),
                brassLight: c(frame.0), brass: c(frame.1), brassDark: c(frame.2),
                cream: c(text), creamShade: c(textShade), creamSide: c(textSide), ink: c(onText),
                well: c(well), wellDeep: c(wellDeep),
                label: c(label), labelDim: c(labelDim),
                amber: c(accent), amberGlow: c(glow), red: c(red), redLight: Color(hex: red).opacity(0.85),
                green: c(0x5BE36A),
                bakeliteLight: c(key.0), bakelite: c(key.1), keySide: c(key.2),
                glassTop: c(glass.0), glassBottom: c(glass.1), ledOff: c(ledOff))
    }

    static let cyber = make(backdrop: "ThemeCyberThumb", lettering: .tech,
        bg: 0x0E1116, panel: 0x1A1F27, panelDark: 0x0B0E13, frame: (0xFF9BE6, 0xE04FC0, 0x7A2468),
        text: 0xF4ECFF, textShade: 0xC9BCE6, textSide: 0x6E5F8F, onText: 0x1A1030,
        label: 0xDCCFF5, labelDim: 0x9C93B5, accent: 0xFF5FD2, glow: 0xFF2FBF, red: 0xFF3B5C,
        key: (0x2E3440, 0x1A1E25, 0x07090C), well: 0x07090C, wellDeep: 0x040507,
        glass: (0x170C24, 0x05030A), ledOff: 0x2A1830)

    static let brass: Palette = {
        var p = Palette.walnut
        p.backdrop = "ThemeBrassThumb"
        return p
    }()

    static let synthwave = make(backdrop: "ThemeSynthwaveThumb", lettering: .tech,
        bg: 0x1A0B24, panel: 0x2A1238, panelDark: 0x14081C, frame: (0xFFB3E6, 0xFF4FB8, 0x8A1F66),
        text: 0xFFF0FA, textShade: 0xF2C6E4, textSide: 0x8A4E78, onText: 0x2A0B24,
        label: 0xF5C9E8, labelDim: 0xC08DB5, accent: 0x2EE6FF, glow: 0x00C8FF, red: 0xFF3B6B,
        key: (0x3E1C52, 0x24102F, 0x0E0514), well: 0x0E0514, wellDeep: 0x08030C,
        glass: (0x22093A, 0x0A0312), ledOff: 0x2C1438)

    static let jungle = make(backdrop: "ThemeJungleThumb", lettering: .classic,
        bg: 0x1C2A14, panel: 0x2B3A1E, panelDark: 0x152010, frame: (0xE8CD94, 0xA77B45, 0x5A3D1C),
        text: 0xF3EAD2, textShade: 0xCDB98C, textSide: 0x7A6A44, onText: 0x2E3A1C,
        label: 0xE2D7B5, labelDim: 0xB9B08E, accent: 0xB6E05A, glow: 0x8BC34A, red: 0xD9442F,
        key: (0x5A4628, 0x3A2C1C, 0x15100A), well: 0x101A0A, wellDeep: 0x0A1006,
        glass: (0x223018, 0x0E160A), ledOff: 0x26301A)

    static let amp = make(backdrop: "ThemeAmpThumb", lettering: .tech,
        bg: 0x141210, panel: 0x22201E, panelDark: 0x0F0E0D, frame: (0xF4F4F4, 0xA8A8A8, 0x4A4A4A),
        text: 0xF0ECE6, textShade: 0xBDBDBD, textSide: 0x6A6A6A, onText: 0x1C1A18,
        label: 0xD8D2C8, labelDim: 0x9A948C, accent: 0xFFB347, glow: 0xFF8C1A, red: 0xD8322A,
        key: (0x3E3C3A, 0x232120, 0x0B0A0A), well: 0x0A0909, wellDeep: 0x060505,
        glass: (0x1C130A, 0x070402), ledOff: 0x2A2420)

    static let minimal = make(light: true, backdrop: "ThemeMinimalThumb", lettering: .soft,
        bg: 0xE9E9EC, panel: 0xFFFFFF, panelDark: 0xF1F1F4, frame: (0xFFFFFF, 0xD1D1D6, 0xA1A1A8),
        text: 0x1D1D1F, textShade: 0x2C2C2E, textSide: 0x000000, onText: 0xFFFFFF,
        label: 0x3A3A3F, labelDim: 0x7A7A80, accent: 0x0A84FF, glow: 0x5AA9FF, red: 0xFF3B30,
        key: (0xFFFFFF, 0xECECEF, 0xBDBDC3), well: 0xD6D6DB, wellDeep: 0xCACACF,
        glass: (0x2A2A2C, 0x0E0E10), ledOff: 0xCFCFD4)

    static let marshmallow = make(light: true, backdrop: "ThemeMarshmallowThumb", lettering: .soft,
        bg: 0xFBE3E8, panel: 0xFFF6F8, panelDark: 0xFBE6EC, frame: (0xFFFFFF, 0xF2A9BE, 0xD77A98),
        text: 0x6B2E45, textShade: 0x56223A, textSide: 0x3A1526, onText: 0xFFFFFF,
        label: 0x8E4A63, labelDim: 0xB07A8E, accent: 0xFF5F95, glow: 0xFF8FB5, red: 0xF0506E,
        key: (0xFFFFFF, 0xFCE9EE, 0xE9B9C7), well: 0xF3CBD6, wellDeep: 0xEFC0CD,
        glass: (0xFFFFFF, 0xF8E6EC), ledOff: 0xF0C8D3)

    static let zombie = make(backdrop: "ThemeZombieThumb", lettering: .classic,
        bg: 0x151A10, panel: 0x263021, panelDark: 0x11160D, frame: (0xC2AC82, 0x7D6A48, 0x3E3322),
        text: 0xE9E2C8, textShade: 0xC4B98F, textSide: 0x6E6648, onText: 0x2A2A1A,
        label: 0xC9D3B0, labelDim: 0x9AA486, accent: 0x9CFF3F, glow: 0x6BE11A, red: 0xC0302A,
        key: (0x4A563D, 0x2D3626, 0x10140C), well: 0x0C1009, wellDeep: 0x070A05,
        glass: (0x1E2A16, 0x0A1006), ledOff: 0x222B1A)

    static let oil = make(backdrop: "ThemeOilThumb", lettering: .classic,
        bg: 0x1C2D4F, panel: 0x26406B, panelDark: 0x142443, frame: (0xFFE48A, 0xE0B23A, 0x8A6414),
        text: 0xFFF6DC, textShade: 0xE6D29C, textSide: 0x8C7A4A, onText: 0x1F3A6B,
        label: 0xEDE3C4, labelDim: 0xB8C1D6, accent: 0xFFD23F, glow: 0xFFB81C, red: 0xD9442F,
        key: (0x3A5C94, 0x24406B, 0x0F1E3A), well: 0x0F1C36, wellDeep: 0x0A1428,
        glass: (0x1A2C50, 0x0A1428), ledOff: 0x1E2F50)

    static let cosmos = make(backdrop: "ThemeCosmosThumb", lettering: .soft,
        bg: 0x0B0F24, panel: 0x171C3A, panelDark: 0x0A0D20, frame: (0xD2DAFF, 0x7C86D9, 0x3A3F7A),
        text: 0xEEF0FF, textShade: 0xBFC5EE, textSide: 0x5A6098, onText: 0x171C3A,
        label: 0xCDD2F5, labelDim: 0x8D93C2, accent: 0x7FE7FF, glow: 0x3CCBFF, red: 0xFF4D6D,
        key: (0x2E3466, 0x1B2045, 0x080A1A), well: 0x070A18, wellDeep: 0x04060F,
        glass: (0x111638, 0x04060F), ledOff: 0x1C2040)

    static let cartoon = make(light: true, backdrop: "ThemeCartoonThumb", lettering: .soft,
        bg: 0xFFE14F, panel: 0xFFF6CC, panelDark: 0xFFEB99, frame: (0x3A3A4A, 0x1F1F2B, 0x000000),
        text: 0x1F1F2B, textShade: 0x2E2E3E, textSide: 0x000000, onText: 0xFFF6CC,
        label: 0x3A3320, labelDim: 0x7A6A30, accent: 0xF0507A, glow: 0xFF7A9A, red: 0xE8402E,
        key: (0xFFFBEA, 0xF5E6B8, 0x1F1F2B), well: 0xE8C440, wellDeep: 0xDDB52E,
        glass: (0xE4F4FA, 0xC6E6F2), ledOff: 0xD8C36A)

    static let plush = make(light: true, backdrop: "ThemePlushThumb", lettering: .soft,
        bg: 0xF5C7D0, panel: 0xFDE8ED, panelDark: 0xF8D6DE, frame: (0xFFFFFF, 0xE79AB0, 0xC86B88),
        text: 0x7A2E48, textShade: 0x63223A, textSide: 0x3F1424, onText: 0xFFFFFF,
        label: 0x94496A, labelDim: 0xB37C8F, accent: 0xD45C80, glow: 0xE88AA6, red: 0xE0485F,
        key: (0xFFF3F6, 0xF9DCE4, 0xDDA5B5), well: 0xEBB3C1, wellDeep: 0xE3A2B3,
        glass: (0xFFF6F8, 0xF8E0E7), ledOff: 0xEDB9C6)
}

extension SkinID {
    var palette: Palette {
        switch self {
        case .woodRadio, .snowyRadio: return .walnut
        case .plush: return .plush
        case .cyber: return .cyber
        case .brass: return .brass
        case .synthwave: return .synthwave
        case .jungle: return .jungle
        case .amp: return .amp
        case .minimal: return .minimal
        case .marshmallow: return .marshmallow
        case .zombie: return .zombie
        case .oil: return .oil
        case .cosmos: return .cosmos
        case .cartoon: return .cartoon
        }
    }
}

/// The blurred picture of the design behind every window.
struct ThemeBackdrop: View {
    let palette: Palette
    let image: String

    var body: some View {
        palette.wood
            .overlay {
                Image(image)
                    .resizable()
                    .scaledToFill()
                    .blur(radius: 26)
                    .opacity(0.85)
            }
            .overlay(palette.wood.opacity(palette.light ? 0.5 : 0.6))
            .overlay(RadialGradient(colors: [.clear, (palette.light ? Color.white : Color.black).opacity(0.35)],
                                    center: UnitPoint(x: 0.5, y: 0.42), startRadius: 160, endRadius: 620))
            .clipped()
    }
}

/// The fill of a panel: walnut grain, or a soft gradient in the design's colours.
struct ThemedPanelFill: View {
    var seed: UInt64 = 13

    var body: some View {
        let p = Palette.current
        if p.grain {
            WalnutGrain(base: [Walnut.panelWood, Walnut.woodDark], seed: seed)
        } else {
            LinearGradient(colors: [p.panelWood.opacity(p.light ? 0.92 : 0.9), p.woodDark.opacity(p.light ? 0.95 : 0.94)],
                           startPoint: .top, endPoint: .bottom)
        }
    }
}
