import AVFoundation
import QuartzCore
import UIKit

/// Gentle, kid-friendly procedural sound synthesizer & haptic feedback engine.
/// Produces zero-dependency offline audio cues without external audio files.
@MainActor
final class SoundEffectsEngine {
    static let shared = SoundEffectsEngine()

    var isEnabled: Bool = true

    private let engine = AVAudioEngine()
    private let player = AVAudioPlayerNode()
    private let format: AVAudioFormat
    private var isEngineStarted = false
    private var lastCueTime: [String: TimeInterval] = [:]

    private let lightHaptic = UIImpactFeedbackGenerator(style: .light)
    private let mediumHaptic = UIImpactFeedbackGenerator(style: .medium)
    private let softHaptic = UIImpactFeedbackGenerator(style: .soft)
    private let rigidHaptic = UIImpactFeedbackGenerator(style: .rigid)
    private let notificationHaptic = UINotificationFeedbackGenerator()

    private init() {
        format = AVAudioFormat(standardFormatWithSampleRate: 44_100, channels: 1)!
        engine.attach(player)
        engine.connect(player, to: engine.mainMixerNode, format: format)
        engine.mainMixerNode.outputVolume = 0.45
        lightHaptic.prepare()
        mediumHaptic.prepare()
        softHaptic.prepare()
        notificationHaptic.prepare()
    }

    private func ensureStarted() {
        guard isEnabled else { return }
        if !isEngineStarted {
            do {
                try AVAudioSession.sharedInstance().setCategory(.ambient, options: [.mixWithOthers])
                try AVAudioSession.sharedInstance().setActive(true)
                try engine.start()
                player.play()
                isEngineStarted = true
            } catch {
                // Gracefully degrade to haptics only if simulator audio device is unavailable
                isEngineStarted = false
            }
        }
    }

    private func canTrigger(_ tag: String, cooldown: TimeInterval) -> Bool {
        let now = CACurrentMediaTime()
        if let prev = lastCueTime[tag], now - prev < cooldown {
            return false
        }
        lastCueTime[tag] = now
        return true
    }

    func playBubble() {
        guard canTrigger("bubble", cooldown: 0.14) else { return }
        lightHaptic.impactOccurred(intensity: 0.45)
        playTone(startFreq: 520, endFreq: 860, duration: 0.08, volume: 0.22, wave: .sine)
    }

    func playSuction() {
        guard canTrigger("suction", cooldown: 0.16) else { return }
        lightHaptic.impactOccurred(intensity: 0.35)
        playTone(startFreq: 380, endFreq: 210, duration: 0.11, volume: 0.20, wave: .softNoise)
    }

    func playScaler() {
        guard canTrigger("scaler", cooldown: 0.12) else { return }
        mediumHaptic.impactOccurred(intensity: 0.55)
        playTone(startFreq: 1120, endFreq: 1260, duration: 0.07, volume: 0.14, wave: .triangle)
    }

    func playGentleDrill() {
        guard canTrigger("drill", cooldown: 0.12) else { return }
        lightHaptic.impactOccurred(intensity: 0.5)
        playTone(startFreq: 640, endFreq: 720, duration: 0.08, volume: 0.15, wave: .triangle)
    }

    func playCuringDing() {
        guard canTrigger("cure", cooldown: 0.25) else { return }
        notificationHaptic.notificationOccurred(.success)
        playChord(frequencies: [880, 1108.7, 1318.5], duration: 0.32, volume: 0.25)
    }

    func playSparkle() {
        guard canTrigger("sparkle", cooldown: 0.20) else { return }
        lightHaptic.impactOccurred(intensity: 0.6)
        playChord(frequencies: [784, 1046.5], duration: 0.20, volume: 0.22)
    }

    func playGentleOops() {
        guard canTrigger("oops", cooldown: 0.45) else { return }
        notificationHaptic.notificationOccurred(.warning)
        playTone(startFreq: 330, endFreq: 260, duration: 0.18, volume: 0.20, wave: .sine)
    }

