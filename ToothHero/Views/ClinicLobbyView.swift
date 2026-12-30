import SwiftUI

/// Friendly animal dental clinic waiting room where kids choose a patient to help.
struct ClinicLobbyView: View {
    @ObservedObject var progressStore: ProgressStore
    @ObservedObject var storeManager: StoreManager

    @State private var selectedCase: DentalCaseSpec? = nil
    @State private var showParentalGate = false
    @State private var showParentsSheet = false

    private let columns = [
        GridItem(.flexible(), spacing: 14),
        GridItem(.flexible(), spacing: 14)
    ]

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                heroBanner

                LazyVGrid(columns: columns, spacing: 14) {
                    ForEach(ClinicCatalog.cases) { spec in
                        patientCard(spec)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 24)
            }
            .padding(.top, 8)
        }
        .background(
            LinearGradient(
                colors: [
                    Color(red: 0.93, green: 0.98, blue: 1.0),
                    Color(red: 1.0, green: 0.98, blue: 0.94)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
        )
        .navigationTitle(L10n.tr("lobby.title"))
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Button {
                    progressStore.soundEnabled.toggle()
                    SoundEffectsEngine.shared.isEnabled = progressStore.soundEnabled
                } label: {
                    Image(systemName: progressStore.soundEnabled ? "speaker.wave.2.fill" : "speaker.slash.fill")
                        .foregroundStyle(Color(red: 0.14, green: 0.56, blue: 0.80))
                }
                .accessibilityLabel(L10n.tr("lobby.toggle_sound"))
            }

            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    showParentalGate = true
                } label: {
                    Label(L10n.tr("parents.button"), systemImage: "lock.shield")
                        .font(.caption.bold())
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
    }

    private var heroBanner: some View {
        HStack(spacing: 14) {
            VStack(alignment: .leading, spacing: 6) {
                Text(L10n.tr("lobby.welcome_title"))
                    .font(.title3.bold())
                    .foregroundStyle(Color(red: 0.12, green: 0.24, blue: 0.36))
                Text(L10n.tr("lobby.welcome_subtitle"))
                    .font(.footnote)
                    .foregroundStyle(Color(red: 0.28, green: 0.38, blue: 0.48))

                HStack(spacing: 12) {
                    Label("\(progressStore.totalStars) / \(progressStore.maxPossibleStars)", systemImage: "star.fill")
                        .font(.caption.bold())
                        .foregroundStyle(Color(red: 0.88, green: 0.56, blue: 0.08))
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(Color(red: 1.0, green: 0.94, blue: 0.78), in: Capsule())

                    Label("\(progressStore.completedCasesCount) / \(ClinicCatalog.cases.count)", systemImage: "checkmark.seal.fill")
                        .font(.caption.bold())
                        .foregroundStyle(Color(red: 0.12, green: 0.62, blue: 0.52))
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(Color(red: 0.86, green: 0.97, blue: 0.94), in: Capsule())
                }
                .padding(.top, 2)
            }
            Spacer(minLength: 0)
            AnimalCharacterView(species: .dino, mood: .sparkling, size: 78)
        }
        .padding(16)
        .background(.white, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
        .shadow(color: .black.opacity(0.05), radius: 8, y: 3)
        .padding(.horizontal, 16)
    }

    private func patientCard(_ spec: DentalCaseSpec) -> some View {
        let unlocked = storeManager.isCaseUnlocked(spec)
        let stars = progressStore.stars(for: spec.id)

        return Button {
            if unlocked {
                selectedCase = spec
            } else {
                showParentalGate = true
            }
        } label: {
            VStack(spacing: 8) {
                HStack {
                    Text("#\(spec.order)")
                        .font(.caption2.bold())
                        .foregroundStyle(.secondary)
                    Spacer()
                    if !unlocked {
                        Label(L10n.tr("lobby.pro_badge"), systemImage: "lock.fill")
                            .font(.caption2.bold())
                            .foregroundStyle(.white)
                            .padding(.horizontal, 7)
                            .padding(.vertical, 3)
                            .background(Color.orange, in: Capsule())
                    } else if stars > 0 {
                        HStack(spacing: 2) {
                            ForEach(1...3, id: \.self) { i in
                                Image(systemName: i <= stars ? "star.fill" : "star")
                                    .font(.caption2)
                                    .foregroundStyle(i <= stars ? Color(red: 1.0, green: 0.76, blue: 0.14) : Color.gray.opacity(0.3))
                            }
                        }
                    } else {
                        Text(L10n.tr("lobby.free_badge"))
                            .font(.caption2.bold())
                            .foregroundStyle(spec.species.accentBadgeColor)
                            .padding(.horizontal, 7)
                            .padding(.vertical, 3)
                            .background(spec.species.accentBadgeColor.opacity(0.14), in: Capsule())
                    }
                }

                AnimalCharacterView(
                    species: spec.species,
                    mood: stars > 0 ? .sparkling : .curious,
                    size: 82
                )
                .opacity(unlocked ? 1.0 : 0.78)

                Text(L10n.tr(spec.nameKey))
                    .font(.subheadline.bold())
                    .foregroundStyle(Color(red: 0.14, green: 0.22, blue: 0.32))
                    .lineLimit(1)

                Text(L10n.tr(spec.titleKey))
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                    .frame(minHeight: 30)
            }
            .padding(12)
            .frame(maxWidth: .infinity)
            .background(.white, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .stroke(unlocked ? spec.species.primaryColor.opacity(0.35) : Color.gray.opacity(0.16), lineWidth: 1.5)
            )
            .shadow(color: .black.opacity(0.04), radius: 6, y: 2)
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
