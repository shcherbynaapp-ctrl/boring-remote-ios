import SwiftUI

struct PairingView: View {
    @EnvironmentObject var model: AppModel
    @State private var code = ScreenshotMode.scene == "pairing" ? "4F9" : ""
    @State private var shake: CGFloat = 0
    @State private var successScale: CGFloat = 0.2

    private let keys = ["0","1","2","3","4","5","6","7","8","9","A","B","C","D","E","F"]
    private let columns = Array(repeating: GridItem(.flexible(), spacing: 8), count: 6)

    var body: some View {
        ZStack {
            WalnutBackground()
            VStack(spacing: 14) {
                HStack {
                    EngravedLabel(text: L("Сопряжение с ТВ"), size: 13)
                    Spacer()
                    Button { model.cancelPairing() } label: {
                        Image(systemName: "xmark").font(.system(size: 14, weight: .heavy))
                    }
                    .buttonStyle(KeyCapStyle(finish: .dark, height: 34))
                    .frame(width: 48)
                    .accessibilityLabel(L("Закрыть"))
                }

                BrassPanel(cornerRadius: 18, screws: false, padding: 8) {
                    VFDGlass {
                        VStack(spacing: 12) {
                            VFDText(text: L("Введите код с экрана ТВ").uppercased(with: appLocale), size: 13)
                                .frame(maxWidth: .infinity)
                            if model.pairingStatus == .paired {
                                success
                            } else {
                                HStack(spacing: 6) {
                                    ForEach(0..<6, id: \.self) { i in
                                        CodeCell(char: char(at: i), active: i == code.count && canType)
                                    }
                                }
                                .modifier(ShakeEffect(amount: shake))
                                // The code is Latin hex shown left to right on the TV: keep the cells in that order everywhere.
                                .environment(\.layoutDirection, .leftToRight)
                            }
                            Text(subtitle)
                                .font(WFont.display(12))
                                .foregroundStyle(statusIsError ? Walnut.redLight : Walnut.amber)
                                .shadow(color: Walnut.amberGlow.opacity(0.6), radius: 3)
                                .multilineTextAlignment(.center)
                                .lineLimit(2)
                                .minimumScaleFactor(0.8)
                                .frame(maxWidth: .infinity)
                                .id(subtitle)
                                .transition(.opacity)
                        }
                        .frame(maxHeight: .infinity)
                    }
                }
                .frame(height: 178)

                BrassPanel(cornerRadius: 18, screws: false, padding: 12) {
                    LazyVGrid(columns: columns, spacing: 8) {
                        ForEach(keys, id: \.self) { k in
                            Button { type(k) } label: { Text(k).font(WFont.label(19)) }
                                .buttonStyle(KeyCapStyle(finish: .cream, height: 40))
                                .accessibilityLabel(k)
                        }
                        Button { if !code.isEmpty { code.removeLast() } } label: {
                            Image(systemName: "delete.backward.fill")
                        }
                        .buttonStyle(KeyCapStyle(finish: .dark, height: 40))
                        .accessibilityLabel(L("Стереть"))
                        Button { code = "" } label: {
                            Image(systemName: "xmark")
                        }
                        .buttonStyle(KeyCapStyle(finish: .dark, height: 40))
                        .accessibilityLabel(L("Очистить"))
                    }
                    .environment(\.layoutDirection, .leftToRight)
                    .disabled(!canType)
                    .opacity(canType ? 1 : 0.5)
                }
                .fixedSize(horizontal: false, vertical: true)

                if case .failed = model.pairingStatus {
                    Button(L("Попробовать снова")) {
                        code = ""
                        model.startPairing()
                    }
                    .buttonStyle(KeyCapStyle(finish: .cream, height: 46))
                }

                HStack(alignment: .bottom, spacing: 10) {
                    // The boy squints through binoculars at the code on the TV.
                    BinocularBoy().frame(width: 52, height: 84)
                        .environment(\.layoutDirection, .leftToRight)
                    Text(L("Код из 6 символов появится на телевизоре. Вводить его нужно только один раз."))
                        .font(WFont.note(15))
                        .foregroundStyle(Walnut.label)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 0)
            }
            .padding(.horizontal, 16)
            .padding(.top, 14)
        }
        .preferredColorScheme(Palette.current.scheme)
        .onChange(of: model.wrongAttempts) { _ in
            withAnimation(.linear(duration: 0.45)) { shake += 1 }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { code = "" }
        }
        .onChange(of: model.showPairing) { shown in if shown { code = "" } }
    }

