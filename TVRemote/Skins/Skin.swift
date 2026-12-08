import SwiftUI

/// A skin is the whole look and feel of the remote: materials, colours, button
/// shapes, click sounds and vibration patterns. New skins are added here and
/// drawn by their own view in RemoteTabView.
enum SkinID: String, CaseIterable, Identifiable {
    case woodRadio
    case neon
    case snowyRadio

    var id: String { rawValue }

    var title: String {
        switch self {
        case .woodRadio: return L("Деревянное радио")
        case .neon: return L("Неон")
        case .snowyRadio: return L("Зимнее радио")
        }
    }

    /// What the boredom meter in the header reads for this skin.
    var boredom: String {
        switch self {
        case .woodRadio: return L("Очень скучно")
        case .neon: return L("Невыносимо скучно")
        case .snowyRadio: return L("Скучно до слёз")
        }
    }

    /// Needle position of the boredom meter, 0...1.
    var meterLevel: Double {
        switch self {
        case .woodRadio: return 0.2
        case .neon: return 0.55
        case .snowyRadio: return 0.9
        }
    }

    /// The next skin when the boredom lever is pulled.
    var next: SkinID {
        let all = SkinID.allCases
        return all[(all.firstIndex(of: self)! + 1) % all.count]
    }
}

/// Remembers the chosen skin. Views read it with @AppStorage(SkinStore.key).
enum SkinStore {
    static let key = "skin"
    static let defaultSkin = SkinID.woodRadio

    static var current: SkinID {
        SkinID(rawValue: UserDefaults.standard.string(forKey: key) ?? "") ?? defaultSkin
    }
}

/// Colours and materials of the "Wooden radio" skin. Everything is drawn in code:
/// no third-party images or textures.
enum WoodSkin {
    static let grainDark = Color(red: 0.20, green: 0.11, blue: 0.06)
    static let grainLight = Color(red: 0.55, green: 0.33, blue: 0.18)
    static let brassLight = Color(red: 0.98, green: 0.88, blue: 0.58)
    static let brass = Color(red: 0.80, green: 0.62, blue: 0.30)
    static let brassDark = Color(red: 0.48, green: 0.33, blue: 0.11)
    static let cream = Color(red: 0.95, green: 0.90, blue: 0.79)
    static let creamShade = Color(red: 0.70, green: 0.61, blue: 0.45)
    static let ink = Color(red: 0.17, green: 0.09, blue: 0.05)
    static let lamp = Color(red: 1.0, green: 0.80, blue: 0.45)
    static let lampDim = Color(red: 0.88, green: 0.52, blue: 0.18)
    static let needle = Color(red: 0.78, green: 0.16, blue: 0.09)
    static let engraving = Color(red: 0.96, green: 0.88, blue: 0.72)
    static let snow = Color(red: 0.97, green: 0.98, blue: 1.0)
    static let snowShade = Color(red: 0.78, green: 0.85, blue: 0.95)
}
