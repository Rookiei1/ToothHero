import SwiftUI

/// Full interactive dental treatment room for one animal patient case.
struct ClinicRoomView: View {
    let caseSpec: DentalCaseSpec
    @ObservedObject var progressStore: ProgressStore
    @Environment(\.dismiss) private var dismiss

    @StateObject private var engine: ClinicSessionEngine
    @State private var showScienceNote = false

    init(caseSpec: DentalCaseSpec, progressStore: ProgressStore) {
        self.caseSpec = caseSpec
        self.progressStore = progressStore
        _engine = StateObject(wrappedValue: ClinicSessionEngine(spec: caseSpec))
    }

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(red: 0.94, green: 0.98, blue: 1.0),
                    Color(red: 1.0, green: 0.98, blue: 0.94)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            VStack(spacing: 12) {
                topBar
                patientHeaderCard
                MouthCanvasView(engine: engine)
                    .frame(maxWidth: .infinity, minHeight: 270, maxHeight: 360)
                    .padding(.horizontal, 12)

                toolDock
            }
            .padding(.bottom, 10)

            if engine.isCompleted {
                completionOverlay
                    .transition(.scale.combined(with: .opacity))
            }
        }
        .navigationBarBackButtonHidden(true)
        .onChange(of: engine.isCompleted) { _, finished in
            if finished {
                progressStore.recordCompletion(caseID: caseSpec.id, stars: engine.earnedStars)
            }
        }
        .sheet(isPresented: $showScienceNote) {
            caseBriefSheet
        }
    }

    private var topBar: some View {
        HStack(spacing: 12) {
            Button {
                dismiss()
            } label: {
                Image(systemName: "chevron.backward")
                    .font(.headline.bold())
                    .foregroundStyle(Color(red: 0.16, green: 0.25, blue: 0.36))
                    .frame(width: 40, height: 40)
                    .background(.white, in: Circle())
                    .shadow(color: .black.opacity(0.06), radius: 4, y: 2)
            }

            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(L10n.tr(caseSpec.nameKey))
                        .font(.headline.bold())
                        .foregroundStyle(Color(red: 0.14, green: 0.22, blue: 0.32))
                    Spacer()
                    Text("\(Int(round(engine.progress * 100)))%")
                        .font(.caption.bold())
                        .monospacedDigit()
                        .foregroundStyle(caseSpec.species.accentBadgeColor)
                }
                ProgressView(value: engine.progress)
                    .tint(caseSpec.species.accentBadgeColor)
            }

            Button {
                showScienceNote = true
            } label: {
                Image(systemName: "info.circle.fill")
                    .font(.title3)
                    .foregroundStyle(caseSpec.species.accentBadgeColor)
                    .frame(width: 40, height: 40)
                    .background(.white, in: Circle())
                    .shadow(color: .black.opacity(0.06), radius: 4, y: 2)
            }
        }
        .padding(.horizontal, 16)
        .padding(.top, 8)
    }

    private var patientHeaderCard: some View {
        HStack(spacing: 12) {
            AnimalCharacterView(species: caseSpec.species, mood: engine.mood, size: 78)

            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: 6) {
                    Image(systemName: engine.mood == .ouch ? "exclamationmark.bubble.fill" : "stethoscope")
                        .foregroundStyle(engine.mood == .ouch ? .orange : caseSpec.species.accentBadgeColor)
                    Text(L10n.tr(caseSpec.titleKey))
                        .font(.subheadline.bold())
                        .foregroundStyle(Color(red: 0.14, green: 0.22, blue: 0.32))
                        .lineLimit(1)
                }

                Text(L10n.tr(engine.assistantTipKey))
                    .font(.footnote.weight(.medium))
                    .foregroundStyle(Color(red: 0.24, green: 0.33, blue: 0.44))
                    .fixedSize(horizontal: false, vertical: true)
                    .lineLimit(3)
            }
            Spacer(minLength: 0)
        }
        .padding(12)
        .background(.white, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
        .shadow(color: .black.opacity(0.05), radius: 8, y: 3)
        .padding(.horizontal, 16)
    }

    private var toolDock: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(L10n.tr("clinic.tools_title"))
                    .font(.caption.bold())
                    .foregroundStyle(.secondary)
                Spacer()
                Text(L10n.tr(engine.selectedTool.shortHintKey))
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(engine.selectedTool.tintColor)
                    .lineLimit(1)
            }
            .padding(.horizontal, 20)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(caseSpec.tools) { tool in
                        let isSelected = engine.selectedTool == tool
                        let isRecommended = engine.recommendedTool == tool && !isSelected

                        Button {
                            engine.selectTool(tool)
                        } label: {
                            VStack(spacing: 6) {
                                ZStack {
                                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                                        .fill(isSelected ? tool.tintColor : tool.tintColor.opacity(0.14))
                                        .frame(width: 62, height: 54)
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 18, style: .continuous)
                                                .stroke(
                                                    isRecommended ? Color.orange : (isSelected ? tool.tintColor : .clear),
                                                    lineWidth: isRecommended ? 2.5 : 2
                                                )
                                        )
                                    Image(systemName: tool.symbolName)
                                        .font(.system(size: 22, weight: .bold))
                                        .foregroundStyle(isSelected ? .white : tool.tintColor)

                                    if isRecommended {
                                        Circle()
                                            .fill(Color.orange)
                                            .frame(width: 10, height: 10)
                                            .offset(x: 24, y: -20)
                                    }
                                }

                                Text(L10n.tr(tool.nameKey))
                                    .font(.caption2.bold())
                                    .foregroundStyle(isSelected ? tool.tintColor : Color(red: 0.22, green: 0.28, blue: 0.36))
                                    .lineLimit(1)
                            }
                            .frame(width: 72)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 18)
                .padding(.vertical, 4)
            }
        }
        .padding(.vertical, 10)
        .background(.white.opacity(0.92), in: RoundedRectangle(cornerRadius: 26, style: .continuous))
        .shadow(color: .black.opacity(0.06), radius: 10, y: -2)
        .padding(.horizontal, 12)
    }

    private var completionOverlay: some View {
        ZStack {
            Color.black.opacity(0.36)
                .ignoresSafeArea()

            VStack(spacing: 16) {
                AnimalCharacterView(species: caseSpec.species, mood: .sparkling, size: 112)

                Text(L10n.tr("clinic.complete_title"))
                    .font(.title2.bold())
                    .foregroundStyle(Color(red: 0.14, green: 0.22, blue: 0.32))

                HStack(spacing: 8) {
                    ForEach(1...3, id: \.self) { star in
                        Image(systemName: star <= engine.earnedStars ? "star.fill" : "star")
                            .font(.system(size: 30))
                            .foregroundStyle(star <= engine.earnedStars ? Color(red: 1.0, green: 0.78, blue: 0.16) : Color.gray.opacity(0.35))
                    }
                }

                // Unlocked badge pill
                HStack(spacing: 8) {
                    Image(systemName: caseSpec.badgeSymbol)
                        .foregroundStyle(caseSpec.species.accentBadgeColor)
                    Text(L10n.tr(caseSpec.badgeTitleKey))
                        .font(.subheadline.bold())
                        .foregroundStyle(caseSpec.species.accentBadgeColor)
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .background(caseSpec.species.accentBadgeColor.opacity(0.14), in: Capsule())

                // Scientific Takeaway Box
                VStack(alignment: .leading, spacing: 6) {
                    Label(L10n.tr("clinic.science_card_title"), systemImage: "lightbulb.fill")
                        .font(.caption.bold())
                        .foregroundStyle(Color.orange)
                    Text(L10n.tr(caseSpec.scienceTakeawayKey))
                        .font(.footnote)
                        .foregroundStyle(Color(red: 0.20, green: 0.28, blue: 0.38))
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(14)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color(red: 1.0, green: 0.97, blue: 0.88), in: RoundedRectangle(cornerRadius: 16, style: .continuous))

                Button {
                    dismiss()
                } label: {
                    Text(L10n.tr("clinic.back_to_lobby"))
                        .font(.headline.bold())
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(caseSpec.species.accentBadgeColor, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                }
            }
            .padding(22)
            .background(.white, in: RoundedRectangle(cornerRadius: 28, style: .continuous))
            .shadow(color: .black.opacity(0.18), radius: 22, y: 10)
            .padding(.horizontal, 24)
        }
    }

    private var caseBriefSheet: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    HStack(spacing: 14) {
                        AnimalCharacterView(species: caseSpec.species, mood: .curious, size: 84)
                        VStack(alignment: .leading, spacing: 4) {
                            Text(L10n.tr(caseSpec.nameKey))
                                .font(.title3.bold())
                            Text(L10n.tr(caseSpec.titleKey))
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                    }

                    Text(L10n.tr(caseSpec.storyKey))
                        .font(.body)

                    VStack(alignment: .leading, spacing: 8) {
                        Label(L10n.tr("clinic.science_card_title"), systemImage: "graduationcap.fill")
                            .font(.headline)
                            .foregroundStyle(caseSpec.species.accentBadgeColor)
                        Text(L10n.tr(caseSpec.scienceTakeawayKey))
                            .font(.subheadline)
                    }
                    .padding(14)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(caseSpec.species.accentBadgeColor.opacity(0.10), in: RoundedRectangle(cornerRadius: 16))

                    Text(L10n.tr("clinic.model_note"))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .padding(20)
            }
            .navigationTitle(L10n.tr("clinic.case_info_title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(L10n.tr("common.done")) { showScienceNote = false }
                }
            }
        }
        .presentationDetents([.medium])
    }
}
