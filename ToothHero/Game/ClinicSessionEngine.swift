import Foundation
import SwiftUI

struct ClinicParticle: Identifiable {
    let id = UUID()
    var x: CGFloat
    var y: CGFloat
    var vx: CGFloat
    var vy: CGFloat
    var size: CGFloat
    var color: Color
    var life: Double
    var maxLife: Double
    var kind: ParticleKind

    enum ParticleKind {
        case foam
        case waterMist
        case tartarChip
        case sparkle
        case blueGlow
        case pinkDye
    }
}

/// Core interactive pediatric dental simulation engine.
/// Enforces real clinical treatment order while keeping interactions forgiving, playful, and tactile.
@MainActor
final class ClinicSessionEngine: ObservableObject {
    let spec: DentalCaseSpec

    @Published var teeth: [ToothState]
    @Published var selectedTool: DentalTool
    @Published var mood: PatientMood = .calmOpen
    @Published var assistantTipKey: String = ""
    @Published var particles: [ClinicParticle] = []
    @Published var activePointer: CGPoint? = nil
    @Published var isPointerDown: Bool = false
    @Published var isCompleted: Bool = false
    @Published var earnedStars: Int = 3
    @Published var mistakeCount: Int = 0
    @Published var curingCharge: Double = 0.0
    @Published var highlightToothID: String? = nil
    @Published var lastCureFlashAt: TimeInterval = 0
    @Published var lastCureFlashPoint: CGPoint? = nil

    private var initialWorkUnits: Double = 1.0
    private var moodResetTask: Task<Void, Never>?
    private var lastFeedbackAt: TimeInterval = 0

    init(spec: DentalCaseSpec) {
        self.spec = spec
        let built = ClinicCatalog.buildTeeth(for: spec)
        self.teeth = built
        self.selectedTool = spec.tools.first ?? .electricBrush
        self.initialWorkUnits = max(1.0, Self.remainingWorkUnits(in: built, requiresDisclosing: spec.requiresDisclosing))
        self.assistantTipKey = recommendedTipKey()
    }

    var progress: Double {
        if isCompleted { return 1.0 }
        let rem = Self.remainingWorkUnits(in: teeth, requiresDisclosing: spec.requiresDisclosing)
        let ratio = 1.0 - (rem / initialWorkUnits)
        return max(0.0, min(0.99, ratio))
    }

    /// Computes the scientifically recommended next tool based on current mouth state.
    var recommendedTool: DentalTool? {
        if isCompleted { return nil }

        // 1. Disclosing dye first if case teaches plaque disclosure and undisclosed plaque exists
        if spec.requiresDisclosing && spec.tools.contains(.disclosingDye) {
            if teeth.contains(where: { $0.plaque > 0.15 && !$0.plaqueDisclosed }) {
                return .disclosingDye
            }
        }

        // 2. X-ray scan if hidden interproximal caries or unchecked retained baby teeth exist
        if spec.tools.contains(.xrayScanner) {
            if teeth.contains(where: {
                ($0.cavityStage == .hiddenInterproximal && !$0.xrayRevealed) ||
                ($0.isLooseRetained && !$0.isExtracted && !$0.xrayCheckedRoot)
            }) {
                return .xrayScanner
            }
        }

        // 3. Ultrasonic scaling for calcified tartar
        if spec.tools.contains(.ultrasonicScaler),
           teeth.contains(where: { $0.tartar > 0.08 }) {
            return .ultrasonicScaler
        }

        // 4. Brushing food debris and plaque
        if spec.tools.contains(.electricBrush),
           teeth.contains(where: { $0.foodDebris > 0.08 || $0.plaque > 0.08 }) {
            return .electricBrush
        }

        // 5. Suction foam
        if spec.tools.contains(.suctionTube),
           teeth.contains(where: { $0.foamAmount > 0.12 }) {
            return .suctionTube
        }

        // 6. Soothing gum rinse for gingivitis
        if spec.tools.contains(.soothingRinse),
           teeth.contains(where: { $0.gingivitis > 0.08 }) {
            return .soothingRinse
        }

        // 7. Retained loose baby teeth: topical numbing gel first, then gentle extraction
        if spec.tools.contains(.numbingGel),
           teeth.contains(where: { $0.isLooseRetained && !$0.isExtracted && !$0.numbingGelApplied }) {
            return .numbingGel
        }
        if spec.tools.contains(.gentleExtractor),
           teeth.contains(where: { $0.isLooseRetained && !$0.isExtracted && $0.numbingGelApplied }) {
            return .gentleExtractor
        }

        // 8. Caries removal -> Composite resin filling -> Blue curing light
        if spec.tools.contains(.gentleDrill),
           teeth.contains(where: { $0.cavityStage != .none && $0.xrayRevealed && $0.decayRemaining > 0.08 }) {
            return .gentleDrill
        }
        if spec.tools.contains(.resinFiller),
           teeth.contains(where: {
               ($0.needsFilling && $0.fillingProgress < 0.92) ||
               ($0.needsSealant && $0.sealantProgress < 0.92)
           }) {
            return .resinFiller
        }
        if spec.tools.contains(.curingLight),
           teeth.contains(where: {
               ($0.needsFilling && $0.fillingProgress >= 0.92 && !$0.fillingCured) ||
               ($0.needsSealant && $0.sealantProgress >= 0.92 && !$0.sealantCured)
           }) {
            return .curingLight
        }

        // 9. Preventive fluoride varnish at the end
        if spec.tools.contains(.fluorideBrush),
           teeth.contains(where: { $0.needsFluoride && $0.fluorideProgress < 0.92 }) {
            return .fluorideBrush
        }

        return spec.tools.first
    }

