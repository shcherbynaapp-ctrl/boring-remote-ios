import SwiftUI

// The drawn themes: one full-screen picture of a remote per theme (drawn by the developer
// for this app), with every control marked out as a fraction of the picture. The marks were
// measured on the pictures themselves: circles and capsules were fitted to the edges of the
// drawn keys, so the hit areas and the pressed-in pieces sit exactly on the drawing.

/// A circle in picture fractions: centre x of width, centre y of height, radius of width.
struct PhotoCircle {
    let x: CGFloat
    let y: CGFloat
    let r: CGFloat
}

/// A rectangle in picture fractions.
struct PhotoBox {
    let x0: CGFloat
    let y0: CGFloat
    let x1: CGFloat
    let y1: CGFloat
}

struct PhotoLayout {
    /// The glass of the display, where the live text goes.
    let screen: PhotoBox
    /// Power, mute, home, input, design.
    let top: [PhotoCircle]
    let back: PhotoCircle
    let menu: PhotoCircle
    /// The turning cap of the volume knob.
    let knob: PhotoCircle
    let channel: PhotoBox
    let dpad: PhotoCircle
    let ok: PhotoCircle
    /// Touchpad, keyboard, apps, settings.
    let bottom: [PhotoBox]

    /// The part of the picture that must stay on screen: from the display to the bottom keys.
    var content: PhotoBox {
        PhotoBox(x0: 0.08, y0: screen.y0 - 0.012, x1: 0.92, y1: (bottom.map(\.y1).max() ?? 0.89) + 0.01)
    }
}

/// How the live text on the drawn display looks.
struct DisplayStyle {
    enum Face { case mono, serif, condensed, rounded }
    let ink: Color
    let dim: Color
    /// Glowing letters (lit displays) or printed ink (paper, LCD).
    let glow: Bool
    let face: Face

    func font(_ size: CGFloat) -> Font {
        switch face {
        case .mono: return .system(size: size, weight: .bold, design: .monospaced)
        case .serif: return .custom("PlayfairDisplay-Bold", size: size)
        case .condensed: return .custom("Oswald-SemiBold", size: size)
        case .rounded: return .system(size: size, weight: .heavy, design: .rounded)
        }
    }
}

struct PhotoTheme {
    /// Size of every picture in pixels.
    static let size = CGSize(width: 1344, height: 2910)

    let skin: SkinID
    let image: String
    let thumbnail: String
    let display: DisplayStyle
    let layout: PhotoLayout

    static func of(_ skin: SkinID) -> PhotoTheme? { all.first { $0.skin == skin } }

