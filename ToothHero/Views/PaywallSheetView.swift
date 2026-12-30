import SwiftUI

/// High-converting, Apple Kids-safe grown-up clinic upgrade & settings sheet
/// (shown only after passing the Parental Gate).
struct PaywallSheetView: View {
    @ObservedObject var store: StoreManager
    @Environment(\.dismiss) private var dismiss

    /// Highlights the 5 Pro animal friends first (starting with Crunch/Chompy Croc's 3D clay portrait!),
    /// followed by the 3 beloved free clinic buddies so parents see the entire storybook cast.
    private var showcaseCases: [DentalCaseSpec] {
        let proFirst = ClinicCatalog.cases.filter { !$0.isFree }
        let freeRest = ClinicCatalog.cases.filter(\.isFree)
        return proFirst + freeRest
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 18) {
                    // 1. Gorgeous horizontal 3D clay storybook animal friends showcase
                    animalShowcaseCarousel
                        .padding(.top, 6)

                    // 2. Clear Parent-Friendly Headline & One-Time Family Promise
                    VStack(spacing: 8) {
                        Text(L10n.tr("paywall.title"))
                            .font(.title2.weight(.heavy))
                            .foregroundStyle(Color(red: 0.12, green: 0.22, blue: 0.34))
                            .multilineTextAlignment(.center)

                        Text(L10n.tr("paywall.subtitle"))
                            .font(.subheadline.weight(.medium))
                            .foregroundStyle(Color(red: 0.32, green: 0.42, blue: 0.52))
                            .multilineTextAlignment(.center)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .padding(.horizontal, 18)

                    // 3. Visual Ecosystem Pillars (Tooth Lab + Sugar-Acid pH Lab + 2-Min Brushing Buddy)
                    HStack(spacing: 10) {
                        miniPillarCard(
                            icon: "book.pages.fill",
                            titleKey: "tab.encyclopedia",
                            gradient: [Color(red: 0.24, green: 0.68, blue: 0.96), Color(red: 0.14, green: 0.50, blue: 0.88)]
                        )
                        miniPillarCard(
                            icon: "flask.fill",
                            titleKey: "lab.tab.sugar",
                            gradient: [Color(red: 0.98, green: 0.54, blue: 0.32), Color(red: 0.90, green: 0.36, blue: 0.48)]
                        )
                        miniPillarCard(
                            icon: "timer",
                            titleKey: "tab.brush",
                            gradient: [Color(red: 0.18, green: 0.76, blue: 0.66), Color(red: 0.10, green: 0.58, blue: 0.56)]
                        )
                    }
                    .padding(.horizontal, 18)

                    // 4. Core Value Pillars Card (8 Clinical Cases + 12 Tools + One-Time Purchase + 100% Offline & Zero Ads)
                    VStack(alignment: .leading, spacing: 14) {
                        featureRow(
                            icon: "pawprint.fill",
                            colors: [Color(red: 0.14, green: 0.76, blue: 0.68), Color(red: 0.08, green: 0.58, blue: 0.54)],
                            textKey: "paywall.feat_cases"
                        )
                        featureRow(
                            icon: "viewfinder.circle.fill",
                            colors: [Color(red: 0.22, green: 0.62, blue: 0.98), Color(red: 0.14, green: 0.44, blue: 0.88)],
                            textKey: "paywall.feat_tools"
                        )
                        featureRow(
                            icon: "crown.fill",
                            colors: [Color(red: 1.0, green: 0.68, blue: 0.20), Color(red: 0.94, green: 0.44, blue: 0.18)],
                            textKey: "paywall.feat_onetime"
                        )
                        featureRow(
                            icon: "hand.raised.shield.fill",
                            colors: [Color(red: 0.28, green: 0.78, blue: 0.42), Color(red: 0.16, green: 0.62, blue: 0.34)],
                            textKey: "paywall.feat_safe"
                        )
                    }
                    .padding(16)
                    .background(
                        LinearGradient(
                            colors: [Color.white, Color(red: 0.94, green: 0.98, blue: 1.0)],
                            startPoint: .top,
                            endPoint: .bottom
                        ),
                        in: RoundedRectangle(cornerRadius: 24, style: .continuous)
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 24, style: .continuous)
                            .strokeBorder(Color(red: 0.16, green: 0.62, blue: 0.76).opacity(0.18), lineWidth: 1.5)
                    )
                    .shadow(color: Color.black.opacity(0.05), radius: 10, y: 4)
                    .padding(.horizontal, 18)

                    // 5. Purchase CTA & Restore (Apple StoreKit 2 compliant)
                    VStack(spacing: 12) {
                        if store.isProUnlocked {
                            Label(L10n.tr("paywall.already_unlocked"), systemImage: "checkmark.seal.fill")
                                .font(.headline.bold())
                                .foregroundStyle(Color(red: 0.12, green: 0.64, blue: 0.40))
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                                .background(Color(red: 0.88, green: 0.98, blue: 0.92), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                        } else {
                            Button {
                                Task { await store.purchasePro() }
                            } label: {
                                HStack(spacing: 8) {
                                    if store.isLoading {
                                        ProgressView().tint(.white)
                                    } else {
                                        Image(systemName: "sparkles")
                                            .font(.headline.bold())
                                    }
                                    Text(purchaseButtonTitle)
                                        .font(.headline.weight(.heavy))
                                }
                                .foregroundStyle(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 16)
                                .background(
                                    LinearGradient(
                                        colors: [
                                            Color(red: 0.12, green: 0.72, blue: 0.64),
                                            Color(red: 0.08, green: 0.54, blue: 0.68)
                                        ],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    ),
                                    in: RoundedRectangle(cornerRadius: 20, style: .continuous)
                                )
                                .overlay(
                                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                                        .strokeBorder(Color.white.opacity(0.35), lineWidth: 1.2)
                                )
                                .shadow(color: Color(red: 0.08, green: 0.56, blue: 0.62).opacity(0.35), radius: 12, y: 5)
                            }
                            .disabled(store.isLoading)
                        }

                        Button {
                            Task { await store.restorePurchases() }
                        } label: {
                            Text(L10n.tr("paywall.restore"))
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(Color(red: 0.14, green: 0.52, blue: 0.76))
                        }
                        .disabled(store.isLoading)

                        if let status = store.statusMessage {
                            Text(status)
                                .font(.footnote.weight(.medium))
                                .foregroundStyle(.secondary)
                                .multilineTextAlignment(.center)
                        }
                    }
                    .padding(.horizontal, 18)

                    Divider()
                        .padding(.horizontal, 24)
                        .padding(.vertical, 2)

                    // 6. Parent-gated Support & Privacy Links (kuris.cloud)
                    VStack(spacing: 10) {
                        Link(destination: URL(string: "https://kuris.cloud/toothhero/")!) {
                            Label(L10n.tr("parents.support_link"), systemImage: "questionmark.circle.fill")
                                .font(.footnote.weight(.semibold))
                        }
                        Link(destination: URL(string: "https://kuris.cloud/toothhero/privacy.html")!) {
                            Label(L10n.tr("parents.privacy_link"), systemImage: "hand.raised.fill")
                                .font(.footnote.weight(.semibold))
                        }
                        Text("support@kuris.cloud")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    .padding(.bottom, 22)
                }
            }
            .background(
                LinearGradient(
                    colors: [
                        Color(red: 0.93, green: 0.98, blue: 1.0),
                        Color(red: 1.0, green: 0.98, blue: 0.95)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()
            )
            .navigationTitle(L10n.tr("parents.zone_title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(L10n.tr("common.done")) { dismiss() }
                }
            }
        }
    }

    private var animalShowcaseCarousel: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                ForEach(showcaseCases) { spec in
                    VStack(spacing: 7) {
                        ZStack(alignment: .topTrailing) {
                            AnimalCharacterView(species: spec.species, mood: .sparkling, size: 84)

                            Text(L10n.tr(spec.isFree ? "lobby.free_badge" : "lobby.pro_badge"))
                                .font(.system(size: 9, weight: .heavy))
                                .foregroundStyle(.white)
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2.5)
                                .background(
                                    spec.isFree
                                        ? spec.species.accentBadgeColor
                                        : Color(red: 0.96, green: 0.50, blue: 0.18),
                                    in: Capsule()
                                )
                                .offset(x: 4, y: -4)
                        }

                        Text(L10n.tr(spec.nameKey))
                            .font(.caption.weight(.heavy))
                            .foregroundStyle(Color(red: 0.14, green: 0.22, blue: 0.32))
                            .lineLimit(1)

                        Text(L10n.tr(spec.titleKey))
                            .font(.system(size: 10, weight: .medium))
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                            .lineLimit(2)
                            .frame(height: 26)
                    }
                    .padding(.horizontal, 10)
                    .padding(.vertical, 10)
                    .frame(width: 112)
                    .background(
                        LinearGradient(
                            colors: [Color.white, spec.species.studioBackdropColor.opacity(0.24)],
                            startPoint: .top,
                            endPoint: .bottom
                        ),
                        in: RoundedRectangle(cornerRadius: 22, style: .continuous)
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 22, style: .continuous)
                            .strokeBorder(spec.species.primaryColor.opacity(0.32), lineWidth: 1.2)
                    )
                    .shadow(color: spec.species.accentBadgeColor.opacity(0.10), radius: 7, y: 3)
                }
            }
            .padding(.horizontal, 18)
            .padding(.vertical, 6)
        }
    }

    private func miniPillarCard(icon: String, titleKey: String, gradient: [Color]) -> some View {
        VStack(spacing: 6) {
            Image(systemName: icon)
                .font(.system(size: 18, weight: .bold))
                .foregroundStyle(.white)
                .frame(width: 38, height: 38)
                .background(
                    LinearGradient(colors: gradient, startPoint: .topLeading, endPoint: .bottomTrailing),
                    in: RoundedRectangle(cornerRadius: 12, style: .continuous)
                )
            Text(L10n.tr(titleKey))
                .font(.caption2.weight(.bold))
                .foregroundStyle(Color(red: 0.16, green: 0.24, blue: 0.34))
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .minimumScaleFactor(0.85)
        }
        .padding(.vertical, 10)
        .padding(.horizontal, 6)
        .frame(maxWidth: .infinity)
        .background(.white, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .shadow(color: .black.opacity(0.04), radius: 6, y: 2)
    }

    private var purchaseButtonTitle: String {
        if let product = store.proProduct {
            return L10n.format("paywall.buy_fmt", product.displayPrice)
        }
        return L10n.tr("paywall.buy_default")
    }

    private func featureRow(icon: String, colors: [Color], textKey: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.subheadline.bold())
                .foregroundStyle(.white)
                .frame(width: 34, height: 34)
                .background(
                    LinearGradient(colors: colors, startPoint: .topLeading, endPoint: .bottomTrailing),
                    in: RoundedRectangle(cornerRadius: 11, style: .continuous)
                )
                .shadow(color: (colors.last ?? .teal).opacity(0.28), radius: 4, y: 2)

            Text(L10n.tr(textKey))
                .font(.subheadline.weight(.medium))
                .foregroundStyle(Color(red: 0.15, green: 0.23, blue: 0.33))
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
        }
    }
}