    func recommendedTipKey() -> String {
        guard let tool = recommendedTool else { return "tip.all_done" }
        switch tool {
        case .disclosingDye: return "tip.use_disclosing"
        case .xrayScanner: return "tip.use_xray"
        case .ultrasonicScaler: return "tip.use_scaler"
        case .electricBrush: return "tip.use_brush"
        case .suctionTube: return "tip.use_suction"
        case .soothingRinse: return "tip.use_rinse"
        case .numbingGel: return "tip.use_numbing"
        case .gentleExtractor: return "tip.use_extractor"
        case .gentleDrill: return "tip.use_drill"
        case .resinFiller:
            if teeth.contains(where: { $0.needsSealant && $0.sealantProgress < 0.92 }) {
                return "tip.use_sealant"
            }
            return "tip.use_resin"
        case .curingLight: return "tip.use_curing"
        case .fluorideBrush: return "tip.use_fluoride"
        }
    }

    func selectTool(_ tool: DentalTool) {
        selectedTool = tool
        curingCharge = 0
        SoundEffectsEngine.shared.playBubble()
    }

    /// Applies the currently selected dental tool at the given canvas point and tooth index.
    func applyTool(toToothIndex idx: Int, at point: CGPoint, deltaTime dt: Double) {
        guard !isCompleted, teeth.indices.contains(idx) else { return }
        highlightToothID = teeth[idx].id

        var tooth = teeth[idx]
        let step = min(0.18, max(0.03, dt * 1.25))
        var didUsefulWork = false

        switch selectedTool {
        case .disclosingDye:
            if tooth.plaque > 0.10 && !tooth.plaqueDisclosed {
                tooth.plaqueDisclosed = true
                didUsefulWork = true
                spawnParticles(at: point, count: 4, kind: .pinkDye)
                SoundEffectsEngine.shared.playBubble()
                setMood(.tickled)
            }

        case .xrayScanner:
            if tooth.cavityStage == .hiddenInterproximal && !tooth.xrayRevealed {
                tooth.xrayRevealed = true
                didUsefulWork = true
                spawnParticles(at: point, count: 6, kind: .blueGlow)
                SoundEffectsEngine.shared.playSparkle()
                assistantTipKey = "tip.xray_found_cavity"
                setMood(.curious)
            } else if tooth.isLooseRetained && !tooth.xrayCheckedRoot {
                tooth.xrayCheckedRoot = true
                didUsefulWork = true
                spawnParticles(at: point, count: 6, kind: .blueGlow)
                SoundEffectsEngine.shared.playSparkle()
                assistantTipKey = "tip.xray_found_permanent"
                setMood(.curious)
            }

        case .electricBrush:
            if tooth.tartar > 0.15 && tooth.plaque <= 0.10 && tooth.foodDebris <= 0.10 {
                registerGentleCorrection("tip.warn_tartar_too_hard")
            } else if tooth.foodDebris > 0.05 || tooth.plaque > 0.05 {
                tooth.foodDebris = max(0, tooth.foodDebris - step * 1.9)
                tooth.plaque = max(0, tooth.plaque - step * 1.6)
                tooth.foamAmount = min(1.0, tooth.foamAmount + step * 1.4)
                didUsefulWork = true
                spawnParticles(at: point, count: 3, kind: .foam)
                SoundEffectsEngine.shared.playBubble()
                setMood(.tickled)
            }

        case .suctionTube:
            if tooth.foamAmount > 0.04 {
                tooth.foamAmount = max(0, tooth.foamAmount - step * 2.6)
                didUsefulWork = true
                spawnParticles(at: point, count: 3, kind: .waterMist)
                SoundEffectsEngine.shared.playSuction()
                setMood(.calmOpen)
            }

        case .ultrasonicScaler:
            if tooth.tartar > 0.05 {
                tooth.tartar = max(0, tooth.tartar - step * 1.55)
                didUsefulWork = true
                spawnParticles(at: point, count: 3, kind: .tartarChip)
                spawnParticles(at: point, count: 2, kind: .waterMist)
                SoundEffectsEngine.shared.playScaler()
                setMood(.calmOpen)
            }

        case .soothingRinse:
            if tooth.gingivitis > 0.05 {
                if tooth.tartar > 0.15 || tooth.plaque > 0.15 {
                    registerGentleCorrection("tip.warn_clean_before_rinse")
                } else {
                    tooth.gingivitis = max(0, tooth.gingivitis - step * 1.8)
                    didUsefulWork = true
                    spawnParticles(at: point, count: 4, kind: .waterMist)
                    SoundEffectsEngine.shared.playWaterSpray()
                    setMood(.sparkling)
                }
            }

        case .numbingGel:
            if tooth.isLooseRetained && !tooth.isExtracted {
                if !tooth.xrayCheckedRoot && spec.tools.contains(.xrayScanner) {
                    registerGentleCorrection("tip.warn_xray_before_numbing")
                } else if !tooth.numbingGelApplied {
                    tooth.numbingGelApplied = true
                    didUsefulWork = true
                    spawnParticles(at: point, count: 5, kind: .pinkDye)
                    SoundEffectsEngine.shared.playSparkle()
                    assistantTipKey = "tip.numbing_ready"
                    setMood(.sparkling)
                }
            }

        case .gentleExtractor:
            if tooth.isLooseRetained && !tooth.isExtracted {
                if !tooth.numbingGelApplied {
                    registerGentleCorrection("tip.warn_numbing_first")
                } else {
                    tooth.wiggleProgress = min(1.0, tooth.wiggleProgress + step * 1.35)
                    didUsefulWork = true
                    SoundEffectsEngine.shared.playWiggleTick(progress: tooth.wiggleProgress)
                    setMood(.curious)
                    if tooth.wiggleProgress >= 1.0 {
                        tooth.isExtracted = true
                        tooth.foodDebris = 0
                        tooth.plaque = 0
                        tooth.sparkleTimestamp = Date().timeIntervalSinceReferenceDate
                        spawnParticles(at: point, count: 14, kind: .sparkle)
                        SoundEffectsEngine.shared.playCuringDing()
                        assistantTipKey = "tip.permanent_peeking"
                        setMood(.sparkling)
                    }
                }
            } else if !tooth.isLooseRetained {
                registerGentleCorrection("tip.warn_dont_pull_healthy")
            }

        case .gentleDrill:
            if tooth.cavityStage != .none && tooth.xrayRevealed && tooth.decayRemaining > 0.05 {
                tooth.decayRemaining = max(0, tooth.decayRemaining - step * 1.45)
                didUsefulWork = true
                spawnParticles(at: point, count: 3, kind: .waterMist)
                SoundEffectsEngine.shared.playGentleDrill()
                setMood(.calmOpen)
                if tooth.decayRemaining <= 0.08 {
                    tooth.decayRemaining = 0
                    tooth.needsFilling = true
                    spawnParticles(at: point, count: 6, kind: .sparkle)
                    SoundEffectsEngine.shared.playSparkle()
                }
            } else if tooth.cavityStage == .none {
                registerGentleCorrection("tip.warn_dont_drill_healthy")
            }

        case .resinFiller:
            if tooth.cavityStage != .none && tooth.decayRemaining > 0.08 && tooth.xrayRevealed {
                registerGentleCorrection("tip.warn_drill_before_fill")
            } else if tooth.needsFilling && tooth.fillingProgress < 1.0 {
                tooth.fillingProgress = min(1.0, tooth.fillingProgress + step * 1.7)
                didUsefulWork = true
                spawnParticles(at: point, count: 2, kind: .sparkle)
                SoundEffectsEngine.shared.playBubble()
                setMood(.calmOpen)
            } else if tooth.needsSealant && tooth.sealantProgress < 1.0 {
                if tooth.plaque > 0.12 || tooth.foodDebris > 0.12 || tooth.foamAmount > 0.15 {
                    registerGentleCorrection("tip.warn_clean_before_sealant")
                } else {
                    tooth.sealantProgress = min(1.0, tooth.sealantProgress + step * 1.7)
                    didUsefulWork = true
                    spawnParticles(at: point, count: 2, kind: .sparkle)
                    SoundEffectsEngine.shared.playBubble()
                    setMood(.calmOpen)
                }
            }

        case .curingLight:
            let canCureFilling = tooth.needsFilling && tooth.fillingProgress >= 0.92 && !tooth.fillingCured
            let canCureSealant = tooth.needsSealant && tooth.sealantProgress >= 0.92 && !tooth.sealantCured
            if canCureFilling || canCureSealant {
                curingCharge = min(1.0, curingCharge + step * 1.45)
                didUsefulWork = true
                spawnParticles(at: point, count: 3, kind: .blueGlow)
                SoundEffectsEngine.shared.playCuringPulse(charge: curingCharge)
                if curingCharge >= 1.0 {
                    if canCureFilling { tooth.fillingCured = true }
                    if canCureSealant { tooth.sealantCured = true }
                    curingCharge = 0
                    let now = Date().timeIntervalSinceReferenceDate
                    tooth.sparkleTimestamp = now
                    lastCureFlashAt = now
                    lastCureFlashPoint = point
                    spawnParticles(at: point, count: 16, kind: .sparkle)
                    SoundEffectsEngine.shared.playCuringDing()
                    setMood(.sparkling)
                }
            }

        case .fluorideBrush:
            if tooth.needsFluoride && tooth.fluorideProgress < 1.0 {
                let mouthStillDirty = teeth.contains(where: {
                    $0.plaque > 0.12 || $0.foodDebris > 0.12 || $0.foamAmount > 0.15 || $0.decayRemaining > 0.12
                })
                if mouthStillDirty {
                    registerGentleCorrection("tip.warn_clean_before_fluoride")
                } else {
                    tooth.fluorideProgress = min(1.0, tooth.fluorideProgress + step * 2.2)
                    didUsefulWork = true
                    spawnParticles(at: point, count: 3, kind: .sparkle)
                    SoundEffectsEngine.shared.playSparkle()
                    setMood(.sparkling)
                    if tooth.fluorideProgress >= 0.92 {
                        tooth.fluorideProgress = 1.0
                        tooth.sparkleTimestamp = Date().timeIntervalSinceReferenceDate
                    }
                }
            }
        }

        teeth[idx] = tooth

        if didUsefulWork {
            checkCompletionAndRefreshTip()
        }
    }

