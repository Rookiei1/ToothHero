import Foundation
import SwiftUI

/// Scientifically accurate pediatric dental cases, tooth cross-section anatomy, and kid-friendly quizzes.
enum ClinicCatalog {
    // MARK: - 8 Progressive Animal Dental Cases (First 3 Free, Rest Unlocked by Pro)

    static let cases: [DentalCaseSpec] = [
        // 1. Dino (FREE) — Plaque Disclosure & Brushing Basics
        DentalCaseSpec(
            id: "case_dino",
            order: 1,
            species: .dino,
            isFree: true,
            includeSixYearMolars: false,
            nameKey: "case.dino.name",
            titleKey: "case.dino.title",
            storyKey: "case.dino.story",
            scienceTakeawayKey: "case.dino.takeaway",
            badgeTitleKey: "case.dino.badge",
            badgeSymbol: "sparkles",
            tools: [.disclosingDye, .electricBrush, .suctionTube],
            requiresDisclosing: true,
            toothPresets: [
                ToothPreset(toothID: "U3", foodDebris: 0.85, plaque: 0.85),
                ToothPreset(toothID: "U4", foodDebris: 0.70, plaque: 0.90),
                ToothPreset(toothID: "U5", foodDebris: 0.90, plaque: 0.95),
                ToothPreset(toothID: "U6", foodDebris: 0.80, plaque: 0.85),
                ToothPreset(toothID: "L4", foodDebris: 0.85, plaque: 0.90),
                ToothPreset(toothID: "L5", foodDebris: 0.90, plaque: 0.95),
                ToothPreset(toothID: "L6", foodDebris: 0.75, plaque: 0.80),
                ToothPreset(toothID: "L7", foodDebris: 0.80, plaque: 0.85)
            ],
            applyFluorideToAll: false
        ),

        // 2. Bear (FREE) — Shallow Enamel Caries & Gentle Composite Filling + Blue Curing Light
        DentalCaseSpec(
            id: "case_bear",
            order: 2,
            species: .bear,
            isFree: true,
            includeSixYearMolars: false,
            nameKey: "case.bear.name",
            titleKey: "case.bear.title",
            storyKey: "case.bear.story",
            scienceTakeawayKey: "case.bear.takeaway",
            badgeTitleKey: "case.bear.badge",
            badgeSymbol: "wand.and.stars",
            tools: [.electricBrush, .suctionTube, .gentleDrill, .resinFiller, .curingLight],
            requiresDisclosing: false,
            toothPresets: [
                ToothPreset(toothID: "U1", foodDebris: 0.65, plaque: 0.70, cavityStage: .shallowEnamel),
                ToothPreset(toothID: "U2", foodDebris: 0.55, plaque: 0.60),
                ToothPreset(toothID: "U9", foodDebris: 0.70, plaque: 0.70, cavityStage: .shallowEnamel),
                ToothPreset(toothID: "L1", foodDebris: 0.60, plaque: 0.65, cavityStage: .shallowEnamel),
                ToothPreset(toothID: "L10", foodDebris: 0.65, plaque: 0.60)
            ],
            applyFluorideToAll: false
        ),

        // 3. Bunny (FREE) — Preventive Fluoride Armor
        DentalCaseSpec(
            id: "case_bunny",
            order: 3,
            species: .bunny,
            isFree: true,
            includeSixYearMolars: false,
            nameKey: "case.bunny.name",
            titleKey: "case.bunny.title",
            storyKey: "case.bunny.story",
            scienceTakeawayKey: "case.bunny.takeaway",
            badgeTitleKey: "case.bunny.badge",
            badgeSymbol: "shield.lefthalf.filled",
            tools: [.disclosingDye, .electricBrush, .suctionTube, .fluorideBrush],
            requiresDisclosing: true,
            toothPresets: [
                ToothPreset(toothID: "U4", foodDebris: 0.50, plaque: 0.80),
                ToothPreset(toothID: "U5", foodDebris: 0.60, plaque: 0.85),
                ToothPreset(toothID: "U6", foodDebris: 0.55, plaque: 0.80),
                ToothPreset(toothID: "L4", foodDebris: 0.50, plaque: 0.75),
                ToothPreset(toothID: "L5", foodDebris: 0.65, plaque: 0.85),
                ToothPreset(toothID: "L6", foodDebris: 0.55, plaque: 0.75)
            ],
            applyFluorideToAll: true
        ),

        // 4. Croc (PRO) — Ultrasonic Tartar Scaling & Gingivitis Care
        DentalCaseSpec(
            id: "case_croc",
            order: 4,
            species: .croc,
            isFree: false,
            includeSixYearMolars: false,
            nameKey: "case.croc.name",
            titleKey: "case.croc.title",
            storyKey: "case.croc.story",
            scienceTakeawayKey: "case.croc.takeaway",
            badgeTitleKey: "case.croc.badge",
            badgeSymbol: "waveform.path.ecg",
            tools: [.ultrasonicScaler, .electricBrush, .suctionTube, .soothingRinse],
            requiresDisclosing: false,
            toothPresets: [
                ToothPreset(toothID: "L3", plaque: 0.60, tartar: 0.90, gingivitis: 0.85),
                ToothPreset(toothID: "L4", plaque: 0.70, tartar: 0.95, gingivitis: 0.90),
                ToothPreset(toothID: "L5", plaque: 0.75, tartar: 0.95, gingivitis: 0.95),
                ToothPreset(toothID: "L6", plaque: 0.70, tartar: 0.90, gingivitis: 0.90),
                ToothPreset(toothID: "L7", plaque: 0.60, tartar: 0.85, gingivitis: 0.80),
                ToothPreset(toothID: "U1", plaque: 0.55, tartar: 0.75, gingivitis: 0.65),
                ToothPreset(toothID: "U10", plaque: 0.55, tartar: 0.75, gingivitis: 0.65)
            ],
            applyFluorideToAll: false
        ),

        // 5. Hippo (PRO) — Six-Year First Permanent Molars & Pit-and-Fissure Sealants
        DentalCaseSpec(
            id: "case_hippo",
            order: 5,
            species: .hippo,
            isFree: false,
            includeSixYearMolars: true,
            nameKey: "case.hippo.name",
            titleKey: "case.hippo.title",
            storyKey: "case.hippo.story",
            scienceTakeawayKey: "case.hippo.takeaway",
            badgeTitleKey: "case.hippo.badge",
            badgeSymbol: "checkmark.seal.fill",
            tools: [.electricBrush, .suctionTube, .resinFiller, .curingLight],
            requiresDisclosing: false,
            toothPresets: [
                ToothPreset(toothID: "U0", foodDebris: 0.70, plaque: 0.80, needsSealant: true),
                ToothPreset(toothID: "U11", foodDebris: 0.75, plaque: 0.80, needsSealant: true),
                ToothPreset(toothID: "L0", foodDebris: 0.80, plaque: 0.85, needsSealant: true),
                ToothPreset(toothID: "L11", foodDebris: 0.75, plaque: 0.85, needsSealant: true)
            ],
            applyFluorideToAll: false
        ),

        // 6. Fox (PRO) — Mixed Dentition: Retained Loose Baby Teeth ("Shark Teeth")
        DentalCaseSpec(
            id: "case_fox",
            order: 6,
            species: .fox,
            isFree: false,
            includeSixYearMolars: false,
            nameKey: "case.fox.name",
            titleKey: "case.fox.title",
            storyKey: "case.fox.story",
            scienceTakeawayKey: "case.fox.takeaway",
            badgeTitleKey: "case.fox.badge",
            badgeSymbol: "star.circle.fill",
            tools: [.xrayScanner, .numbingGel, .gentleExtractor, .electricBrush, .suctionTube],
            requiresDisclosing: false,
            toothPresets: [
                ToothPreset(toothID: "L4", foodDebris: 0.45, plaque: 0.55, isLooseRetained: true),
                ToothPreset(toothID: "L5", foodDebris: 0.45, plaque: 0.55, isLooseRetained: true),
                ToothPreset(toothID: "U4", foodDebris: 0.50, plaque: 0.65),
                ToothPreset(toothID: "U5", foodDebris: 0.50, plaque: 0.65)
            ],
            applyFluorideToAll: false
        ),

        // 7. Cat (PRO) — Mini X-Ray Discovery of Hidden Interproximal Caries
        DentalCaseSpec(
            id: "case_cat",
            order: 7,
            species: .cat,
            isFree: false,
            includeSixYearMolars: true,
            nameKey: "case.cat.name",
            titleKey: "case.cat.title",
            storyKey: "case.cat.story",
            scienceTakeawayKey: "case.cat.takeaway",
            badgeTitleKey: "case.cat.badge",
            badgeSymbol: "viewfinder.circle.fill",
            tools: [.xrayScanner, .gentleDrill, .resinFiller, .curingLight, .fluorideBrush],
            requiresDisclosing: false,
            toothPresets: [
                ToothPreset(toothID: "U2", cavityStage: .hiddenInterproximal),
                ToothPreset(toothID: "U9", cavityStage: .hiddenInterproximal),
                ToothPreset(toothID: "L2", cavityStage: .hiddenInterproximal),
                ToothPreset(toothID: "L9", cavityStage: .moderateDentin)
            ],
            applyFluorideToAll: true
        ),

        // 8. Panda (PRO) — Master Junior Dentist Grand Checkup
        DentalCaseSpec(
            id: "case_panda",
            order: 8,
            species: .panda,
            isFree: false,
            includeSixYearMolars: true,
            nameKey: "case.panda.name",
            titleKey: "case.panda.title",
            storyKey: "case.panda.story",
            scienceTakeawayKey: "case.panda.takeaway",
            badgeTitleKey: "case.panda.badge",
            badgeSymbol: "crown.fill",
            tools: [
                .disclosingDye, .xrayScanner, .ultrasonicScaler, .electricBrush,
                .suctionTube, .gentleDrill, .resinFiller, .curingLight, .fluorideBrush
            ],
            requiresDisclosing: true,
            toothPresets: [
                ToothPreset(toothID: "U0", plaque: 0.75, needsSealant: true),
                ToothPreset(toothID: "U11", plaque: 0.75, needsSealant: true),
                ToothPreset(toothID: "U2", cavityStage: .hiddenInterproximal),
                ToothPreset(toothID: "U5", foodDebris: 0.80, plaque: 0.90),
                ToothPreset(toothID: "U6", foodDebris: 0.75, plaque: 0.85),
                ToothPreset(toothID: "L4", plaque: 0.65, tartar: 0.85),
                ToothPreset(toothID: "L5", plaque: 0.70, tartar: 0.90),
                ToothPreset(toothID: "L9", foodDebris: 0.70, cavityStage: .moderateDentin)
            ],
            applyFluorideToAll: true
        )
    ]

