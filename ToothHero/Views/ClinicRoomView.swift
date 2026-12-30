import SwiftUI

/// Full interactive dental treatment room for one animal patient case.
/// Features a reactive 3D clay patient portrait, tactile anatomical mouth canvas,
/// glowing guided tool dock, and celebratory confetti + star burst completion overlay.
struct ClinicRoomView: View {
    let caseSpec: DentalCaseSpec
    @ObservedObject var progressStore: ProgressStore
    @Environment(\.dismiss) private var dismiss

    @StateObject private var engine: ClinicSessionEngine
    @State private var showScienceNote = false
    @State private var portraitBounce = false
    @State private var recommendPulse = false
    @State private var celebrationStart: Date = Date()

    init(caseSpec: DentalCaseSpec, progressStore: ProgressStore) {
        self.caseSpec = caseSpec
        self.progressStore = progressStore
        _engine = StateObject(wrappedValue: ClinicSessionEngine(spec: caseSpec))
    }

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(red: 0.91, green: 0.97, blue: 1.0),
                    Color(red: 0.99, green: 0.98, blue: 0.94),
                    Color(red: 1.0, green: 0.95, blue: 0.92)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            VStack(spacing: 12) {
                topBar
                patientHeaderCard
                MouthCanvasView(engine: engine)
                    .frame(maxWidth: .infinity, minHeight: 276, maxHeight: 372)
                    .padding(.horizontal, 12)

                toolDock
            }
            .padding(.bottom, 10)