    func tickParticles(dt: Double) {
        guard !particles.isEmpty else { return }
        let clampedDt = min(0.05, max(0.008, dt))
        for i in particles.indices.reversed() {
            particles[i].life -= clampedDt
            if particles[i].life <= 0 {
                particles.remove(at: i)
            } else {
                particles[i].x += particles[i].vx * CGFloat(clampedDt)
                particles[i].y += particles[i].vy * CGFloat(clampedDt)
                if particles[i].kind == .tartarChip {
                    particles[i].vy += 240 * CGFloat(clampedDt)
                }
            }
        }
    }

    private func checkCompletionAndRefreshTip() {
        let allHealthy = teeth.allSatisfy(\.isHealthyAndComplete)
        let disclosedCheck = !spec.requiresDisclosing || !teeth.contains(where: { $0.plaque > 0.15 && !$0.plaqueDisclosed })
        if allHealthy && disclosedCheck {
            isCompleted = true
            mood = .sparkling
            assistantTipKey = "tip.all_done"
            earnedStars = mistakeCount <= 1 ? 3 : (mistakeCount <= 4 ? 2 : 1)
            SoundEffectsEngine.shared.playVictory()
        } else {
            assistantTipKey = recommendedTipKey()
        }
    }

    private func registerGentleCorrection(_ tipKey: String) {
        let now = Date().timeIntervalSinceReferenceDate
        guard now - lastFeedbackAt > 1.1 else { return }
        lastFeedbackAt = now
        mistakeCount += 1
        assistantTipKey = tipKey
        SoundEffectsEngine.shared.playGentleOops()
        setMood(.ouch)
    }

