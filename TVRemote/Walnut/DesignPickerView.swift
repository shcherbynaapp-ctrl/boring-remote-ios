import SwiftUI

/// The gallery of designs. Every card is a real picture of that remote; a tap puts it on
/// at once, and the whole app (this window included) takes on its colours.
struct DesignPickerView: View {
    @Environment(\.dismiss) private var dismiss
    @AppStorage(SkinStore.key) private var skin = SkinStore.defaultSkin.rawValue
    @State private var appeared = false

    private let columns = [GridItem(.flexible(), spacing: 14), GridItem(.flexible(), spacing: 14)]

    var body: some View {
        ZStack {
            WalnutBackground().id(skin)
            VStack(spacing: 0) {
                SheetHeader(title: L("Дизайн"), subtitle: L("Выберите, как скучать")) { dismiss() }
                    .id(skin)
                ScrollView(showsIndicators: false) {
                    LazyVGrid(columns: columns, spacing: 20) {
                        ForEach(Array(SkinID.gallery.enumerated()), id: \.element) { index, design in
                            ThemeCard(design: design, selected: skin == design.rawValue, current: skin) { choose(design) }
                                .stagger(index, appeared)
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 6)
                    .padding(.bottom, 30)
                }
            }
        }
        .preferredColorScheme(Palette.current.scheme)
        .animation(.easeInOut(duration: 0.35), value: skin)
        .onAppear { appeared = true }
    }

    private func choose(_ design: SkinID) {
        guard skin != design.rawValue else { return }
        FeedbackEngine.shared.play(.toggle)
        AppAnalytics.log("theme_" + design.rawValue)
        withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) { skin = design.rawValue }
    }
}

/// One design in the gallery: the remote itself, its name in its own lettering and how boring it is.
struct ThemeCard: View {
    let design: SkinID
    let selected: Bool
    var compact = false
    /// The design in use now: the card's text follows its colours.
    var current = SkinStore.current.rawValue
    let action: () -> Void

    var body: some View {
        let own = design.palette
        let shape = RoundedRectangle(cornerRadius: compact ? 14 : 20, style: .continuous)
        Button(action: action) {
            VStack(spacing: compact ? 6 : 9) {
                Image(design.thumbnail)
                    .resizable()
                    .aspectRatio(PhotoTheme.size.width / PhotoTheme.size.height, contentMode: .fit)
                    .clipShape(shape)
                    .overlay(shape.strokeBorder(Color.white.opacity(0.18), lineWidth: 1))
                    .overlay(shape.strokeBorder(own.amber, lineWidth: selected ? 3.5 : 0))
                    .overlay(alignment: .topTrailing) {
                        if selected {
                            Image(systemName: "checkmark")
                                .font(.system(size: compact ? 11 : 14, weight: .black))
                                .foregroundStyle(own.light ? Color.white : own.ink)
                                .frame(width: compact ? 22 : 30, height: compact ? 22 : 30)
                                .background(Circle().fill(own.amber))
                                .shadow(color: own.amberGlow.opacity(0.8), radius: 6)
                                .padding(compact ? 6 : 9)
                                .transition(.scale.combined(with: .opacity))
                        }
                    }
                    .shadow(color: selected ? own.amberGlow.opacity(0.55) : .black.opacity(0.35),
                            radius: selected ? 14 : 8, y: selected ? 0 : 5)
                VStack(spacing: 1) {
                    Text(design.title)
                        .font(own.titleFont(compact ? 15 : 20))
                        .foregroundStyle(Walnut.cream)
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                    if !compact {
                        Text(design.boredom)
                            .font(WFont.note(13))
                            .foregroundStyle(Walnut.labelDim)
                            .lineLimit(1)
                            .minimumScaleFactor(0.6)
                    }
                }
            }
            .scaleEffect(selected ? 1 : 0.96)
            .contentShape(Rectangle())
        }
        .buttonStyle(SpringPressStyle())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(design.title)
        .accessibilityValue(design.boredom)
        .accessibilityAddTraits(selected ? [.isButton, .isSelected] : .isButton)
    }
}

extension Palette {
    /// Titles in this design's lettering.
    func titleFont(_ size: CGFloat) -> Font {
        switch lettering {
        case .classic: return .custom("PlayfairDisplay-Black", size: size)
        case .tech: return .custom("Oswald-SemiBold", size: size * 1.04)
        case .soft: return .system(size: size * 0.94, weight: .heavy, design: .rounded)
        }
    }
}
