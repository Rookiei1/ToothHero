import SwiftUI

/// Grown-up clinic settings & one-time Pro upgrade sheet (shown only after passing Parental Gate).
struct PaywallSheetView: View {
    @ObservedObject var store: StoreManager
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 18) {
                    // Friendly animal trio header
                    HStack(spacing: -8) {
                        AnimalCharacterView(species: .croc, mood: .sparkling, size: 68)
                        AnimalCharacterView(species: .panda, mood: .sparkling, size: 84)
                        AnimalCharacterView(species: .fox, mood: .sparkling, size: 68)
                    }
                    .padding(.top, 8)

                    Text(L10n.tr("paywall.title"))
                        .font(.title2.bold())
                        .multilineTextAlignment(.center)

                    Text(L10n.tr("paywall.subtitle"))
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)

                    // Benefits card
                    VStack(alignment: .leading, spacing: 12) {
                        featureRow(icon: "pawprint.fill", color: .teal, textKey: "paywall.feat_cases")
                        featureRow(icon: "viewfinder.circle.fill", color: .blue, textKey: "paywall.feat_tools")
                        featureRow(icon: "lock.open.fill", color: .orange, textKey: "paywall.feat_onetime")
                        featureRow(icon: "hand.raised.shield.fill", color: .green, textKey: "paywall.feat_safe")
                    }
                    .padding(16)
                    .background(Color(red: 0.95, green: 0.98, blue: 1.0), in: RoundedRectangle(cornerRadius: 20))

                    if store.isProUnlocked {
                        Label(L10n.tr("paywall.already_unlocked"), systemImage: "checkmark.seal.fill")
                            .font(.headline.bold())
                            .foregroundStyle(.green)
                            .padding(.vertical, 10)
                    } else {
                        Button {
                            Task { await store.purchasePro() }
                        } label: {
                            HStack {
                                if store.isLoading {
                                    ProgressView().tint(.white)
                                }
                                Text(purchaseButtonTitle)
                                    .font(.headline.bold())
                            }
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 15)
                            .background(Color(red: 0.12, green: 0.65, blue: 0.58), in: RoundedRectangle(cornerRadius: 18))
                        }
                        .disabled(store.isLoading)
                    }

                    Button {
                        Task { await store.restorePurchases() }
                    } label: {
                        Text(L10n.tr("paywall.restore"))
                            .font(.subheadline.weight(.semibold))
                    }
                    .disabled(store.isLoading)

                    if let status = store.statusMessage {
                        Text(status)
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                    }

                    Divider().padding(.vertical, 4)

                    // Parents & Support links (safely inside parent-gated sheet)
                    VStack(spacing: 10) {
                        Link(destination: URL(string: "https://kuris.cloud/toothhero/")!) {
                            Label(L10n.tr("parents.support_link"), systemImage: "questionmark.circle")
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
                    .padding(.bottom, 16)
                }
                .padding(.horizontal, 20)
            }
            .navigationTitle(L10n.tr("parents.zone_title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(L10n.tr("common.done")) { dismiss() }
                }
            }
        }
    }

    private var purchaseButtonTitle: String {
        if let product = store.proProduct {
            return L10n.format("paywall.buy_fmt", product.displayPrice)
        }
        return L10n.tr("paywall.buy_default")
    }

    private func featureRow(icon: String, color: Color, textKey: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.headline)
                .foregroundStyle(.white)
                .frame(width: 32, height: 32)
                .background(color, in: Circle())
            Text(L10n.tr(textKey))
                .font(.subheadline.weight(.medium))
                .foregroundStyle(Color(red: 0.16, green: 0.24, blue: 0.34))
            Spacer()
        }
    }
}