    /// Builds a fresh standard pediatric arch (20 primary teeth + optional 4 six-year first permanent molars).
    static func buildTeeth(for spec: DentalCaseSpec) -> [ToothState] {
        var teeth: [ToothState] = []
        let primaryPattern: [ToothKind] = [
            .primaryMolar, .primaryMolar, .canine, .lateralIncisor, .centralIncisor,
            .centralIncisor, .lateralIncisor, .canine, .primaryMolar, .primaryMolar
        ]

        func appendArch(_ arch: ToothArch, prefix: String) {
            var slot = 0
            if spec.includeSixYearMolars {
                teeth.append(ToothState(id: "\(prefix)0", arch: arch, slotIndex: slot, kind: .sixYearMolar))
                slot += 1
            }
            for (idx, kind) in primaryPattern.enumerated() {
                teeth.append(ToothState(id: "\(prefix)\(idx + 1)", arch: arch, slotIndex: slot, kind: kind))
                slot += 1
            }
            if spec.includeSixYearMolars {
                teeth.append(ToothState(id: "\(prefix)11", arch: arch, slotIndex: slot, kind: .sixYearMolar))
            }
        }

        appendArch(.upper, prefix: "U")
        appendArch(.lower, prefix: "L")

        let presetMap = Dictionary(uniqueKeysWithValues: spec.toothPresets.map { ($0.toothID, $0) })

        for idx in teeth.indices {
            if spec.applyFluorideToAll {
                teeth[idx].needsFluoride = true
            }
            if let preset = presetMap[teeth[idx].id] {
                teeth[idx].foodDebris = preset.foodDebris
                teeth[idx].plaque = preset.plaque
                teeth[idx].tartar = preset.tartar
                teeth[idx].gingivitis = preset.gingivitis
                teeth[idx].cavityStage = preset.cavityStage
                if preset.cavityStage != .none {
                    teeth[idx].decayRemaining = 1.0
                    teeth[idx].xrayRevealed = (preset.cavityStage != .hiddenInterproximal)
                }
                teeth[idx].needsSealant = preset.needsSealant
                if preset.needsFluoride {
                    teeth[idx].needsFluoride = true
                }
                teeth[idx].isLooseRetained = preset.isLooseRetained
            }
        }

        return teeth
    }

