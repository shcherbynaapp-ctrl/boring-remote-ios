import SwiftUI
import StoreKit

struct RootView: View {
    @EnvironmentObject var model: AppModel
    @AppStorage("onboardingDone") private var onboardingDone = false
    @AppStorage("keepAwake") private var keepAwake = true
    @AppStorage("volumeButtons") private var volumeButtons = true
    @AppStorage(SkinStore.key) private var skin = SkinStore.defaultSkin.rawValue
    @State private var showReview = false
    @Environment(\.requestReview) private var requestReview
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        ZStack {
            WalnutBackground().id(skin)

            Group {
                if let theme = PhotoTheme.of(SkinID(rawValue: skin) ?? SkinStore.defaultSkin) {
                    PhotoRemoteView(theme: theme)
                } else if SkinID(rawValue: skin) == .plush {
                    PlushRemoteView()
                } else {
                    WalnutRemoteView(snowy: SkinID(rawValue: skin) == .snowyRadio)
                        .padding(.horizontal, 10)
                        .padding(.top, 4)
                        .padding(.bottom, 4)
                }
            }
                .id(skin)
                .transition(.asymmetric(insertion: .scale(scale: 0.94).combined(with: .opacity), removal: .opacity))
                .saturation(model.isConnected ? 1 : 0.6)
                .blur(radius: model.isConnected ? 0 : 3)
                .allowsHitTesting(model.isConnected)
                .animation(.easeInOut(duration: 0.3), value: model.isConnected)

            if !model.isConnected {
                ConnectionOverlay()
                    .id(skin)
                    .padding(.horizontal, 20)
                    .transition(.scale(scale: 0.9).combined(with: .opacity))
            }

            if showReview {
                ReviewPromptView(
                    onRate: {
                        ReviewPolicy.rated()
                        AppAnalytics.log("review_prompt_rate")
                        withAnimation(.easeOut(duration: 0.25)) { showReview = false }
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { requestReview() }
                    },
                    onLater: {
                        ReviewPolicy.postpone()
                        AppAnalytics.log("review_prompt_later")
                        withAnimation(.easeOut(duration: 0.25)) { showReview = false }
                    }
                )
                .transition(.opacity)
                .zIndex(9)
            }

            if !onboardingDone {
                OnboardingView(skin: $skin) {
                    withAnimation(.spring(response: 0.6, dampingFraction: 0.85)) { onboardingDone = true }
                    if model.current == nil { model.showDevices = true }
                }
                .transition(.asymmetric(insertion: .opacity, removal: .scale(scale: 1.1).combined(with: .opacity)))
                .zIndex(10)
            }
        }
        .animation(.spring(response: 0.5, dampingFraction: 0.8), value: skin)
        .background {
            if volumeButtons { SystemVolumeHost().frame(width: 1, height: 1) }
        }
        .animation(.spring(response: 0.45, dampingFraction: 0.8), value: model.connection)
        .sheet(isPresented: $model.showSettings) {
            SettingsView()
                .environmentObject(model)
                .presentationDragIndicator(.visible)
                .presentationCornerRadius(32)
        }
        .sheet(item: $model.panel) { panel in
            PanelSheet(panel: panel)
                .environmentObject(model)
                .presentationDragIndicator(.visible)
                .presentationCornerRadius(32)
        }
        .onAppear {
            if ScreenshotMode.scene == "review" { showReview = true }
            UIApplication.shared.isIdleTimerDisabled = keepAwake
            updateVolumeButtons()
        }
        .onChange(of: keepAwake) { UIApplication.shared.isIdleTimerDisabled = $0 }
        .onChange(of: volumeActive) { _ in updateVolumeButtons() }
        .sheet(isPresented: Binding(get: { model.showDevices && onboardingDone },
                                    set: { model.showDevices = $0 })) {
            DevicesView().environmentObject(model)
        }
        .fullScreenCover(isPresented: $model.showPairing) {
            PairingView().environmentObject(model)
        }
        .onAppear { model.reconnectIfNeeded() }
        .onChange(of: model.sessionPresses) { presses in
            // Ask for a rating once the remote has really been used in this session.
            guard presses == ReviewPolicy.pressesBeforePrompt, onboardingDone, !showReview,
                  !ScreenshotMode.isOn, ReviewPolicy.shouldPrompt else { return }
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                guard model.isConnected, !model.showDevices, !model.showPairing, !model.showSettings, model.panel == nil else { return }
                ReviewPolicy.markShown()
                AppAnalytics.log("review_prompt_shown")
                withAnimation { showReview = true }
            }
        }
    }

    private var volumeActive: Bool {
        volumeButtons && model.isConnected && scenePhase == .active && !ScreenshotMode.isOn
    }

    private func updateVolumeButtons() {
        let hardware = HardwareVolume.shared
        hardware.onUp = { [weak m = model] in m?.press(.volumeUp) }
        hardware.onDown = { [weak m = model] in m?.press(.volumeDown) }
        if volumeActive {
            // Give the hidden volume view a moment to appear first.
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                if volumeActive { hardware.start() }
            }
        } else {
            hardware.stop()
        }
    }
}

