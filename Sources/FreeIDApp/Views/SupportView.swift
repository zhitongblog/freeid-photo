import SwiftUI
import FreeIDCore

/// Voluntary tip jar modeled after SoloMD's sponsorship system.
///
/// Uses StoreKit 2 exclusively (no external payment links) and states clearly that
/// every feature in FreeID Photo stays unlocked regardless of whether the user tips.
struct SupportView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var store = SupporterStore.shared
    @State private var feedbackMessage: String?
    @State private var feedbackIsError = false

    private var accentColor: Color { Color(red: 0.48, green: 0.49, blue: 0.97) }

    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient(
                    colors: [Color(red: 0.04, green: 0.05, blue: 0.12),
                             Color(red: 0.08, green: 0.06, blue: 0.19)],
                    startPoint: .top, endPoint: .bottom
                )
                .ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 16) {
                        badgeBanner
                        tierList

                        if let feedbackMessage {
                            Text(feedbackMessage)
                                .font(.footnote.weight(.medium))
                                .foregroundStyle(feedbackIsError ? Color.red.opacity(0.95) : Color.white)
                                .multilineTextAlignment(.center)
                                .frame(maxWidth: .infinity)
                                .padding(.horizontal, 14)
                                .padding(.vertical, 10)
                                .background(
                                    (feedbackIsError ? Color.red : accentColor).opacity(0.18),
                                    in: RoundedRectangle(cornerRadius: 12)
                                )
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke((feedbackIsError ? Color.red : accentColor).opacity(0.45), lineWidth: 1)
                                )
                        }

                        footerSection
                    }
                    .padding(.horizontal, 18)
                    .padding(.vertical, 16)
                }
            }
            .navigationTitle(S.supportTitle.t)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(Brand.done.t) { dismiss() }
                        .tint(.white)
                }
            }
            .toolbarColorScheme(.dark, for: .navigationBar)
            .task {
                await store.loadProducts()
            }
        }
    }

    private var badgeBanner: some View {
        VStack(spacing: 10) {
            HStack(spacing: 6) {
                Text("✨")
                    .font(.subheadline)
                Text(store.isSupporter ? S.supportBadgeName.t : S.supportBadgePending.t)
                    .font(.subheadline.weight(.semibold))
            }
            .foregroundStyle(store.isSupporter ? .white : .white.opacity(0.9))
            .padding(.horizontal, 14)
            .padding(.vertical, 6)
            .background {
                if store.isSupporter {
                    Capsule().fill(Brand.gradient)
                } else {
                    Capsule().fill(Color.white.opacity(0.10))
                }
            }
            .overlay(
                Capsule()
                    .stroke(store.isSupporter ? Color.clear : Color.white.opacity(0.22), lineWidth: 1)
            )

            Text(store.isSupporter ? S.supportBadgeActiveBody.t : S.supportVoluntaryBody.t)
                .font(.footnote)
                .foregroundStyle(.white.opacity(0.8))
                .multilineTextAlignment(.center)
                .lineSpacing(3)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, 16)
        .padding(.vertical, 18)
        .background(
            store.isSupporter ? accentColor.opacity(0.14) : Color.white.opacity(0.06),
            in: RoundedRectangle(cornerRadius: 16)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(
                    store.isSupporter ? accentColor.opacity(0.55) : Color.white.opacity(0.16),
                    style: StrokeStyle(lineWidth: 1, dash: store.isSupporter ? [] : [5, 4])
                )
        )
    }

    private var tierList: some View {
        VStack(spacing: 12) {
            ForEach(SupporterTier.allCases) { tier in
                let owned = store.hasPurchased(tier)
                let busy = store.purchasingProductID == tier.id
                let disabled = store.purchasingProductID != nil || store.isRestoring

                Button {
                    Task { await handlePurchase(tier) }
                } label: {
                    HStack(spacing: 12) {
                        Text(tier.icon)
                            .font(.title2)
                            .frame(width: 42, height: 42)
                            .background(Color.white.opacity(0.09), in: RoundedRectangle(cornerRadius: 11))

                        VStack(alignment: .leading, spacing: 4) {
                            HStack(spacing: 6) {
                                Text(store.displayTitle(for: tier))
                                    .font(.subheadline.weight(.semibold))
                                    .foregroundStyle(.white)
                                Text(owned ? "✓ \(S.supportTierOwned.t)" : "✨ \(S.supportTierBadgeTag.t)")
                                    .font(.caption2.weight(.medium))
                                    .foregroundStyle(owned ? Color.green.opacity(0.95) : Color.white.opacity(0.85))
                                    .padding(.horizontal, 7)
                                    .padding(.vertical, 2)
                                    .background(
                                        (owned ? Color.green : accentColor).opacity(0.24),
                                        in: Capsule()
                                    )
                            }
                            Text(store.displayDescription(for: tier))
                                .font(.caption)
                                .foregroundStyle(.white.opacity(0.7))
                                .multilineTextAlignment(.leading)
                                .fixedSize(horizontal: false, vertical: true)
                        }

                        Spacer(minLength: 4)

                        Group {
                            if busy {
                                ProgressView()
                                    .tint(.white)
                            } else {
                                Text(store.displayPrice(for: tier))
                                    .font(.subheadline.weight(.semibold))
                                    .foregroundStyle(.white)
                            }
                        }
                        .frame(minWidth: 58, minHeight: 32)
                        .padding(.horizontal, 8)
                        .background(Brand.gradient, in: RoundedRectangle(cornerRadius: 9))
                    }
                    .padding(14)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color.white.opacity(0.07), in: RoundedRectangle(cornerRadius: 14))
                    .overlay(
                        RoundedRectangle(cornerRadius: 14)
                            .stroke(owned ? accentColor.opacity(0.55) : Color.white.opacity(0.14), lineWidth: 1)
                    )
                }
                .buttonStyle(.plain)
                .disabled(disabled)
                .opacity(disabled && !busy ? 0.65 : 1)
            }
        }
    }

    private var footerSection: some View {
        VStack(spacing: 10) {
            Text(S.supportFootnote.t)
                .font(.caption2)
                .foregroundStyle(.white.opacity(0.55))
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)

            Button {
                Task { await handleRestore() }
            } label: {
                Text(store.isRestoring ? S.supportRestoring.t : S.supportRestore.t)
                    .font(.footnote.weight(.medium))
                    .foregroundStyle(Color(red: 0.62, green: 0.72, blue: 1.0))
                    .padding(.horizontal, 14)
                    .padding(.vertical, 6)
            }
            .disabled(store.purchasingProductID != nil || store.isRestoring)
        }
        .padding(.top, 4)
        .padding(.bottom, 10)
    }

    private func handlePurchase(_ tier: SupporterTier) async {
        feedbackMessage = nil
        switch await store.purchase(tier) {
        case .purchased, .restored:
            feedbackIsError = false
            feedbackMessage = S.supportThanks.t
        case .pending:
            feedbackIsError = false
            feedbackMessage = S.supportPending.t
        case .unavailable(let msg):
            feedbackIsError = true
            feedbackMessage = msg
        case .failed(let msg):
            feedbackIsError = true
            feedbackMessage = S.supportFailedPrefix.t + msg
        case .cancelled:
            break
        }
    }

    private func handleRestore() async {
        feedbackMessage = nil
        switch await store.restore() {
        case .success(let active):
            if active {
                feedbackIsError = false
                feedbackMessage = S.supportRestored.t
            } else {
                feedbackIsError = true
                feedbackMessage = S.supportNoHistory.t
            }
        case .failure(let error):
            feedbackIsError = true
            feedbackMessage = S.supportRestoreFailedPrefix.t + error.localizedDescription
        }
    }
}
