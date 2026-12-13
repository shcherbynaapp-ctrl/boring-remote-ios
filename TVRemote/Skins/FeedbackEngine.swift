import AVFoundation
import UIKit

/// Click sounds and vibration for physical-style controls.
/// Sounds are synthesized in code (no recorded or third-party audio), preloaded,
/// and played in the .ambient audio category: they follow the silent switch and
/// never stop the user's music. Sound and vibration are switched off separately
/// in Settings ("clickSound" and "haptics").
final class FeedbackEngine {
    static let shared = FeedbackEngine()

    enum Event: CaseIterable {
        case button   // mechanical button pressed in
        case release  // the button springs back up
        case detent   // one step of a rotary knob
        case stop     // knob hit its end (volume 0 or max)
        case toggle   // power lever flipped
        case boing    // a spring flies out of the volume knob
        case spark    // the power lever sparks
    }

    static let soundKey = "clickSound"
    private var soundOn: Bool { UserDefaults.standard.object(forKey: Self.soundKey) as? Bool ?? true }
    private var hapticsOn: Bool { UserDefaults.standard.object(forKey: "haptics") as? Bool ?? true }

    private var players: [Event: [AVAudioPlayer]] = [:]
    private var nextPlayer: [Event: Int] = [:]
    private let rigid = UIImpactFeedbackGenerator(style: .rigid)
    private let heavy = UIImpactFeedbackGenerator(style: .heavy)
    private let selection = UISelectionFeedbackGenerator()

    private init() {
        try? AVAudioSession.sharedInstance().setCategory(.ambient, options: [.mixWithOthers])
        for event in Event.allCases {
            let data = Self.clickSound(for: event)
            players[event] = (0..<4).compactMap { _ in
                let player = try? AVAudioPlayer(data: data)
                player?.volume = 0.45
                player?.prepareToPlay()
                return player
            }
        }
    }

    /// Wakes up the haptic engine so the first click is not late.
    func prepare() {
        rigid.prepare()
        selection.prepare()
    }

    func play(_ event: Event) {
        if hapticsOn {
            switch event {
            case .button: rigid.impactOccurred(intensity: 0.85)
            case .release: rigid.impactOccurred(intensity: 0.35)
            case .detent: selection.selectionChanged()
            case .stop: heavy.impactOccurred(intensity: 1)
            case .toggle: heavy.impactOccurred(intensity: 0.9)
            case .boing: heavy.impactOccurred(intensity: 1)
            case .spark: rigid.impactOccurred(intensity: 0.5)
            }
        }
        // Only the press makes a sound: the button coming back up is felt, not heard.
        guard soundOn, event != .release, let list = players[event], !list.isEmpty else { return }
        let index = (nextPlayer[event] ?? 0) % list.count
        nextPlayer[event] = index + 1
        let player = list[index]
        player.currentTime = 0
        player.play()
    }

    // MARK: Sound synthesis

    /// A short click: a decaying tone mixed with a burst of noise, as 16-bit mono WAV.
    private static func clickSound(for event: Event) -> Data {
        let duration: Double, frequency: Double, noise: Double
        var sweep = 0.0, wobble = 0.0
        switch event {
        case .boing: duration = 0.45; frequency = 180; noise = 0.05; sweep = 260; wobble = 0.35
        case .spark: duration = 0.12; frequency = 4200; noise = 0.9
        // A plain, soft "tick": almost a pure short tone, very little noise.
        case .button: duration = 0.028; frequency = 1250; noise = 0.06
        case .release: duration = 0.012; frequency = 1600; noise = 0.04
        case .detent: duration = 0.012; frequency = 2100; noise = 0.05
        case .stop: duration = 0.05; frequency = 520; noise = 0.45
        case .toggle: duration = 0.07; frequency = 850; noise = 0.75
        }
        let rate = 44_100.0
        let count = Int(rate * duration)
        var samples = [Int16](repeating: 0, count: count)
        var seed: UInt32 = 0x2545F491
        for i in 0..<count {
            let t = Double(i) / rate
            // A soft 2 ms attack so the tick has no hard pop at the start.
            let envelope = exp(-t / duration * 5) * min(1, t / 0.002)
            seed = seed &* 1_664_525 &+ 1_013_904_223
            let random = Double(seed >> 8) / Double(1 << 24) * 2 - 1
            // "Boing": the pitch slides up and wobbles like a released spring.
            let pitch = frequency + sweep * t / duration
            let phase = 2 * Double.pi * pitch * t + wobble * sin(2 * Double.pi * 18 * t) * 8
            let value = (sin(phase) * (1 - noise) + random * noise) * envelope
            samples[i] = Int16(max(-1, min(1, value)) * 0.8 * Double(Int16.max))
        }
        var data = Data()
        func append32(_ v: UInt32) { withUnsafeBytes(of: v.littleEndian) { data.append(contentsOf: $0) } }
        func append16(_ v: UInt16) { withUnsafeBytes(of: v.littleEndian) { data.append(contentsOf: $0) } }
        data.append(contentsOf: Array("RIFF".utf8)); append32(UInt32(36 + count * 2))
        data.append(contentsOf: Array("WAVE".utf8))
        data.append(contentsOf: Array("fmt ".utf8)); append32(16); append16(1); append16(1)
        append32(44_100); append32(88_200); append16(2); append16(16)
        data.append(contentsOf: Array("data".utf8)); append32(UInt32(count * 2))
        for s in samples { append16(UInt16(bitPattern: s)) }
        return data
    }
}
