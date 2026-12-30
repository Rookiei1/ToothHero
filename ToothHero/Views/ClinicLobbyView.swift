import SwiftUI

/// Friendly Pixar-storybook animal dental clinic waiting room where kids choose a patient to help.
struct ClinicLobbyView: View {
    @ObservedObject var progressStore: ProgressStore
    @ObservedObject var storeManager: StoreManager

    @State private var selectedCase: DentalCaseSpec? = nil
    @State private var showParentalGate = false
    @State private var showParentsSheet = false
    @State private var floatAccent = false

    private let columns = [
        GridItem(.flexible(), spacing: 14),
        GridItem(.flexible(), spacing: 14)
    ]

    var body: some View {
        ScrollView {
            VStack(spacing: 18) {
                heroBanner

                LazyVGrid(columns: columns, spacing: 16) {
                    ForEach(ClinicCatalog.cases) { spec in
                        patientCard(spec)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 28)
            }
            .padding(.top, 10)
        }
        .background(storybookBackground)
        .navigationTitle(L10n.tr("lobby.title"))
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Button {
                    progressStore.soundEnabled.toggle()
                    SoundEffectsEngine.shared.isEnabled = progressStore.soundEnabled
                } label: {
                    Image(systemName: progressStore.soundEnabled ? "speaker.wave.2.fill" : "speaker.slash.fill")
                        .foregroundStyle(Color(red: 0.12, green: 0.56, blue: 0.78))
                }
                .accessibilityLabel(L10n.tr("lobby.toggle_sound"))
            }

            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    showParentalGate = true
                } label: {
                    Label(L10n.tr("parents.button"), systemImage: "lock.shield.fill")
                        .font(.caption.bold())
                        .foregroundStyle(Color(red: 0.14, green: 0.52, blue: 0.76))
                }
            }
        }
        .navigationDestination(item: $selectedCase) { spec in
            ClinicRoomView(caseSpec: spec, progressStore: progressStore)
        }
        .sheet(isPresented: $showParentalGate) {
            ParentalGateView {
                showParentsSheet = true
            }
        }
        .sheet(isPresented: $showParentsSheet) {
            PaywallSheetView(store: storeManager)
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 2.8).repeatForever(autoreverses: true)) {
                floatAccent = true
            }
        }
    }

    private var storybookBackground: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(red: 0.90, green: 0.97, blue: 1.0),
                    Color(red: 0.98, green: 0.97, blue: 0.93),
                    Color(red: 1.0, green: 0.95, blue: 0.91)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            // Soft floating storybook pastel clouds/bubbles
            Circle()
                .fill(Color(red: 0.72, green: 0.93, blue: 0.96).opacity(0.28))
                .frame(width: 220, height: 220)
                .blur(radius: 26)
                .offset(x: -130, y: -260)

            Circle()
                .fill(Color(red: 1.0, green: 0.85, blue: 0.72).opacity(0.26))
                .frame(width: 240, height: 240)
                .blur(radius: 28)
                .offset(x: 150, y: 180)
        }
        .ignoresSafeArea()
    }

    private var heroBanner: some View {
        ZStack {
            // Warm glossy storybook hero card
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [
                            Color.white,
                            Color(red: 0.93, green: 0.99, blue: 0.97),
                            Color(red: 0.99, green: 0.97, blue: 0.91)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 28, style: .continuous)
                        .strokeBorder(
                            LinearGradient(
                                colors: [Color.white, Color(red: 0.44, green: 0.80, blue: 0.68).opacity(0.35)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 2
                        )
                )
                .shadow(color: Color(red: 0.16, green: 0.56, blue: 0.52).opacity(0.14), radius: 16, x: 0, y: 8)
                .shadow(color: Color.black.opacity(0.04), radius: 4, x: 0, y: 2)

            HStack(spacing: 14) {
                VStack(alignment: .leading, spacing: 7) {
                    Text(L10n.tr("lobby.welcome_title"))
                        .font(.title3.weight(.heavy))
                        .foregroundStyle(Color(red: 0.11, green: 0.24, blue: 0.35))

                    Text(L10n.tr("lobby.welcome_subtitle"))
                        .font(.footnote.weight(.medium))
                        .foregroundStyle(Color(red: 0.28, green: 0.39, blue: 0.49))
                        .fixedSize(horizontal: false, vertical: true)

                    HStack(spacing: 8) {
                        Label("\(progressStore.totalStars) / \(progressStore.maxPossibleStars)", systemImage: "star.fill")
                            .font(.caption.bold())
                            .foregroundStyle(Color(red: 0.82, green: 0.48, blue: 0.04))
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background(
                                LinearGradient(
                                    colors: [Color(red: 1.0, green: 0.96, blue: 0.80), Color(red: 1.0, green: 0.90, blue: 0.66)],
                                    startPoint: .top,
                                    endPoint: .bottom
                                ),
                                in: Capsule()
                            )
                            .shadow(color: Color.orange.opacity(0.16), radius: 4, y: 2)

                        Label("\(progressStore.completedCasesCount) / \(ClinicCatalog.cases.count)", systemImage: "checkmark.seal.fill")
                            .font(.caption.bold())
                            .foregroundStyle(Color(red: 0.08, green: 0.54, blue: 0.46))
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background(
                                LinearGradient(
                                    colors: [Color(red: 0.86, green: 0.99, blue: 0.94), Color(red: 0.74, green: 0.95, blue: 0.88)],
                                    startPoint: .top,
                                    endPoint: .bottom
                                ),
                                in: Capsule()
                            )
                            .shadow(color: Color.teal.opacity(0.16), radius: 4, y: 2)
                    }
                    .padding(.top, 2)
                }

                Spacer(minLength: 0)

                ZStack {
                    Image(systemName: "sparkle")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundStyle(Color(red: 1.0, green: 0.78, blue: 0.18))
                        .offset(x: -44, y: floatAccent ? -38 : -32)
                    Image(systemName: "sparkle")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundStyle(Color(red: 0.24, green: 0.78, blue: 0.95))
                        .offset(x: 42, y: floatAccent ? 34 : 28)

                    AnimalCharacterView(species: .dino, mood: .sparkling, size: 94)
                }
            }
            .padding(16)
        }
        .padding(.horizontal, 16)
    }

    private func patientCard(_ spec: DentalCaseSpec) -> some View {
        let unlocked = storeManager.isCaseUnlocked(spec)
        let stars = progressStore.stars(for: spec.id)
        let isHealed = stars > 0

        return Button {
            if unlocked {
                selectedCase = spec
            } else {
                showParentalGate = true
            }
        } label: {
            VStack(spacing: 10) {
                // Top badge row
                HStack(spacing: 4) {
                    Text("#\(spec.order)")
                        .font(.caption2.weight(.heavy))
                        .foregroundStyle(spec.species.accentBadgeColor.opacity(0.85))
                        .padding(.horizontal, 7)
                        .padding(.vertical, 3)
                        .background(spec.species.studioBackdropColor.opacity(0.55), in: Capsule())

                    Spacer(minLength: 2)

                    if !unlocked {
                        HStack(spacing: 3) {
                            Image(systemName: "lock.fill")
                                .font(.system(size: 9, weight: .bold))
                            Text(L10n.tr("lobby.pro_badge"))
                                .font(.caption2.bold())
                        }
                        .foregroundStyle(.white)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3.5)
                        .background(
                            LinearGradient(
                                colors: [Color(red: 1.0, green: 0.62, blue: 0.20), Color(red: 0.95, green: 0.42, blue: 0.24)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            in: Capsule()
                        )
                        .shadow(color: Color.orange.opacity(0.32), radius: 4, y: 2)
                    } else if isHealed {
                        HStack(spacing: 2) {
                            ForEach(1...3, id: \.self) { i in
                                Image(systemName: i <= stars ? "star.fill" : "star")
                                    .font(.system(size: 11, weight: .bold))
                                    .foregroundStyle(i <= stars ? Color(red: 1.0, green: 0.75, blue: 0.12) : Color.gray.opacity(0.28))
                            }
                        }
                        .padding(.horizontal, 6)
                        .padding(.vertical, 3)
                        .background(Color(red: 1.0, green: 0.96, blue: 0.82), in: Capsule())
                    } else {
                        Text(L10n.tr("lobby.free_badge"))
                            .font(.caption2.bold())
                            .foregroundStyle(spec.species.accentBadgeColor)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 3.5)
                            .background(spec.species.accentBadgeColor.opacity(0.14), in: Capsule())
                    }
                }

                // Lush 3D Storybook Portrait Showcase Stage
                ZStack {
                    RoundedRectangle(cornerRadius: 24, style: .continuous)
                        .fill(
                            RadialGradient(
                                colors: [
                                    spec.species.studioBackdropColor.opacity(0.60),
                                    spec.species.studioBackdropColor.opacity(0.16)
                                ],
                                center: .center,
                                startRadius: 10,
                                endRadius: 72
                            )
                        )
                        .frame(height: 118)

                    AnimalCharacterView(
                        species: spec.species,
                        mood: isHealed ? .sparkling : .curious,
                        size: 104
                    )
                    .opacity(unlocked ? 1.0 : 0.92)

                    if isHealed {
                        Image(systemName: "sparkles")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundStyle(Color(red: 1.0, green: 0.76, blue: 0.14))
                            .offset(x: 46, y: -44)
                    }
                }

                VStack(spacing: 3) {
                    Text(L10n.tr(spec.nameKey))
                        .font(.subheadline.weight(.heavy))
                        .foregroundStyle(Color(red: 0.13, green: 0.21, blue: 0.31))
                        .lineLimit(1)

                    Text(L10n.tr(spec.titleKey))
                        .font(.caption.weight(.medium))
                        .foregroundStyle(Color(red: 0.36, green: 0.44, blue: 0.54))
                        .multilineTextAlignment(.center)
                        .lineLimit(2)
                        .frame(minHeight: 30)
                }
            }
            .padding(12)
            .frame(maxWidth: .infinity)
            .background(
                LinearGradient(
                    colors: [
                        Color.white,
                        isHealed ? Color(red: 0.99, green: 0.98, blue: 0.93) : Color.white
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                ),
                in: RoundedRectangle(cornerRadius: 26, style: .continuous)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 26, style: .continuous)
                    .strokeBorder(
                        unlocked
                            ? (isHealed ? Color(red: 1.0, green: 0.80, blue: 0.28).opacity(0.65) : spec.species.primaryColor.opacity(0.38))
                            : Color(red: 0.98, green: 0.72, blue: 0.40).opacity(0.42),
                        lineWidth: isHealed ? 2.0 : 1.5
                    )
            )
            .shadow(color: spec.species.accentBadgeColor.opacity(unlocked ? 0.12 : 0.08), radius: 12, x: 0, y: 6)
            .shadow(color: Color.black.opacity(0.03), radius: 3, x: 0, y: 1)
        }
        .buttonStyle(.plain)
    }
}

extension DentalCaseSpec: Hashable {
    static func == (lhs: DentalCaseSpec, rhs: DentalCaseSpec) -> Bool {
        lhs.id == rhs.id
    }

    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
}
