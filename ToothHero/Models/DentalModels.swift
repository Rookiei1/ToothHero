import Foundation
import SwiftUI

// MARK: - Animal Patient Species & Mood

enum AnimalSpecies: String, CaseIterable, Identifiable, Codable {
    case dino
    case bear
    case bunny
    case croc
    case hippo
    case fox
    case cat
    case panda

    var id: String { rawValue }

    var primaryColor: Color {
        switch self {
        case .dino: return Color(red: 0.44, green: 0.78, blue: 0.56)
        case .bear: return Color(red: 0.76, green: 0.56, blue: 0.39)
        case .bunny: return Color(red: 0.96, green: 0.91, blue: 0.93)
        case .croc: return Color(red: 0.33, green: 0.71, blue: 0.52)
        case .hippo: return Color(red: 0.65, green: 0.64, blue: 0.87)
        case .fox: return Color(red: 0.95, green: 0.56, blue: 0.28)
        case .cat: return Color(red: 0.97, green: 0.78, blue: 0.45)
        case .panda: return Color(red: 0.95, green: 0.96, blue: 0.98)
        }
    }

    var secondaryColor: Color {
        switch self {
        case .dino: return Color(red: 0.98, green: 0.84, blue: 0.38)
        case .bear: return Color(red: 0.93, green: 0.80, blue: 0.66)
        case .bunny: return Color(red: 0.98, green: 0.70, blue: 0.79)
        case .croc: return Color(red: 0.84, green: 0.94, blue: 0.64)
        case .hippo: return Color(red: 0.84, green: 0.82, blue: 0.96)
        case .fox: return Color(red: 0.99, green: 0.95, blue: 0.90)
        case .cat: return Color(red: 0.99, green: 0.93, blue: 0.82)
        case .panda: return Color(red: 0.18, green: 0.20, blue: 0.24)
        }
    }

    var accentBadgeColor: Color {
        switch self {
        case .dino: return Color(red: 0.16, green: 0.64, blue: 0.45)
        case .bear: return Color(red: 0.84, green: 0.48, blue: 0.16)
        case .bunny: return Color(red: 0.91, green: 0.41, blue: 0.60)
        case .croc: return Color(red: 0.14, green: 0.57, blue: 0.42)
        case .hippo: return Color(red: 0.45, green: 0.42, blue: 0.82)
        case .fox: return Color(red: 0.90, green: 0.38, blue: 0.16)
        case .cat: return Color(red: 0.87, green: 0.53, blue: 0.12)
        case .panda: return Color(red: 0.20, green: 0.56, blue: 0.78)
        }
    }

    /// Bundled 3D clay storybook portrait asset name when available in Assets.xcassets.
    var portraitAssetName: String? {
        switch self {
        case .dino: return "animal_dino"
        case .bear: return "animal_bear"
        case .bunny: return "animal_bunny"
        case .croc: return "animal_croc"
        case .hippo, .fox, .cat, .panda: return nil
        }
    }

    /// Soft storybook studio backdrop tint matching the 3D clay portrait palette.
    var studioBackdropColor: Color {
        switch self {
        case .dino: return Color(red: 0.76, green: 0.94, blue: 0.88)
        case .bear: return Color(red: 0.98, green: 0.85, blue: 0.74)
        case .bunny: return Color(red: 0.98, green: 0.82, blue: 0.87)
        case .croc: return Color(red: 0.76, green: 0.93, blue: 0.90)
        case .hippo: return Color(red: 0.86, green: 0.84, blue: 0.98)
        case .fox: return Color(red: 0.99, green: 0.86, blue: 0.76)
        case .cat: return Color(red: 0.99, green: 0.91, blue: 0.78)
        case .panda: return Color(red: 0.82, green: 0.94, blue: 0.96)
        }
    }
}

enum PatientMood: Equatable {
    case curious
    case calmOpen
    case tickled
    case ouch
    case sparkling
}

// MARK: - Dental Tools

enum DentalTool: String, CaseIterable, Identifiable {
    case disclosingDye
    case xrayScanner
    case electricBrush
    case suctionTube
    case ultrasonicScaler
    case gentleDrill
    case resinFiller
    case curingLight
    case numbingGel
    case gentleExtractor
    case fluorideBrush
    case soothingRinse

