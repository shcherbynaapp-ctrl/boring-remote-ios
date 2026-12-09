import SwiftUI

/// Picks the design of the remote. Only walnut exists for now; the others are
/// shown as "coming soon" cards.
struct DesignPickerView: View {
    @Environment(\.dismiss) private var dismiss
    @AppStorage(SkinStore.key) private var skin = SkinStore.defaultSkin.rawValue
    @State private var appeared = false

    var body: some View {
        ZStack {
            WalnutBackground()
            VStack(spacing: 0) {
                SheetHeader(title: L("Дизайн"), subtitle: L("Выберите, как скучать")) { dismiss() }
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 14) {
                        ForEach(Array(SkinID.allCases.enumerated()), id: \.element) { index, design in
                            card(design).stagger(index, appeared)
                        }
                        SectionLabel(text: L("Скоро"))
                            .padding(.top, 6)
                            .padding(.leading, 8)
                        ForEach(Array(SkinID.comingSoon.enumerated()), id: \.offset) { index, name in
                            soon(name).stagger(index + SkinID.allCases.count, appeared)
                        }
                    }
                    .padding(.horizontal, 14)
                    .padding(.bottom, 30)
                }
            }
        }
        .preferredColorScheme(.dark)
        .onAppear { appeared = true }
    }

    private func card(_ design: SkinID) -> some View {
        let selected = skin == design.rawValue
        return Button {
            FeedbackEngine.shared.play(.toggle)
            withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) { skin = design.rawValue }
        } label: {
            HStack(spacing: 14) {
                Group {
                    if design == .plush {
                        Image("PlushRemote").resizable().scaledToFill()
                            .frame(width: 70, height: 90)
                            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                    } else {
                        DesignSwatch(snowy: design == .snowyRadio)
                    }
                }
                .frame(width: 70, height: 90)
                VStack(alignment: .leading, spacing: 4) {
                    Text(design.title)
                        .font(WFont.title(22))
                        .foregroundStyle(Walnut.cream)
                    Text(design.boredom)
                        .font(WFont.note(15))
                        .foregroundStyle(Walnut.labelDim)
                }
                Spacer(minLength: 6)
                VStack(spacing: 6) {
                    LED(color: Walnut.amber, on: selected, size: 11)
                    EngravedLabel(text: selected ? L("Выбрано") : L("Выбрать"), size: 10,
                                  color: selected ? Walnut.amber : Walnut.labelDim)
                }
                .frame(width: 70)
            }
            .padding(14)
            .background(BrassFrame(cornerRadius: 18))
            .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(Walnut.amber.opacity(selected ? 0.8 : 0), lineWidth: 2)
                .shadow(color: Walnut.amberGlow, radius: selected ? 8 : 0))
            .contentShape(Rectangle())
        }
        .buttonStyle(SpringPressStyle())
        .accessibilityAddTraits(selected ? .isSelected : [])
    }

    private func soon(_ name: String) -> some View {
        HStack(spacing: 14) {
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .fill(Walnut.wellDeep)
                .frame(width: 70, height: 56)
                .overlay(Image(systemName: "lock.fill").foregroundStyle(Walnut.labelDim.opacity(0.6)))
            Text(name)
                .font(WFont.titleBold(19))
                .foregroundStyle(Walnut.label.opacity(0.55))
            Spacer()
            Text(L("Скоро").uppercased(with: appLocale))
                .font(WFont.label(11))
                .tracking(1.5)
                .foregroundStyle(Walnut.redLight)
                .padding(.horizontal, 8)
                .padding(.vertical, 3)
                .overlay(RoundedRectangle(cornerRadius: 4).stroke(Walnut.redLight, lineWidth: 1.5))
                .rotationEffect(.degrees(-8))
        }
        .padding(12)
        .background(BrassFrame(cornerRadius: 18).opacity(0.6))
        .accessibilityElement(children: .combine)
    }
}

/// A tiny walnut remote for the design card.
private struct DesignSwatch: View {
    var snowy: Bool

    var body: some View {
        ZStack(alignment: .top) {
            WalnutGrain(base: [Walnut.woodLight, Walnut.woodDark], seed: 5)
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
            VStack(spacing: 6) {
                RoundedRectangle(cornerRadius: 3).fill(Color(red: 0.12, green: 0.04, blue: 0)).frame(height: 14)
                    .overlay(Capsule().fill(Walnut.amber).frame(width: 30, height: 3).shadow(color: Walnut.amberGlow, radius: 3))
                HStack(spacing: 4) {
                    RoundedRectangle(cornerRadius: 2).fill(Walnut.red).frame(width: 10, height: 7)
                    ForEach(0..<3, id: \.self) { _ in RoundedRectangle(cornerRadius: 2).fill(Walnut.cream).frame(width: 10, height: 7) }
                }
                Circle().fill(Walnut.brassGradient).frame(width: 30, height: 30)
                    .overlay(Circle().fill(Color(red: 0.25, green: 0.12, blue: 0.05)).padding(5))
            }
            .padding(8)
            if snowy {
                SnowCap().fill(WoodSkin.snow).frame(height: 10).offset(y: -3)
            }
        }
        .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).strokeBorder(Walnut.brassGradient, lineWidth: 2))
        .shadow(color: .black.opacity(0.5), radius: 4, y: 3)
        .accessibilityHidden(true)
    }
}