    static let all: [PhotoTheme] = [
        PhotoTheme(skin: .cyber, image: "ThemeCyber", thumbnail: "ThemeCyberThumb",
                   display: DisplayStyle(ink: Color(hex: 0xFF6AD5), dim: Color(hex: 0xB86BA8), glow: true, face: .mono),
                   layout: PhotoLayout(
                       screen: .init(x0: 0.1302, y0: 0.0843, x1: 0.8579, y1: 0.2349),
                       top: [.init(x: 0.1784, y: 0.3102, r: 0.0705),
                         .init(x: 0.3399, y: 0.3102, r: 0.0705),
                         .init(x: 0.4999, y: 0.3102, r: 0.0705),
                         .init(x: 0.6604, y: 0.3102, r: 0.0705),
                         .init(x: 0.8209, y: 0.3104, r: 0.0708)],
                       back: .init(x: 0.1850, y: 0.4205, r: 0.0726),
                       menu: .init(x: 0.1891, y: 0.5113, r: 0.0737),
                       knob: .init(x: 0.4924, y: 0.4587, r: 0.0993),
                       channel: .init(x0: 0.7384, y0: 0.3859, x1: 0.8687, y1: 0.5422),
                       dpad: .init(x: 0.5000, y: 0.6951, r: 0.2381),
                       ok: .init(x: 0.4985, y: 0.6935, r: 0.0990),
                       bottom: [.init(x0: 0.1145, y0: 0.8420, x1: 0.2795, y1: 0.8880),
                          .init(x0: 0.3145, y0: 0.8420, x1: 0.4795, y1: 0.8880),
                          .init(x0: 0.5155, y0: 0.8420, x1: 0.6805, y1: 0.8880),
                          .init(x0: 0.7155, y0: 0.8420, x1: 0.8805, y1: 0.8880)])),
        PhotoTheme(skin: .brass, image: "ThemeBrass", thumbnail: "ThemeBrassThumb",
                   display: DisplayStyle(ink: Color(hex: 0x3E2A14), dim: Color(hex: 0x7A6142), glow: false, face: .serif),
                   layout: PhotoLayout(
                       screen: .init(x0: 0.1600, y0: 0.0814, x1: 0.8683, y1: 0.2326),
                       top: [.init(x: 0.1787, y: 0.3095, r: 0.0671),
                         .init(x: 0.3391, y: 0.3093, r: 0.0630),
                         .init(x: 0.4999, y: 0.3092, r: 0.0634),
                         .init(x: 0.6607, y: 0.3090, r: 0.0630),
                         .init(x: 0.8224, y: 0.3092, r: 0.0630)],
                       back: .init(x: 0.1891, y: 0.4193, r: 0.0670),
                       menu: .init(x: 0.1895, y: 0.5129, r: 0.0670),
                       knob: .init(x: 0.4991, y: 0.4639, r: 0.1150),
                       channel: .init(x0: 0.7455, y0: 0.3887, x1: 0.8735, y1: 0.5436),
                       dpad: .init(x: 0.4996, y: 0.6939, r: 0.2269),
                       ok: .init(x: 0.4996, y: 0.6942, r: 0.0781),
                       bottom: [.init(x0: 0.1112, y0: 0.8371, x1: 0.2801, y1: 0.8852),
                          .init(x0: 0.3114, y0: 0.8371, x1: 0.4803, y1: 0.8852),
                          .init(x0: 0.5100, y0: 0.8371, x1: 0.6789, y1: 0.8852),
                          .init(x0: 0.7094, y0: 0.8371, x1: 0.8783, y1: 0.8852)])),
        PhotoTheme(skin: .synthwave, image: "ThemeSynthwave", thumbnail: "ThemeSynthwaveThumb",
                   display: DisplayStyle(ink: Color(hex: 0xFF7AD9), dim: Color(hex: 0x4FE3FF), glow: true, face: .condensed),
                   layout: PhotoLayout(
                       screen: .init(x0: 0.1481, y0: 0.0838, x1: 0.8512, y1: 0.2265),
                       top: [.init(x: 0.1773, y: 0.3093, r: 0.0734),
                         .init(x: 0.3391, y: 0.3095, r: 0.0734),
                         .init(x: 0.4999, y: 0.3104, r: 0.0675),
                         .init(x: 0.6574, y: 0.3099, r: 0.0705),
                         .init(x: 0.8227, y: 0.3097, r: 0.0627)],
                       back: .init(x: 0.1887, y: 0.4204, r: 0.0730),
                       menu: .init(x: 0.1891, y: 0.5132, r: 0.0726),
                       knob: .init(x: 0.4995, y: 0.4642, r: 0.1079),
                       channel: .init(x0: 0.7399, y0: 0.3820, x1: 0.8806, y1: 0.5483),
                       dpad: .init(x: 0.4974, y: 0.6951, r: 0.2336),
                       ok: .init(x: 0.5000, y: 0.6951, r: 0.0819),
                       bottom: [.init(x0: 0.1100, y0: 0.8371, x1: 0.2915, y1: 0.8928),
                          .init(x0: 0.3085, y0: 0.8371, x1: 0.4900, y1: 0.8928),
                          .init(x0: 0.5097, y0: 0.8371, x1: 0.6912, y1: 0.8928),
                          .init(x0: 0.7098, y0: 0.8371, x1: 0.8914, y1: 0.8928)])),
        PhotoTheme(skin: .jungle, image: "ThemeJungle", thumbnail: "ThemeJungleThumb",
                   display: DisplayStyle(ink: Color(hex: 0x34401C), dim: Color(hex: 0x6B6A42), glow: false, face: .serif),
                   layout: PhotoLayout(
                       screen: .init(x0: 0.1562, y0: 0.0959, x1: 0.8423, y1: 0.2388),
                       top: [.init(x: 0.1802, y: 0.3112, r: 0.0694),
                         .init(x: 0.3395, y: 0.3095, r: 0.0656),
                         .init(x: 0.4995, y: 0.3095, r: 0.0660),
                         .init(x: 0.6607, y: 0.3093, r: 0.0656),
                         .init(x: 0.8220, y: 0.3097, r: 0.0660)],
                       back: .init(x: 0.1887, y: 0.4199, r: 0.0696),
                       menu: .init(x: 0.1887, y: 0.5127, r: 0.0689),
                       knob: .init(x: 0.4987, y: 0.4646, r: 0.1146),
                       channel: .init(x0: 0.7462, y0: 0.3875, x1: 0.8735, y1: 0.5458),
                       dpad: .init(x: 0.4993, y: 0.6941, r: 0.2351),
                       ok: .init(x: 0.4993, y: 0.6946, r: 0.0774),
                       bottom: [.init(x0: 0.1077, y0: 0.8359, x1: 0.2703, y1: 0.8826),
                          .init(x0: 0.3224, y0: 0.8359, x1: 0.4849, y1: 0.8826),
                          .init(x0: 0.5136, y0: 0.8359, x1: 0.6762, y1: 0.8826),
                          .init(x0: 0.7089, y0: 0.8359, x1: 0.8715, y1: 0.8826)])),
        PhotoTheme(skin: .amp, image: "ThemeAmp", thumbnail: "ThemeAmpThumb",
                   display: DisplayStyle(ink: Color(hex: 0xFFB547), dim: Color(hex: 0xB07A33), glow: true, face: .mono),
                   layout: PhotoLayout(
                       screen: .init(x0: 0.1205, y0: 0.0811, x1: 0.8795, y1: 0.2241),
                       top: [.init(x: 0.1784, y: 0.3102, r: 0.0656),
                         .init(x: 0.3376, y: 0.3092, r: 0.0705),
                         .init(x: 0.4999, y: 0.3104, r: 0.0656),
                         .init(x: 0.6607, y: 0.3104, r: 0.0630),
                         .init(x: 0.8268, y: 0.3111, r: 0.0675)],
                       back: .init(x: 0.1891, y: 0.4205, r: 0.0707),
                       menu: .init(x: 0.1891, y: 0.5123, r: 0.0704),
                       knob: .init(x: 0.4995, y: 0.4648, r: 0.1146),
                       channel: .init(x0: 0.7351, y0: 0.3828, x1: 0.8854, y1: 0.5501),
                       dpad: .init(x: 0.4996, y: 0.6956, r: 0.2184),
                       ok: .init(x: 0.4996, y: 0.6949, r: 0.0945),
                       bottom: [.init(x0: 0.1085, y0: 0.8351, x1: 0.2915, y1: 0.8904),
                          .init(x0: 0.3018, y0: 0.8351, x1: 0.4848, y1: 0.8904),
                          .init(x0: 0.5082, y0: 0.8351, x1: 0.6912, y1: 0.8904),
                          .init(x0: 0.7083, y0: 0.8351, x1: 0.8914, y1: 0.8904)])),
        PhotoTheme(skin: .minimal, image: "ThemeMinimal", thumbnail: "ThemeMinimalThumb",
                   display: DisplayStyle(ink: Color(hex: 0xF5F5F7), dim: Color(hex: 0x8E8E93), glow: false, face: .rounded),
                   layout: PhotoLayout(
                       screen: .init(x0: 0.1250, y0: 0.0818, x1: 0.8743, y1: 0.2357),
                       top: [.init(x: 0.1769, y: 0.3097, r: 0.0679),
                         .init(x: 0.3384, y: 0.3097, r: 0.0679),
                         .init(x: 0.4999, y: 0.3097, r: 0.0679),
                         .init(x: 0.6619, y: 0.3097, r: 0.0679),
                         .init(x: 0.8231, y: 0.3097, r: 0.0649)],
                       back: .init(x: 0.1899, y: 0.4195, r: 0.0711),
                       menu: .init(x: 0.1899, y: 0.5134, r: 0.0711),
                       knob: .init(x: 0.4969, y: 0.4637, r: 0.1094),
                       channel: .init(x0: 0.7407, y0: 0.3880, x1: 0.8806, y1: 0.5464),
                       dpad: .init(x: 0.5007, y: 0.6944, r: 0.2373),
                       ok: .init(x: 0.5011, y: 0.6942, r: 0.0796),
                       bottom: [.init(x0: 0.1180, y0: 0.8420, x1: 0.2820, y1: 0.8860),
                          .init(x0: 0.3180, y0: 0.8420, x1: 0.4820, y1: 0.8860),
                          .init(x0: 0.5180, y0: 0.8420, x1: 0.6820, y1: 0.8860),
                          .init(x0: 0.7180, y0: 0.8420, x1: 0.8820, y1: 0.8860)])),
        PhotoTheme(skin: .marshmallow, image: "ThemeMarshmallow", thumbnail: "ThemeMarshmallowThumb",
                   display: DisplayStyle(ink: Color(hex: 0xC0587E), dim: Color(hex: 0xD892AB), glow: false, face: .rounded),
                   layout: PhotoLayout(
                       screen: .init(x0: 0.1510, y0: 0.0948, x1: 0.8475, y1: 0.2247),
                       top: [.init(x: 0.1773, y: 0.3095, r: 0.0694),
                         .init(x: 0.3384, y: 0.3093, r: 0.0690),
                         .init(x: 0.4999, y: 0.3095, r: 0.0694),
                         .init(x: 0.6619, y: 0.3095, r: 0.0694),
                         .init(x: 0.8227, y: 0.3095, r: 0.0694)],
                       back: .init(x: 0.1887, y: 0.4197, r: 0.0663),
                       menu: .init(x: 0.1887, y: 0.5125, r: 0.0663),
                       knob: .init(x: 0.4999, y: 0.4642, r: 0.1139),
                       channel: .init(x0: 0.7474, y0: 0.3882, x1: 0.8717, y1: 0.5431),
                       dpad: .init(x: 0.4996, y: 0.6944, r: 0.2329),
                       ok: .init(x: 0.4996, y: 0.6944, r: 0.0766),
                       bottom: [.init(x0: 0.1057, y0: 0.8375, x1: 0.2909, y1: 0.8918),
                          .init(x0: 0.3066, y0: 0.8375, x1: 0.4919, y1: 0.8918),
                          .init(x0: 0.5078, y0: 0.8375, x1: 0.6931, y1: 0.8918),
                          .init(x0: 0.7083, y0: 0.8375, x1: 0.8936, y1: 0.8918)])),
        PhotoTheme(skin: .zombie, image: "ThemeZombie", thumbnail: "ThemeZombieThumb",
                   display: DisplayStyle(ink: Color(hex: 0x1E2E14), dim: Color(hex: 0x4E5E3E), glow: false, face: .mono),
                   layout: PhotoLayout(
                       screen: .init(x0: 0.1496, y0: 0.0931, x1: 0.8490, y1: 0.2261),
                       top: [.init(x: 0.1780, y: 0.3119, r: 0.0708),
                         .init(x: 0.3432, y: 0.3109, r: 0.0697),
                         .init(x: 0.5036, y: 0.3107, r: 0.0697),
                         .init(x: 0.6604, y: 0.3092, r: 0.0660),
                         .init(x: 0.8246, y: 0.3112, r: 0.0697)],
                       back: .init(x: 0.1921, y: 0.4216, r: 0.0730),
                       menu: .init(x: 0.1925, y: 0.5144, r: 0.0719),
                       knob: .init(x: 0.4999, y: 0.4639, r: 0.1060),
                       channel: .init(x0: 0.7492, y0: 0.3877, x1: 0.8713, y1: 0.5446),
                       dpad: .init(x: 0.4996, y: 0.6944, r: 0.2366),
                       ok: .init(x: 0.5000, y: 0.6944, r: 0.0793),
                       bottom: [.init(x0: 0.1107, y0: 0.8369, x1: 0.2792, y1: 0.8850),
                          .init(x0: 0.3116, y0: 0.8369, x1: 0.4801, y1: 0.8850),
                          .init(x0: 0.5162, y0: 0.8369, x1: 0.6847, y1: 0.8850),
                          .init(x0: 0.7160, y0: 0.8369, x1: 0.8845, y1: 0.8850)])),
        PhotoTheme(skin: .oil, image: "ThemeOil", thumbnail: "ThemeOilThumb",
                   display: DisplayStyle(ink: Color(hex: 0x1F3A6B), dim: Color(hex: 0x5E6E8E), glow: false, face: .serif),
                   layout: PhotoLayout(
                       screen: .init(x0: 0.1272, y0: 0.0959, x1: 0.8423, y1: 0.2234),
                       top: [.init(x: 0.1776, y: 0.3095, r: 0.0716),
                         .init(x: 0.3387, y: 0.3095, r: 0.0641),
                         .init(x: 0.4991, y: 0.3092, r: 0.0649),
                         .init(x: 0.6615, y: 0.3093, r: 0.0645),
                         .init(x: 0.8213, y: 0.3092, r: 0.0638)],
                       back: .init(x: 0.1876, y: 0.4197, r: 0.0678),
                       menu: .init(x: 0.1891, y: 0.5125, r: 0.0674),
                       knob: .init(x: 0.4984, y: 0.4644, r: 0.1038),
                       channel: .init(x0: 0.7462, y0: 0.3882, x1: 0.8735, y1: 0.5379),
                       dpad: .init(x: 0.5000, y: 0.6953, r: 0.2318),
                       ok: .init(x: 0.4996, y: 0.6946, r: 0.0766),
                       bottom: [.init(x0: 0.1142, y0: 0.8393, x1: 0.2898, y1: 0.8966),
                          .init(x0: 0.3151, y0: 0.8393, x1: 0.4907, y1: 0.8966),
                          .init(x0: 0.5145, y0: 0.8393, x1: 0.6901, y1: 0.8966),
                          .init(x0: 0.7147, y0: 0.8393, x1: 0.8903, y1: 0.8966)])),
        PhotoTheme(skin: .cosmos, image: "ThemeCosmos", thumbnail: "ThemeCosmosThumb",
                   display: DisplayStyle(ink: Color(hex: 0x8CEBFF), dim: Color(hex: 0xB79CFF), glow: true, face: .rounded),
                   layout: PhotoLayout(
                       screen: .init(x0: 0.1287, y0: 0.0838, x1: 0.8624, y1: 0.2368),
                       top: [.init(x: 0.1784, y: 0.3097, r: 0.0645),
                         .init(x: 0.3391, y: 0.3095, r: 0.0645),
                         .init(x: 0.4999, y: 0.3095, r: 0.0649),
                         .init(x: 0.6611, y: 0.3097, r: 0.0649),
                         .init(x: 0.8220, y: 0.3097, r: 0.0645)],
                       back: .init(x: 0.1887, y: 0.4199, r: 0.0681),
                       menu: .init(x: 0.1887, y: 0.5129, r: 0.0681),
                       knob: .init(x: 0.5006, y: 0.4642, r: 0.0979),
                       channel: .init(x0: 0.7444, y0: 0.3882, x1: 0.8761, y1: 0.5448),
                       dpad: .init(x: 0.4993, y: 0.6949, r: 0.2470),
                       ok: .init(x: 0.5000, y: 0.6946, r: 0.0789),
                       bottom: [.init(x0: 0.1155, y0: 0.8420, x1: 0.2825, y1: 0.8820),
                          .init(x0: 0.3185, y0: 0.8420, x1: 0.4855, y1: 0.8820),
                          .init(x0: 0.5165, y0: 0.8420, x1: 0.6835, y1: 0.8820),
                          .init(x0: 0.7175, y0: 0.8420, x1: 0.8845, y1: 0.8820)])),
        PhotoTheme(skin: .cartoon, image: "ThemeCartoon", thumbnail: "ThemeCartoonThumb",
                   display: DisplayStyle(ink: Color(hex: 0x22304A), dim: Color(hex: 0x5A6A86), glow: false, face: .rounded),
                   layout: PhotoLayout(
                       screen: .init(x0: 0.1272, y0: 0.0828, x1: 0.8720, y1: 0.2357),
                       top: [.init(x: 0.1776, y: 0.3095, r: 0.0705),
                         .init(x: 0.3387, y: 0.3095, r: 0.0705),
                         .init(x: 0.4999, y: 0.3095, r: 0.0705),
                         .init(x: 0.6641, y: 0.3088, r: 0.0679),
                         .init(x: 0.8224, y: 0.3095, r: 0.0705)],
                       back: .init(x: 0.1880, y: 0.4197, r: 0.0670),
                       menu: .init(x: 0.1884, y: 0.5123, r: 0.0670),
                       knob: .init(x: 0.4999, y: 0.4641, r: 0.1064),
                       channel: .init(x0: 0.7451, y0: 0.3880, x1: 0.8747, y1: 0.5436),
                       dpad: .init(x: 0.4996, y: 0.6937, r: 0.2414),
                       ok: .init(x: 0.5000, y: 0.6937, r: 0.0778),
                       bottom: [.init(x0: 0.1133, y0: 0.8405, x1: 0.2863, y1: 0.8887),
                          .init(x0: 0.3138, y0: 0.8405, x1: 0.4868, y1: 0.8887),
                          .init(x0: 0.5140, y0: 0.8405, x1: 0.6869, y1: 0.8887),
                          .init(x0: 0.7145, y0: 0.8405, x1: 0.8875, y1: 0.8887)]))
    ]
}

extension Color {
    init(hex: UInt32, opacity: Double = 1) {
        self.init(.sRGB, red: Double((hex >> 16) & 0xFF) / 255, green: Double((hex >> 8) & 0xFF) / 255,
                  blue: Double(hex & 0xFF) / 255, opacity: opacity)
    }
}