    private var canType: Bool {
        model.pairingStatus == .waitingForCode || model.pairingStatus == .wrongCode
    }

    private var statusIsError: Bool {
        switch model.pairingStatus {
        case .failed, .wrongCode: return true
        default: return false
        }
    }

    private var subtitle: String {
        switch model.pairingStatus {
        case .connecting: return L("Связываюсь с телевизором…")
        case .waitingForCode: return L("Введите 6 символов, которые появились на экране телевизора")
        case .verifying: return L("Проверяю код…")
        case .wrongCode: return L("Код не подошёл. Проверьте символы и введите снова")
        case .paired: return L("Готово! Телефон запомнен телевизором")
        case .failed(let message): return message
        }
    }

    private func char(at i: Int) -> String {
        guard i < code.count else { return "" }
        return String(Array(code)[i])
    }

    private func type(_ k: String) {
        guard code.count < 6 else { return }
        Haptics.tap(enabled: model.hapticsOn)
        withAnimation(.spring(response: 0.25, dampingFraction: 0.6)) { code.append(k) }
        if code.count == 6 { model.submitPairing(code: code) }
    }

    private var success: some View {
        VStack(spacing: 6) {
            Image(systemName: "checkmark")
                .font(.system(size: 34, weight: .heavy))
                .foregroundStyle(Walnut.amber)
                .shadow(color: Walnut.amberGlow, radius: 10)
            VFDText(text: L("Готово").uppercased(with: appLocale), size: 18)
                .fixedSize()
        }
        .scaleEffect(successScale)
        .onAppear { withAnimation(.spring(response: 0.5, dampingFraction: 0.5)) { successScale = 1 } }
    }
}

/// One character of the code on the amber display; the empty one under the cursor blinks.
struct CodeCell: View {
    let char: String
    let active: Bool
    @State private var blink = false

    var body: some View {
        VStack(spacing: 4) {
            VFDText(text: char.isEmpty ? " " : char, size: 34)
                .frame(height: 40)
                .scaleEffect(char.isEmpty ? 0.6 : 1)
                .animation(.spring(response: 0.25, dampingFraction: 0.5), value: char)
            Rectangle()
                .fill(Walnut.amber.opacity(char.isEmpty ? (active ? (blink ? 1 : 0.25) : 0.35) : 0))
                .frame(height: 3)
                .shadow(color: Walnut.amberGlow, radius: active ? 4 : 0)
        }
        .frame(maxWidth: .infinity)
        .onAppear {
            withAnimation(.easeInOut(duration: 0.5).repeatForever()) { blink = true }
        }
    }
}

struct ShakeEffect: GeometryEffect {
    var amount: CGFloat
    var animatableData: CGFloat {
        get { amount }
        set { amount = newValue }
    }

    func effectValue(size: CGSize) -> ProjectionTransform {
        ProjectionTransform(CGAffineTransform(translationX: 10 * sin(amount * .pi * 6), y: 0))
    }
}

/// Just the boy with binoculars, for the pairing screen.
struct BinocularBoy: View {
    var body: some View {
        DoodleCanvas(designSize: CGSize(width: 76, height: 124)) { ctx, t in
            Doodle.drawBoy(ctx, at: CGPoint(x: -4 + 1.5 * sin(t * 1.3), y: 2),
                           pose: .binoculars(squint: 0.5 + 0.5 * sin(t * 2.2)))
        }
    }
}