    private func setMood(_ newMood: PatientMood) {
        mood = newMood
        moodResetTask?.cancel()
        if newMood == .ouch || newMood == .tickled {
            moodResetTask = Task { [weak self] in
                try? await Task.sleep(nanoseconds: 1_100_000_000)
                guard let self, !Task.isCancelled, !self.isCompleted else { return }
                self.mood = .calmOpen
            }
        }
    }

    private func spawnParticles(at point: CGPoint, count: Int, kind: ClinicParticle.ParticleKind) {
        if particles.count > 75 {
            particles.removeFirst(min(count, particles.count))
        }
        for _ in 0..<count {
            let angle = CGFloat.random(in: 0...(2 * .pi))
            let speed = CGFloat.random(in: 18...72)
            let color: Color
            let size: CGFloat
            let life: Double
            switch kind {
            case .foam:
                color = .white
                size = CGFloat.random(in: 6...13)
                life = Double.random(in: 0.45...0.8)
            case .waterMist:
                color = Color(red: 0.45, green: 0.84, blue: 1.0)
                size = CGFloat.random(in: 4...9)
                life = Double.random(in: 0.35...0.65)
            case .tartarChip:
                color = Color(red: 0.82, green: 0.68, blue: 0.34)
                size = CGFloat.random(in: 4...8)
                life = Double.random(in: 0.45...0.75)
            case .sparkle:
                color = Color(red: 1.0, green: 0.86, blue: 0.25)
                size = CGFloat.random(in: 6...12)
                life = Double.random(in: 0.50...0.85)
            case .blueGlow:
                color = Color(red: 0.22, green: 0.62, blue: 1.0)
                size = CGFloat.random(in: 6...11)
                life = Double.random(in: 0.35...0.60)
            case .pinkDye:
                color = Color(red: 0.94, green: 0.30, blue: 0.64)
                size = CGFloat.random(in: 5...10)
                life = Double.random(in: 0.40...0.65)
            }
            particles.append(ClinicParticle(
                x: point.x + CGFloat.random(in: -10...10),
                y: point.y + CGFloat.random(in: -10...10),
                vx: cos(angle) * speed,
                vy: sin(angle) * speed - 20,
                size: size,
                color: color,
                life: life,
                maxLife: life,
                kind: kind
            ))
        }
    }