    var id: String { rawValue }

    var nameKey: String { "tool.\(rawValue).name" }
    var shortHintKey: String { "tool.\(rawValue).hint" }

    var symbolName: String {
        switch self {
        case .disclosingDye: return "drop.fill"
        case .xrayScanner: return "viewfinder.circle.fill"
        case .electricBrush: return "sparkles"
        case .suctionTube: return "wind"
        case .ultrasonicScaler: return "waveform.path.ecg"
        case .gentleDrill: return "wand.and.stars"
        case .resinFiller: return "pencil.tip.crop.circle"
        case .curingLight: return "flashlight.on.fill"
        case .numbingGel: return "heart.circle.fill"
        case .gentleExtractor: return "hand.raised.fingers.spread.fill"
        case .fluorideBrush: return "shield.lefthalf.filled"
        case .soothingRinse: return "humidity.fill"
        }
    }

    var tintColor: Color {
        switch self {
        case .disclosingDye: return Color(red: 0.88, green: 0.25, blue: 0.58)
        case .xrayScanner: return Color(red: 0.15, green: 0.52, blue: 0.92)
        case .electricBrush: return Color(red: 0.14, green: 0.68, blue: 0.76)
        case .suctionTube: return Color(red: 0.30, green: 0.60, blue: 0.94)
        case .ultrasonicScaler: return Color(red: 0.55, green: 0.44, blue: 0.88)
        case .gentleDrill: return Color(red: 0.95, green: 0.58, blue: 0.18)
        case .resinFiller: return Color(red: 0.22, green: 0.67, blue: 0.48)
        case .curingLight: return Color(red: 0.20, green: 0.42, blue: 0.98)
        case .numbingGel: return Color(red: 0.95, green: 0.42, blue: 0.55)
        case .gentleExtractor: return Color(red: 0.76, green: 0.47, blue: 0.28)
        case .fluorideBrush: return Color(red: 0.12, green: 0.71, blue: 0.60)
        case .soothingRinse: return Color(red: 0.32, green: 0.76, blue: 0.58)
        }
    }
}

// MARK: - Anatomical Tooth Representation (Standard 20 Primary Teeth + Optional First Permanent Molars)

enum ToothArch: String, Codable {
    case upper
    case lower
}

enum ToothKind: String, Codable {
    case centralIncisor
    case lateralIncisor
    case canine
    case primaryMolar
    case sixYearMolar // First permanent molar (never replaced!)

    var labelKey: String { "tooth.kind.\(rawValue)" }

    /// Relative width factor for realistic pediatric tooth proportions
    var widthFactor: CGFloat {
        switch self {
        case .centralIncisor: return 0.96
        case .lateralIncisor: return 0.84
        case .canine: return 0.88
        case .primaryMolar: return 1.15
        case .sixYearMolar: return 1.24
        }
    }

    var heightFactor: CGFloat {
        switch self {
        case .centralIncisor: return 1.02
        case .lateralIncisor: return 0.96
        case .canine: return 1.06
        case .primaryMolar: return 0.94
        case .sixYearMolar: return 0.96
        }
    }
}

enum CavityStage: String, Codable {
    case none
    case shallowEnamel
    case moderateDentin
    case hiddenInterproximal
}

struct ToothState: Identifiable, Equatable {
    let id: String              // e.g., "U1".."U10" (or U0/U11 for six-year molars)
    let arch: ToothArch
    let slotIndex: Int          // Left-to-right index within the arch
    let kind: ToothKind

    // Plaque & Food Debris
    var foodDebris: Double = 0.0        // 0...1
    var plaque: Double = 0.0            // 0...1
    var plaqueDisclosed: Bool = false   // Dyed pink by disclosing solution
    var foamAmount: Double = 0.0        // Generated by brushing, cleared by suction

    // Tartar & Gum Inflammation
    var tartar: Double = 0.0            // 0...1 (requires ultrasonic scaler)
    var gingivitis: Double = 0.0        // 0...1 (red swollen gum, cleared by soothing rinse after cleaning)

