import XCTest
@testable import ToothHero

@MainActor
final class ToothHeroTests: XCTestCase {

    func testStandardPediatricDentitionCounts() {
        let dinoCase = ClinicCatalog.cases[0]
        let primaryTeeth = ClinicCatalog.buildTeeth(for: dinoCase)
        XCTAssertEqual(primaryTeeth.count, 20, "Standard pediatric dentition must contain 20 primary teeth.")

        let hippoCase = ClinicCatalog.cases.first(where: { $0.id == "case_hippo" })!
        let mixedTeeth = ClinicCatalog.buildTeeth(for: hippoCase)
        XCTAssertEqual(mixedTeeth.count, 24, "Cases with 4 six-year permanent molars must contain 24 teeth.")
        XCTAssertEqual(mixedTeeth.filter { $0.kind == .sixYearMolar }.count, 4)
    }

    func testFreeAndProCasePartition() {
        let freeCases = ClinicCatalog.cases.filter(\.isFree)
        let proCases = ClinicCatalog.cases.filter { !$0.isFree }
        XCTAssertEqual(freeCases.count, 3)
        XCTAssertEqual(proCases.count, 5)
    }

    func testScientificTreatmentOrderForDinoCase() {
        let dinoCase = ClinicCatalog.cases[0]
        let engine = ClinicSessionEngine(spec: dinoCase)

        XCTAssertEqual(engine.recommendedTool, .disclosingDye)

        // Step 1: Disclose all plaque
        engine.selectTool(.disclosingDye)
        for idx in engine.teeth.indices {
            engine.applyTool(toToothIndex: idx, at: .zero, deltaTime: 0.2)
        }
        XCTAssertEqual(engine.recommendedTool, .electricBrush)

        // Step 2: Brush plaque & debris away
        engine.selectTool(.electricBrush)
        for _ in 0..<25 {
            for idx in engine.teeth.indices {
                engine.applyTool(toToothIndex: idx, at: .zero, deltaTime: 0.1)
            }
        }
        XCTAssertEqual(engine.recommendedTool, .suctionTube)

        // Step 3: Suction foam to finish
        engine.selectTool(.suctionTube)
        for _ in 0..<20 {
            for idx in engine.teeth.indices {
                engine.applyTool(toToothIndex: idx, at: .zero, deltaTime: 0.1)
            }
        }
        XCTAssertTrue(engine.isCompleted)
        XCTAssertEqual(engine.earnedStars, 3)
    }

    func testCannotFillCavityBeforeRemovingDecay() {
        let bearCase = ClinicCatalog.cases[1]
        let engine = ClinicSessionEngine(spec: bearCase)
        guard let cavityIdx = engine.teeth.firstIndex(where: { $0.cavityStage != .none }) else {
            return XCTFail("Bear case must have cavities")
        }

        engine.selectTool(.resinFiller)
        engine.applyTool(toToothIndex: cavityIdx, at: .zero, deltaTime: 0.2)
        XCTAssertEqual(engine.teeth[cavityIdx].fillingProgress, 0.0, "Resin must not fill an uncleaned cavity")
        XCTAssertEqual(engine.assistantTipKey, "tip.warn_drill_before_fill")
    }

    func testEncyclopediaCatalogIntegrity() {
        XCTAssertEqual(ClinicCatalog.toothLayers.count, 5)
        XCTAssertEqual(ClinicCatalog.quizQuestions.count, 12)
        for q in ClinicCatalog.quizQuestions {
            XCTAssertTrue((0..<q.optionKeys.count).contains(q.correctIndex))
        }
    }
}
