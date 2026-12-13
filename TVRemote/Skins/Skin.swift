import SwiftUI

/// A design is the whole look and feel of the remote: materials, colours, key
/// shapes, click sounds and vibration. New designs are added here and drawn by
/// their own view in RootView.
enum SkinID: String, CaseIterable, Identifiable {
    case woodRadio
    case snowyRadio
    case plush
    case cyber
    case brass
    case synthwave
    case jungle
    case amp
    case minimal
    case marshmallow
    case zombie
    case oil
    case cosmos
    case cartoon

    var id: String { rawValue }

    var title: String {
        switch self {
        case .woodRadio: return L("Орех")
        case .snowyRadio: return L("Зимний орех")
        case .plush: return L("Плюш")
        case .cyber: return L("Кибер")
        case .brass: return L("Ламповый")
        case .synthwave: return L("Синтвейв")
        case .jungle: return L("Джунгли")
        case .amp: return L("Рок-кофр")
        case .minimal: return L("Минимал")
        case .marshmallow: return L("Зефир")
        case .zombie: return L("Зомби")
        case .oil: return L("Масло")
        case .cosmos: return L("Космос")
        case .cartoon: return L("Мультик")
        }
    }

    /// How boring this design is, shown in Settings and in the design picker.
    var boredom: String {
        switch self {
        case .woodRadio: return L("Очень скучно")
        case .snowyRadio: return L("Скучно до слёз")
        case .plush: return L("Мягко и скучно")
        case .cyber: return L("Скучно в будущем")
        case .brass: return L("Скучно, как у дедушки")
        case .synthwave: return L("Скучно под пальмами")
        case .jungle: return L("Дико скучно")
        case .amp: return L("Громко и скучно")
        case .minimal: return L("Идеально скучно")
        case .marshmallow: return L("Мило и скучно")
        case .zombie: return L("Смертельно скучно")
        case .oil: return L("Скучно, как в музее")
        case .cosmos: return L("Скучно в невесомости")
        case .cartoon: return L("Скучно и смешно")
        }
    }

    /// The order of the design picker and the onboarding gallery: the drawn photo themes
    /// first, the walnut ones last.
    static let gallery: [SkinID] = [.cyber, .synthwave, .cosmos, .marshmallow, .cartoon, .jungle, .oil,
                                    .zombie, .amp, .minimal, .brass, .plush, .woodRadio, .snowyRadio]

    /// The small picture of the design for pickers and onboarding.
    var thumbnail: String {
        switch self {
        case .woodRadio: return "ThemeWalnutThumb"
        case .snowyRadio: return "ThemeWinterThumb"
        case .plush: return "ThemePlushThumb"
        default: return PhotoTheme.of(self)?.thumbnail ?? "ThemeWalnutThumb"
        }
    }
}

/// Remembers the chosen skin. Views read it with @AppStorage(SkinStore.key).
enum SkinStore {
    static let key = "skin"
    static let defaultSkin = SkinID.woodRadio

    static var current: SkinID {
        // The old "neon" skin is gone: fall back to walnut.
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
