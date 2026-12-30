import SwiftUI

/// Interactive Kids Oral Science Encyclopedia:
/// 1) Interactive Tooth Cross-Section Anatomy
/// 2) Sugar-Acid & Fluoride pH Simulator (Stephan Curve)
/// 3) 12-Question Kids Dental Science Quiz & Clinic Badge Wall
struct EncyclopediaView: View {
    @ObservedObject var progressStore: ProgressStore

    enum LabSection: String, CaseIterable, Identifiable {
        case anatomy
        case sugarLab
        case quiz
        var id: String { rawValue }
    }

    @State private var section: LabSection = .anatomy
    @State private var currentQuizIndex: Int = 0
    @State private var selectedOption: Int? = nil

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                Picker("", selection: $section) {
                    Text(L10n.tr("lab.tab.anatomy")).tag(LabSection.anatomy)
                    Text(L10n.tr("lab.tab.sugar")).tag(LabSection.sugarLab)
                    Text(L10n.tr("lab.tab.quiz")).tag(LabSection.quiz)
                }
                .pickerStyle(.segmented)
                .padding(.horizontal, 16)

                Group {
                    switch section {
                    case .anatomy:
                        ToothAnatomyLabView()
                    case .sugarLab:
                        SugarAcidSimulatorView()
                    case .quiz:
                        quizAndBadgesSection
                    }
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 28)
            }
            .padding(.top, 8)
        }
        .background(
            LinearGradient(
                colors: [Color(red: 0.94, green: 0.98, blue: 1.0), Color(red: 1.0, green: 0.98, blue: 0.95)],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
        )
        .navigationTitle(L10n.tr("tab.encyclopedia"))
    }

    private var quizAndBadgesSection: some View {
        let q = ClinicCatalog.quizQuestions[currentQuizIndex]

        return VStack(spacing: 16) {
            // Quiz progress pill
            HStack {
                Label(
                    L10n.format("quiz.progress_fmt", progressStore.solvedQuizIDs.count, ClinicCatalog.quizQuestions.count),
                    systemImage: "brain.head.profile"
                )
                .font(.subheadline.bold())
                .foregroundStyle(Color(red: 0.14, green: 0.56, blue: 0.80))

                Spacer()

                Text("\(currentQuizIndex + 1) / \(ClinicCatalog.quizQuestions.count)")
                    .font(.caption.bold())
                    .monospacedDigit()
                    .foregroundStyle(.secondary)
            }

            // Question card
            VStack(alignment: .leading, spacing: 14) {
                Text(L10n.tr(q.promptKey))
                    .font(.headline.bold())
                    .foregroundStyle(Color(red: 0.14, green: 0.22, blue: 0.32))
                    .fixedSize(horizontal: false, vertical: true)

                ForEach(Array(q.optionKeys.enumerated()), id: \.offset) { idx, optKey in
                    let isPicked = selectedOption == idx
                    let isCorrect = idx == q.correctIndex
                    let showOutcome = selectedOption != nil

                    Button {
                        selectedOption = idx
                        if isCorrect {
                            progressStore.markQuizSolved(q.id)
                            SoundEffectsEngine.shared.playCuringDing()
                        } else {
                            SoundEffectsEngine.shared.playGentleOops()
                        }
                    } label: {
                        HStack(spacing: 10) {
                            Image(systemName: optionSymbol(isPicked: isPicked, isCorrect: isCorrect, showOutcome: showOutcome))
                                .foregroundStyle(optionColor(isPicked: isPicked, isCorrect: isCorrect, showOutcome: showOutcome))
                            Text(L10n.tr(optKey))
                                .font(.subheadline.weight(.medium))
                                .foregroundStyle(Color(red: 0.16, green: 0.24, blue: 0.34))
                                .multilineTextAlignment(.leading)
                            Spacer()
                        }
                        .padding(12)
                        .background(
                            optionBackground(isPicked: isPicked, isCorrect: isCorrect, showOutcome: showOutcome),
                            in: RoundedRectangle(cornerRadius: 14, style: .continuous)
                        )
                    }
                    .buttonStyle(.plain)
                }

                if selectedOption != nil {
                    VStack(alignment: .leading, spacing: 6) {
                        Label(
                            L10n.tr(selectedOption == q.correctIndex ? "quiz.correct_title" : "quiz.try_remember_title"),
                            systemImage: selectedOption == q.correctIndex ? "checkmark.seal.fill" : "lightbulb.fill"
                        )
                        .font(.subheadline.bold())
                        .foregroundStyle(selectedOption == q.correctIndex ? .green : .orange)

                        Text(L10n.tr(q.explainKey))
                            .font(.footnote)
                            .foregroundStyle(Color(red: 0.20, green: 0.28, blue: 0.38))
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .padding(12)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color(red: 1.0, green: 0.97, blue: 0.89), in: RoundedRectangle(cornerRadius: 14))
                }

                HStack {
                    Button {
                        withAnimation {
                            currentQuizIndex = (currentQuizIndex - 1 + ClinicCatalog.quizQuestions.count) % ClinicCatalog.quizQuestions.count
                            selectedOption = nil
                        }
                    } label: {
                        Label(L10n.tr("quiz.prev"), systemImage: "chevron.backward")
                            .font(.subheadline.bold())
                    }
                    .buttonStyle(.bordered)

                    Spacer()

                    Button {
                        withAnimation {
                            currentQuizIndex = (currentQuizIndex + 1) % ClinicCatalog.quizQuestions.count
                            selectedOption = nil
                        }
                    } label: {
                        HStack(spacing: 4) {
                            Text(L10n.tr("quiz.next"))
                            Image(systemName: "chevron.forward")
                        }
                        .font(.subheadline.bold())
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(Color(red: 0.14, green: 0.62, blue: 0.84))
                }
            }
            .padding(16)
            .background(.white, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
            .shadow(color: .black.opacity(0.05), radius: 8, y: 3)

            // Earned Clinic Badges Wall
            VStack(alignment: .leading, spacing: 12) {
                Text(L10n.tr("badges.wall_title"))
                    .font(.headline.bold())
                    .foregroundStyle(Color(red: 0.14, green: 0.22, blue: 0.32))

                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                    ForEach(ClinicCatalog.cases) { spec in
                        let earned = progressStore.stars(for: spec.id) > 0
                        HStack(spacing: 8) {
                            Image(systemName: earned ? spec.badgeSymbol : "lock.fill")
                                .font(.headline)
                                .foregroundStyle(earned ? .white : .gray)
                                .frame(width: 34, height: 34)
                                .background(earned ? spec.species.accentBadgeColor : Color.gray.opacity(0.18), in: Circle())
                            Text(L10n.tr(spec.badgeTitleKey))
                                .font(.caption.bold())
                                .foregroundStyle(earned ? Color(red: 0.16, green: 0.24, blue: 0.34) : .secondary)
                                .lineLimit(2)
                            Spacer(minLength: 0)
                        }
                        .padding(10)
                        .background(.white, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                        .opacity(earned ? 1.0 : 0.68)
                    }
                }
            }
        }
    }

    private func optionSymbol(isPicked: Bool, isCorrect: Bool, showOutcome: Bool) -> String {
        guard showOutcome else { return "circle" }
        if isCorrect { return "checkmark.circle.fill" }
        if isPicked { return "xmark.circle.fill" }
        return "circle"
    }

    private func optionColor(isPicked: Bool, isCorrect: Bool, showOutcome: Bool) -> Color {
        guard showOutcome else { return .secondary }
        if isCorrect { return .green }
        if isPicked { return .red }
        return .secondary
    }

    private func optionBackground(isPicked: Bool, isCorrect: Bool, showOutcome: Bool) -> Color {
        guard showOutcome else { return Color(red: 0.95, green: 0.97, blue: 1.0) }
        if isCorrect { return Color.green.opacity(0.14) }
        if isPicked { return Color.red.opacity(0.12) }
        return Color(red: 0.95, green: 0.97, blue: 1.0)
    }
}