    func playVictory() {
        guard canTrigger("victory", cooldown: 0.8) else { return }
        notificationHaptic.notificationOccurred(.success)
        playChord(frequencies: [523.25, 659.25, 783.99, 1046.5], duration: 0.55, volume: 0.28)
    }

    func playWiggleTick(progress: Double) {
        guard canTrigger("wiggle", cooldown: 0.13) else { return }
        let intensity = CGFloat(min(1.0, max(0.35, 0.35 + progress * 0.6)))
        rigidHaptic.impactOccurred(intensity: intensity)
        let baseFreq = 390 + progress * 240
        playTone(startFreq: baseFreq, endFreq: baseFreq + 110, duration: 0.07, volume: 0.18, wave: .sine)
    }

    func playCuringPulse(charge: Double) {
        guard canTrigger("curingPulse", cooldown: 0.14) else { return }
        let intensity = CGFloat(min(0.95, 0.28 + charge * 0.62))
        softHaptic.impactOccurred(intensity: intensity)
        let freq = 660 + charge * 420
        playTone(startFreq: freq, endFreq: freq + 55, duration: 0.07, volume: 0.12, wave: .sine)
    }

    func playWaterSpray() {
        guard canTrigger("spray", cooldown: 0.13) else { return }
        softHaptic.impactOccurred(intensity: 0.42)
        playTone(startFreq: 740, endFreq: 980, duration: 0.08, volume: 0.16, wave: .softNoise)
    }

    private enum WaveShape {
        case sine
        case triangle
        case softNoise
    }

    private func playTone(
        startFreq: Double,
        endFreq: Double,
        duration: Double,
        volume: Float,
        wave: WaveShape
    ) {
        guard isEnabled else { return }
        ensureStarted()
        guard isEngineStarted else { return }

        let sampleRate = format.sampleRate
        let frameCount = AVAudioFrameCount(sampleRate * duration)
        guard let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frameCount),
              let samples = buffer.floatChannelData?[0] else { return }
        buffer.frameLength = frameCount

        var phase = 0.0
        for i in 0..<Int(frameCount) {
            let t = Double(i) / Double(frameCount)
            let freq = startFreq + (endFreq - startFreq) * t
            let env = Float(sin(Double.pi * min(1.0, t * 4.0) * 0.5) * pow(1.0 - t, 1.4))
            phase += 2.0 * Double.pi * freq / sampleRate

            let raw: Float
            switch wave {
            case .sine:
                raw = Float(sin(phase))
            case .triangle:
                let norm = (phase / (2.0 * Double.pi)).truncatingRemainder(dividingBy: 1.0)
                raw = Float(4.0 * abs(norm - 0.5) - 1.0) * 0.7
            case .softNoise:
                let tone = Float(sin(phase)) * 0.6
                let noise = Float.random(in: -0.35...0.35)
                raw = tone + noise
            }
            samples[i] = raw * env * volume
        }

        player.scheduleBuffer(buffer, completionHandler: nil)
    }

    private func playChord(frequencies: [Double], duration: Double, volume: Float) {
        guard isEnabled else { return }
        ensureStarted()
        guard isEngineStarted else { return }

        let sampleRate = format.sampleRate
        let frameCount = AVAudioFrameCount(sampleRate * duration)
        guard let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frameCount),
              let samples = buffer.floatChannelData?[0] else { return }
        buffer.frameLength = frameCount

        let scale = volume / Float(max(1, frequencies.count))
        for i in 0..<Int(frameCount) {
            let t = Double(i) / Double(frameCount)
            let env = Float(min(1.0, t * 25.0) * pow(1.0 - t, 1.6))
            var sum: Float = 0
            for (idx, f) in frequencies.enumerated() {
                let delay = Double(idx) * 0.045
                if t >= delay {
                    let localT = Double(i) / sampleRate - delay * duration
                    sum += Float(sin(2.0 * Double.pi * f * localT))
                }
            }
            samples[i] = sum * env * scale
        }

        player.scheduleBuffer(buffer, completionHandler: nil)
    }
}