    static func remainingWorkUnits(in teeth: [ToothState], requiresDisclosing: Bool) -> Double {
        var total = 0.0
        for t in teeth {
            if requiresDisclosing && t.plaque > 0.15 && !t.plaqueDisclosed { total += 0.35 }
            total += t.foodDebris * 0.7
            total += t.plaque * 0.8
            total += t.foamAmount * 0.45
            total += t.tartar * 1.1
            total += t.gingivitis * 0.75
            if t.cavityStage != .none {
                if !t.xrayRevealed { total += 0.6 }
                total += t.decayRemaining * 1.1
                if t.needsFilling || t.decayRemaining > 0.08 {
                    total += (1.0 - t.fillingProgress) * 0.9
                    if !t.fillingCured { total += 0.6 }
                }
            }
            if t.needsSealant {
                total += (1.0 - t.sealantProgress) * 0.85
                if !t.sealantCured { total += 0.55 }
            }
            if t.needsFluoride {
                total += (1.0 - t.fluorideProgress) * 0.35
            }
            if t.isLooseRetained && !t.isExtracted {
                if !t.xrayCheckedRoot { total += 0.5 }
                if !t.numbingGelApplied { total += 0.5 }
                total += (1.0 - t.wiggleProgress) * 1.0
            }
        }
        return total
    }
}