    // Caries & Restoration
    var cavityStage: CavityStage = .none
    var xrayRevealed: Bool = true       // False for hidden interproximal caries until scanned
    var decayRemaining: Double = 0.0    // 0...1 (removed with gentle drill)
    var needsFilling: Bool = false      // True after decay is completely cleaned
    var fillingProgress: Double = 0.0   // 0...1 (filled with tooth-colored composite resin)
    var fillingCured: Bool = false      // Hardened with blue curing light

    // Preventive Sealant (for deep molar fissures)
    var needsSealant: Bool = false
    var sealantProgress: Double = 0.0   // 0...1
    var sealantCured: Bool = false

    // Fluoride Varnish Shield
    var needsFluoride: Bool = false
    var fluorideProgress: Double = 0.0  // 0...1

    // Retained Loose Baby Tooth (Double-row teeth / Ectopic eruption)
    var isLooseRetained: Bool = false
    var xrayCheckedRoot: Bool = false
    var numbingGelApplied: Bool = false
    var wiggleProgress: Double = 0.0    // 0...1
    var isExtracted: Bool = false       // Once extracted, new permanent tooth peeks out cleanly

    // Visual sparkle boost after full care
    var sparkleTimestamp: Double = 0

    var isHealthyAndComplete: Bool {
        if foodDebris > 0.08 { return false }
        if plaque > 0.08 { return false }
        if foamAmount > 0.12 { return false }
        if tartar > 0.08 { return false }
        if gingivitis > 0.08 { return false }
        if cavityStage != .none {
            if !xrayRevealed { return false }
            if decayRemaining > 0.08 { return false }
            if needsFilling && (fillingProgress < 0.92 || !fillingCured) { return false }
        }
        if needsSealant && (sealantProgress < 0.92 || !sealantCured) { return false }
        if needsFluoride && fluorideProgress < 0.92 { return false }
        if isLooseRetained && !isExtracted { return false }
        return true
    }

    var hasActiveProblem: Bool { !isHealthyAndComplete }
}

// MARK: - Patient Case Specification

struct ToothPreset {
    let toothID: String
    var foodDebris: Double = 0
    var plaque: Double = 0
    var tartar: Double = 0
    var gingivitis: Double = 0
    var cavityStage: CavityStage = .none
    var needsSealant: Bool = false
    var needsFluoride: Bool = false
    var isLooseRetained: Bool = false
}

struct DentalCaseSpec: Identifiable {
    let id: String
    let order: Int
    let species: AnimalSpecies
    let isFree: Bool
    let includeSixYearMolars: Bool
    let nameKey: String
    let titleKey: String
    let storyKey: String
    let scienceTakeawayKey: String
    let badgeTitleKey: String
    let badgeSymbol: String
    let tools: [DentalTool]
    let requiresDisclosing: Bool
    let toothPresets: [ToothPreset]
    let applyFluorideToAll: Bool
}

// MARK: - Encyclopedia Models

struct ToothLayerSpec: Identifiable {
    let id: String
    let nameKey: String
    let medicalTermKey: String
    let analogyKey: String
    let detailKey: String
    let color: Color
    let symbol: String
}

struct QuizQuestionSpec: Identifiable {
    let id: String
    let promptKey: String
    let optionKeys: [String]
    let correctIndex: Int
    let explainKey: String
}

enum FoodChallengeItem: String, CaseIterable, Identifiable {
    case lollipop
    case soda
    case apple
    case water

    var id: String { rawValue }
    var nameKey: String { "sim.food.\(rawValue)" }
    var symbol: String {
        switch self {
        case .lollipop: return "birthday.cake.fill"
        case .soda: return "cup.and.saucer.fill"
        case .apple: return "apple.logo"
        case .water: return "drop.fill"
        }
    }
    var pHDelta: Double {
        switch self {
        case .lollipop: return -2.1
        case .soda: return -2.4
        case .apple: return -0.3
        case .water: return +1.4
        }
    }
    var tint: Color {
        switch self {
        case .lollipop: return Color(red: 0.94, green: 0.35, blue: 0.56)
        case .soda: return Color(red: 0.88, green: 0.48, blue: 0.14)
        case .apple: return Color(red: 0.25, green: 0.72, blue: 0.38)
        case .water: return Color(red: 0.18, green: 0.62, blue: 0.94)
        }
    }
}