            if engine.isCompleted {
                completionOverlay
                    .transition(.scale(scale: 0.92).combined(with: .opacity))
            }
        }
        .navigationBarBackButtonHidden(true)
        .onAppear {
            withAnimation(.easeInOut(duration: 1.1).repeatForever(autoreverses: true)) {
                recommendPulse = true
            }
        }
        .onChange(of: engine.mood) { _, _ in
            triggerPortraitBounce()
        }
        .onChange(of: Int(engine.progress * 10)) { _, _ in
            triggerPortraitBounce()
        }
        .onChange(of: engine.isCompleted) { _, finished in
            if finished {
                celebrationStart = Date()
                progressStore.recordCompletion(caseID: caseSpec.id, stars: engine.earnedStars)
            }
        }
        .sheet(isPresented: $showScienceNote) {
            caseBriefSheet
        }
    }

    private func triggerPortraitBounce() {
        withAnimation(.spring(response: 0.26, dampingFraction: 0.48)) {
            portraitBounce = true
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.24) {
            withAnimation(.spring(response: 0.34, dampingFraction: 0.62)) {
                portraitBounce = false
            }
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
                    .shadow(color: .black.opacity(0.07), radius: 5, y: 2)
            }

            VStack(alignment: .leading, spacing: 5) {
                HStack {
                    Text(L10n.tr(caseSpec.nameKey))
                        .font(.headline.weight(.heavy))
                        .foregroundStyle(Color(red: 0.14, green: 0.22, blue: 0.32))
                    Spacer()
                    Text("\(Int(round(engine.progress * 100)))%")
                        .font(.caption.weight(.heavy))
                        .monospacedDigit()
                        .foregroundStyle(caseSpec.species.accentBadgeColor)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 2)
                        .background(caseSpec.species.studioBackdropColor.opacity(0.55), in: Capsule())
                }

                // Glossy tactile progress capsule
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        Capsule()
                            .fill(Color.black.opacity(0.07))
                        Capsule()
                            .fill(
                                LinearGradient(
                                    colors: [
                                        caseSpec.species.primaryColor,
                                        caseSpec.species.accentBadgeColor
                                    ],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .frame(width: max(8, geo.size.width * CGFloat(engine.progress)))
                            .animation(.spring(response: 0.35, dampingFraction: 0.8), value: engine.progress)
                    }
                }
                .frame(height: 9)
            }

            Button {
                showScienceNote = true
            } label: {
                Image(systemName: "info.circle.fill")
                    .font(.title3)
                    .foregroundStyle(caseSpec.species.accentBadgeColor)
                    .frame(width: 40, height: 40)
                    .background(.white, in: Circle())
                    .shadow(color: .black.opacity(0.07), radius: 5, y: 2)
            }
        }
        .padding(.horizontal, 16)
        .padding(.top, 8)
    }

    private var patientHeaderCard: some View {
        let reactiveMood: PatientMood = engine.progress >= 0.82 && engine.mood != .ouch
            ? .sparkling
            : engine.mood

        return HStack(spacing: 12) {
            ZStack {
                AnimalCharacterView(species: caseSpec.species, mood: reactiveMood, size: 84)
                    .scaleEffect(portraitBounce ? 1.09 : 1.0)
                    .offset(y: portraitBounce ? -3 : 0)

                if engine.progress >= 0.35 && engine.mood != .ouch {
                    Image(systemName: "sparkle")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundStyle(Color(red: 1.0, green: 0.80, blue: 0.16))
                        .offset(x: -40, y: -34)
                        .scaleEffect(recommendPulse ? 1.15 : 0.85)
                }
            }

            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: 6) {
                    Image(systemName: engine.mood == .ouch ? "exclamationmark.bubble.fill" : "stethoscope")
                        .foregroundStyle(engine.mood == .ouch ? .orange : caseSpec.species.accentBadgeColor)
                    Text(L10n.tr(caseSpec.titleKey))
                        .font(.subheadline.weight(.heavy))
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
        .background(
            LinearGradient(
                colors: [Color.white, caseSpec.species.studioBackdropColor.opacity(0.18)],
                startPoint: .leading,
                endPoint: .trailing
            ),
            in: RoundedRectangle(cornerRadius: 24, style: .continuous)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .strokeBorder(caseSpec.species.primaryColor.opacity(0.28), lineWidth: 1.4)
        )
        .shadow(color: caseSpec.species.accentBadgeColor.opacity(0.10), radius: 10, y: 4)
        .padding(.horizontal, 16)
    }

    private var toolDock: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(L10n.tr("clinic.tools_title"))
                    .font(.caption.weight(.heavy))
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
                            withAnimation(.spring(response: 0.28, dampingFraction: 0.65)) {
                                engine.selectTool(tool)
                            }
                        } label: {
                            VStack(spacing: 6) {
                                ZStack {
                                    if isRecommended {
                                        RoundedRectangle(cornerRadius: 20, style: .continuous)
                                            .stroke(Color.orange.opacity(recommendPulse ? 0.85 : 0.25), lineWidth: 3)
                                            .frame(width: 68, height: 60)
                                            .scaleEffect(recommendPulse ? 1.05 : 0.96)
                                    }

                                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                                        .fill(
                                            isSelected
                                                ? LinearGradient(
                                                    colors: [tool.tintColor.opacity(0.88), tool.tintColor],
                                                    startPoint: .topLeading,
                                                    endPoint: .bottomTrailing
                                                )
                                                : LinearGradient(
                                                    colors: [tool.tintColor.opacity(0.16), tool.tintColor.opacity(0.09)],
                                                    startPoint: .topLeading,
                                                    endPoint: .bottomTrailing
                                                )
                                        )
                                        .frame(width: 62, height: 54)
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 18, style: .continuous)
                                                .strokeBorder(
                                                    isSelected ? Color.white.opacity(0.55) : (isRecommended ? Color.orange : Color.clear),
                                                    lineWidth: isRecommended ? 2.2 : 1.5
                                                )
                                        )
                                        .shadow(
                                            color: isSelected ? tool.tintColor.opacity(0.36) : .clear,
                                            radius: 8,
                                            y: 4
                                        )

                                    Image(systemName: tool.symbolName)
                                        .font(.system(size: 22, weight: .bold))
                                        .foregroundStyle(isSelected ? .white : tool.tintColor)

                                    if isRecommended {
                                        Circle()
                                            .fill(Color.orange)
                                            .frame(width: 10, height: 10)
                                            .overlay(Circle().stroke(.white, lineWidth: 1.5))
                                            .offset(x: 24, y: -20)
                                    }
                                }
                                .scaleEffect(isSelected ? 1.06 : 1.0)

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
                .padding(.vertical, 6)
            }
        }
        .padding(.vertical, 10)
        .background(.white.opacity(0.95), in: RoundedRectangle(cornerRadius: 28, style: .continuous))
        .shadow(color: .black.opacity(0.08), radius: 14, y: -2)
        .padding(.horizontal, 12)
    }

    private var completionOverlay: some View {
        ZStack {
            Color.black.opacity(0.38)
                .ignoresSafeArea()

            // Celebratory storybook confetti & golden star burst!
            celebrationConfettiLayer
                .ignoresSafeArea()
                .allowsHitTesting(false)

            VStack(spacing: 16) {
                AnimalCharacterView(species: caseSpec.species, mood: .sparkling, size: 122)

                Text(L10n.tr("clinic.complete_title"))
                    .font(.title2.weight(.heavy))
                    .foregroundStyle(Color(red: 0.14, green: 0.22, blue: 0.32))

                HStack(spacing: 10) {
                    ForEach(1...3, id: \.self) { star in
                        Image(systemName: star <= engine.earnedStars ? "star.fill" : "star")
                            .font(.system(size: 32, weight: .bold))
                            .foregroundStyle(
                                star <= engine.earnedStars
                                    ? Color(red: 1.0, green: 0.78, blue: 0.14)
                                    : Color.gray.opacity(0.30)
                            )
                            .shadow(color: star <= engine.earnedStars ? Color.orange.opacity(0.35) : .clear, radius: 5, y: 2)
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
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(caseSpec.species.studioBackdropColor.opacity(0.55), in: Capsule())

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
                        .padding(.vertical, 15)
                        .background(
                            LinearGradient(
                                colors: [caseSpec.species.primaryColor, caseSpec.species.accentBadgeColor],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            in: RoundedRectangle(cornerRadius: 18, style: .continuous)
                        )
                        .shadow(color: caseSpec.species.accentBadgeColor.opacity(0.35), radius: 8, y: 4)
                }
            }
            .padding(22)
            .background(.white, in: RoundedRectangle(cornerRadius: 30, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 30, style: .continuous)
                    .strokeBorder(Color(red: 1.0, green: 0.86, blue: 0.38).opacity(0.65), lineWidth: 2)
            )
            .shadow(color: .black.opacity(0.20), radius: 24, y: 12)
            .padding(.horizontal, 24)
        }
    }

    private var celebrationConfettiLayer: some View {
        TimelineView(.animation) { timeline in
            let elapsed = max(0, timeline.date.timeIntervalSince(celebrationStart))
            Canvas { ctx, size in
                let palette: [Color] = [
                    Color(red: 1.0, green: 0.80, blue: 0.18),
                    Color(red: 0.26, green: 0.82, blue: 0.98),
                    Color(red: 1.0, green: 0.48, blue: 0.66),
                    Color(red: 0.36, green: 0.86, blue: 0.62),
                    Color(red: 0.70, green: 0.56, blue: 1.0)
                ]
                let cx = size.width * 0.5
                let cy = size.height * 0.34

                for i in 0..<36 {
                    let seed = Double(i)
                    let angle = (seed / 36.0) * .pi * 2.0 + sin(seed * 3.7) * 0.22
                    let burstSpeed = 95.0 + (seed.truncatingRemainder(dividingBy: 5.0)) * 42.0
                    let t = elapsed.truncatingRemainder(dividingBy: 3.6)
                    let x = cx + CGFloat(cos(angle) * burstSpeed * min(t, 1.3)) + CGFloat(sin(t * 2.4 + seed) * 18)
                    let y = cy + CGFloat(sin(angle) * burstSpeed * min(t, 1.1)) + CGFloat(t * t * 52.0)
                    let fade = max(0.0, min(1.0, 1.0 - (t / 3.6)))
                    let col = palette[i % palette.count].opacity(fade * 0.92)
                    let sz: CGFloat = CGFloat(6 + (i % 4) * 2)

                    if i % 3 == 0 {
                        var star = Path()
                        for p in 0..<8 {
                            let a = CGFloat(p) * .pi / 4.0 + CGFloat(t * 2.0)
                            let rad = (p % 2 == 0) ? sz * 0.95 : sz * 0.38
                            let pt = CGPoint(x: x + cos(a) * rad, y: y + sin(a) * rad)
                            if p == 0 { star.move(to: pt) } else { star.addLine(to: pt) }
                        }
                        star.closeSubpath()
                        ctx.fill(star, with: .color(col))
                    } else if i % 3 == 1 {
                        ctx.fill(Path(ellipseIn: CGRect(x: x - sz * 0.5, y: y - sz * 0.5, width: sz, height: sz)), with: .color(col))
                    } else {
                        ctx.fill(
                            Path(roundedRect: CGRect(x: x - sz * 0.6, y: y - sz * 0.3, width: sz * 1.2, height: sz * 0.6), cornerRadius: 2),
                            with: .color(col)
                        )
                    }
                }
            }
        }
    }

    private var caseBriefSheet: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    HStack(spacing: 14) {
                        AnimalCharacterView(species: caseSpec.species, mood: .curious, size: 86)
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