    // MARK: - 5 Tooth Cross-Section Layers (Encyclopedia)

    static let toothLayers: [ToothLayerSpec] = [
        ToothLayerSpec(
            id: "enamel",
            nameKey: "anatomy.enamel.name",
            medicalTermKey: "anatomy.enamel.term",
            analogyKey: "anatomy.enamel.analogy",
            detailKey: "anatomy.enamel.detail",
            color: Color(red: 0.90, green: 0.96, blue: 1.00),
            symbol: "shield.fill"
        ),
        ToothLayerSpec(
            id: "dentin",
            nameKey: "anatomy.dentin.name",
            medicalTermKey: "anatomy.dentin.term",
            analogyKey: "anatomy.dentin.analogy",
            detailKey: "anatomy.dentin.detail",
            color: Color(red: 0.98, green: 0.89, blue: 0.62),
            symbol: "square.grid.3x3.fill"
        ),
        ToothLayerSpec(
            id: "pulp",
            nameKey: "anatomy.pulp.name",
            medicalTermKey: "anatomy.pulp.term",
            analogyKey: "anatomy.pulp.analogy",
            detailKey: "anatomy.pulp.detail",
            color: Color(red: 0.95, green: 0.42, blue: 0.48),
            symbol: "heart.fill"
        ),
        ToothLayerSpec(
            id: "gingiva",
            nameKey: "anatomy.gingiva.name",
            medicalTermKey: "anatomy.gingiva.term",
            analogyKey: "anatomy.gingiva.analogy",
            detailKey: "anatomy.gingiva.detail",
            color: Color(red: 0.98, green: 0.64, blue: 0.72),
            symbol: "waveform.path"
        ),
        ToothLayerSpec(
            id: "root_pdl",
            nameKey: "anatomy.root.name",
            medicalTermKey: "anatomy.root.term",
            analogyKey: "anatomy.root.analogy",
            detailKey: "anatomy.root.detail",
            color: Color(red: 0.86, green: 0.74, blue: 0.60),
            symbol: "anchor"
        )
    ]