/// A panel opened from the remote's slide switches or the Design key.
struct PanelSheet: View {
    let panel: RemotePanel
    @EnvironmentObject var model: AppModel
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        if panel == .design {
            DesignPickerView()
        } else {
            ZStack {
                WalnutBackground()
                VStack(spacing: 0) {
                    SheetHeader(title: panel.title, subtitle: model.current?.name) { dismiss() }
                    switch panel {
                    case .touchpad:
                        TouchpadTabView().padding(.horizontal, 14).padding(.bottom, 10)
                    case .apps:
                        MoreTabView(section: .apps)
                    default:
                        MoreTabView(section: .keyboard)
                    }
                }
            }
            .preferredColorScheme(Palette.current.scheme)
        }
    }
}

struct ConnectionOverlay: View {
    @EnvironmentObject var model: AppModel

    var body: some View {
        VStack(spacing: 16) {
            // While we look for the TV the boy pokes it with a stick; if it can't be found he sits down sadly.
            Group {
                if isBusy {
                    PokeTVScene().frame(width: 210, height: 119)
                } else {
                    SadBoyScene().frame(width: 190, height: 112)
                }
            }
            .transition(.opacity)
            Text(title)
                .font(WFont.title(24))
                .foregroundStyle(Walnut.cream)
                .multilineTextAlignment(.center)
            Text(subtitle)
                .font(.system(size: 15))
                .foregroundStyle(Walnut.label)
                .multilineTextAlignment(.center)
            if let joke {
                Text(joke)
                    .font(WFont.note(15))
                    .foregroundStyle(Walnut.amber)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if !isBusy {
                HStack(spacing: 10) {
                    Button(L("Повторить")) { model.connect() }
                        .buttonStyle(KeyCapStyle(finish: .dark, height: 40))
                    Button(L("Выбрать ТВ")) { model.showDevices = true }
                        .buttonStyle(KeyCapStyle(finish: .cream, height: 40))
                }
                .font(WFont.label(15))
                if model.current != nil {
                    Button(L("Сопрячь заново")) { model.startPairing() }
                        .font(WFont.label(13))
                        .tracking(1)
                        .foregroundStyle(Walnut.brassLight)
                }
            }
        }
        .padding(24)
        .frame(maxWidth: 340)
        .background(BrassFrame(cornerRadius: 24))
        .shadow(color: .black.opacity(0.6), radius: 24, y: 10)
    }

    private var isBusy: Bool {
        model.connection == .connecting || model.connection == .pairing
    }

    private var joke: String? {
        switch model.connection {
        case .connecting: return L("Тычу палкой в телевизор…")
        case .failed: return L("Может, телевизор спит? Проверьте Wi-Fi.")
        default: return nil
        }
    }

    private var title: String {
        switch model.connection {
        case .connecting, .pairing: return L("Подключаюсь")
        case .failed: return L("Нет связи с ТВ")
        default: return model.current == nil ? L("Телевизор не выбран") : L("Не подключено")
        }
    }

    private var subtitle: String {
        switch model.connection {
        case .connecting, .pairing: return model.current?.name ?? ""
        case .failed(let message): return message
        default: return L("Телефон и телевизор должны быть в одной Wi-Fi сети")
        }
    }
}
