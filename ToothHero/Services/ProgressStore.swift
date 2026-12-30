import Foundation

/// Persists stars earned per case, answered quizzes, and sound preferences locally via UserDefaults.
@MainActor
final class ProgressStore: ObservableObject {
    @Published private(set) var caseStars: [String: Int] = [:]
    @Published private(set) var solvedQuizIDs: Set<String> = []
    @Published private(set) var brushingSessionsCount: Int = 0
    @Published var soundEnabled: Bool = true {
        didSet {
            defaults.set(soundEnabled, forKey: Self.soundKey)
        }
    }

    private let defaults: UserDefaults
    private static let starsKey = "toothhero.caseStars.v1"
    private static let quizKey = "toothhero.solvedQuizIDs.v1"
    private static let soundKey = "toothhero.soundEnabled.v1"
    private static let brushKey = "toothhero.brushingSessions.v1"

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        if let savedStars = defaults.dictionary(forKey: Self.starsKey) as? [String: Int] {
            self.caseStars = savedStars
        }
        if let savedQuizzes = defaults.array(forKey: Self.quizKey) as? [String] {
            self.solvedQuizIDs = Set(savedQuizzes)
        }
        self.brushingSessionsCount = defaults.integer(forKey: Self.brushKey)
        if defaults.object(forKey: Self.soundKey) != nil {
            self.soundEnabled = defaults.bool(forKey: Self.soundKey)
        }
    }

    func recordBrushingSession() {
        brushingSessionsCount += 1
        defaults.set(brushingSessionsCount, forKey: Self.brushKey)
    }

    func recordCompletion(caseID: String, stars: Int) {
        let clamped = max(1, min(3, stars))
        let existing = caseStars[caseID] ?? 0
        if clamped > existing {
            caseStars[caseID] = clamped
            defaults.set(caseStars, forKey: Self.starsKey)
        }
    }

    func markQuizSolved(_ quizID: String) {
        guard !solvedQuizIDs.contains(quizID) else { return }
        solvedQuizIDs.insert(quizID)
        defaults.set(Array(solvedQuizIDs), forKey: Self.quizKey)
    }

    var totalStars: Int {
        caseStars.values.reduce(0, +)
    }

    var maxPossibleStars: Int {
        ClinicCatalog.cases.count * 3
    }

    var completedCasesCount: Int {
        caseStars.filter { $0.value > 0 }.count
    }

    func stars(for caseID: String) -> Int {
        caseStars[caseID] ?? 0
    }
}