    // MARK: - 12 Scientific Kids Dental Quiz Questions

    static let quizQuestions: [QuizQuestionSpec] = [
        QuizQuestionSpec(
            id: "q1",
            promptKey: "quiz.q1.prompt",
            optionKeys: ["quiz.q1.opt0", "quiz.q1.opt1", "quiz.q1.opt2"],
            correctIndex: 1,
            explainKey: "quiz.q1.explain"
        ),
        QuizQuestionSpec(
            id: "q2",
            promptKey: "quiz.q2.prompt",
            optionKeys: ["quiz.q2.opt0", "quiz.q2.opt1", "quiz.q2.opt2"],
            correctIndex: 0,
            explainKey: "quiz.q2.explain"
        ),
        QuizQuestionSpec(
            id: "q3",
            promptKey: "quiz.q3.prompt",
            optionKeys: ["quiz.q3.opt0", "quiz.q3.opt1", "quiz.q3.opt2"],
            correctIndex: 2,
            explainKey: "quiz.q3.explain"
        ),
        QuizQuestionSpec(
            id: "q4",
            promptKey: "quiz.q4.prompt",
            optionKeys: ["quiz.q4.opt0", "quiz.q4.opt1", "quiz.q4.opt2"],
            correctIndex: 1,
            explainKey: "quiz.q4.explain"
        ),
        QuizQuestionSpec(
            id: "q5",
            promptKey: "quiz.q5.prompt",
            optionKeys: ["quiz.q5.opt0", "quiz.q5.opt1", "quiz.q5.opt2"],
            correctIndex: 0,
            explainKey: "quiz.q5.explain"
        ),
        QuizQuestionSpec(
            id: "q6",
            promptKey: "quiz.q6.prompt",
            optionKeys: ["quiz.q6.opt0", "quiz.q6.opt1", "quiz.q6.opt2"],
            correctIndex: 2,
            explainKey: "quiz.q6.explain"
        ),
        QuizQuestionSpec(
            id: "q7",
            promptKey: "quiz.q7.prompt",
            optionKeys: ["quiz.q7.opt0", "quiz.q7.opt1", "quiz.q7.opt2"],
            correctIndex: 1,
            explainKey: "quiz.q7.explain"
        ),
        QuizQuestionSpec(
            id: "q8",
            promptKey: "quiz.q8.prompt",
            optionKeys: ["quiz.q8.opt0", "quiz.q8.opt1", "quiz.q8.opt2"],
            correctIndex: 0,
            explainKey: "quiz.q8.explain"
        ),
        QuizQuestionSpec(
            id: "q9",
            promptKey: "quiz.q9.prompt",
            optionKeys: ["quiz.q9.opt0", "quiz.q9.opt1", "quiz.q9.opt2"],
            correctIndex: 1,
            explainKey: "quiz.q9.explain"
        ),
        QuizQuestionSpec(
            id: "q10",
            promptKey: "quiz.q10.prompt",
            optionKeys: ["quiz.q10.opt0", "quiz.q10.opt1", "quiz.q10.opt2"],
            correctIndex: 2,
            explainKey: "quiz.q10.explain"
        ),
        QuizQuestionSpec(
            id: "q11",
            promptKey: "quiz.q11.prompt",
            optionKeys: ["quiz.q11.opt0", "quiz.q11.opt1", "quiz.q11.opt2"],
            correctIndex: 0,
            explainKey: "quiz.q11.explain"
        ),
        QuizQuestionSpec(
            id: "q12",
            promptKey: "quiz.q12.prompt",
            optionKeys: ["quiz.q12.opt0", "quiz.q12.opt1", "quiz.q12.opt2"],
            correctIndex: 1,
            explainKey: "quiz.q12.explain"
        )
    ]
}
