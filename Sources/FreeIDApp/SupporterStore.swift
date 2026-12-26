import Foundation
import StoreKit
import FreeIDCore

extension SupporterTier {
    var title: Loc8 {
        switch self {
        case .coffee: return S.tipCoffeeTitle
        case .meal:   return S.tipMealTitle
        case .feast:  return S.tipFeastTitle
        }
    }

    var desc: Loc8 {
        switch self {
        case .coffee: return S.tipCoffeeDesc
        case .meal:   return S.tipMealDesc
        case .feast:  return S.tipFeastDesc
        }
    }

    var defaultPrice: String {
        BrandLang.current == .zh || BrandLang.current == .zhTW ? defaultPriceZh : defaultPriceEn
    }
}

/// Manages optional one-time tips via StoreKit 2 and the permanent `✨ Supporter` badge.
@MainActor
@Observable
final class SupporterStore {
    static let shared = SupporterStore()

    enum PurchaseOutcome: Equatable {
        case purchased
        case restored
        case cancelled
        case pending
        case unavailable(String)
        case failed(String)
    }

    private(set) var productsByID: [String: Product] = [:]
    private(set) var record: SupporterRecord = .empty
    private(set) var isLoadingProducts: Bool = false
    private(set) var purchasingProductID: String?
    private(set) var isRestoring: Bool = false

    var isSupporter: Bool { record.active }
    var purchasedIDs: Set<String> { Set(record.purchasedIDs) }

    @ObservationIgnored private var updatesTask: Task<Void, Never>?

    private init() {
        loadPersistedState()
        startTransactionListener()
        Task { await refreshEntitlements() }
    }

    deinit {
        updatesTask?.cancel()
    }

    func displayTitle(for tier: SupporterTier) -> String {
        if let name = productsByID[tier.productID]?.displayName.trimmingCharacters(in: .whitespacesAndNewlines),
           !name.isEmpty {
            return name
        }
        return tier.title.t
    }

    func displayDescription(for tier: SupporterTier) -> String {
        if let desc = productsByID[tier.productID]?.description.trimmingCharacters(in: .whitespacesAndNewlines),
           !desc.isEmpty {
            return desc
        }
        return tier.desc.t
    }

    func displayPrice(for tier: SupporterTier) -> String {
        if let price = productsByID[tier.productID]?.displayPrice.trimmingCharacters(in: .whitespacesAndNewlines),
           !price.isEmpty {
            return price
        }
        return tier.defaultPrice
    }

    func hasPurchased(_ tier: SupporterTier) -> Bool {
        record.hasPurchased(tier)
    }

    func loadProducts() async {
        guard !isLoadingProducts else { return }
        isLoadingProducts = true
        defer { isLoadingProducts = false }
        do {
            let fetched = try await Product.products(for: SupporterTier.productIDs)
            var next = productsByID
            for product in fetched {
                next[product.id] = product
            }
            productsByID = next
        } catch {
            // Keep default localized labels/prices when offline or before ASC approval.
        }
    }

    func purchase(_ tier: SupporterTier) async -> PurchaseOutcome {
        guard purchasingProductID == nil, !isRestoring else { return .cancelled }
        purchasingProductID = tier.productID
        defer { purchasingProductID = nil }

        if productsByID[tier.productID] == nil {
            await loadProducts()
        }
        guard let product = productsByID[tier.productID] else {
            return .unavailable(S.supportUnavailable.t)
        }

        do {
            let result = try await product.purchase()
            switch result {
            case .success(let verification):
                let transaction = try checkVerified(verification)
                recordPurchases([transaction.productID])
                await transaction.finish()
                return .purchased
            case .userCancelled:
                return .cancelled
            case .pending:
                return .pending
            @unknown default:
                return .cancelled
            }
        } catch {
            return .failed(error.localizedDescription)
        }
    }

    func restore() async -> Result<Bool, Error> {
        guard purchasingProductID == nil, !isRestoring else { return .success(isSupporter) }
        isRestoring = true
        defer { isRestoring = false }
        do {
            try await AppStore.sync()
            await refreshEntitlements()
            loadPersistedState()
            return .success(isSupporter)
        } catch {
            return .failure(error)
        }
    }

    func refreshEntitlements() async {
        var found: Set<String> = []
        for await result in Transaction.currentEntitlements {
            if case .verified(let transaction) = result,
               SupporterTier.productIDs.contains(transaction.productID),
               transaction.revocationDate == nil {
                found.insert(transaction.productID)
            }
        }
        if !found.isEmpty {
            recordPurchases(found)
        }
    }

    private func startTransactionListener() {
        updatesTask = Task(priority: .background) { [weak self] in
            for await result in Transaction.updates {
                guard case .verified(let transaction) = result else { continue }
                if SupporterTier.productIDs.contains(transaction.productID),
                   transaction.revocationDate == nil {
                    self?.recordPurchases([transaction.productID])
                }
                await transaction.finish()
            }
        }
    }

    private func checkVerified<T>(_ result: VerificationResult<T>) throws -> T {
        switch result {
        case .unverified(_, let error):
            throw error
        case .verified(let safe):
            return safe
        }
    }

    private func loadPersistedState() {
        let local = SupporterRecord.load(from: .standard)

        let cloud = NSUbiquitousKeyValueStore.default
        let cloudIDs = (cloud.array(forKey: SupporterRecord.defaultsIDsKey) as? [String]) ?? []
        let cloudActive = cloud.bool(forKey: SupporterRecord.defaultsActiveKey)

        let combined = SupporterRecord(
            active: record.active || local.active || cloudActive,
            purchasedIDs: record.purchasedIDs + local.purchasedIDs + cloudIDs,
            updatedAt: local.updatedAt ?? record.updatedAt
        )
        record = combined
    }

    private func recordPurchases(_ ids: Set<String>) {
        let next = record.merging(incomingIDs: ids)
        guard next != record else { return }
        record = next
        persistState()
    }

    private func persistState() {
        record.save(to: .standard)

        let cloud = NSUbiquitousKeyValueStore.default
        cloud.set(record.purchasedIDs, forKey: SupporterRecord.defaultsIDsKey)
        cloud.set(record.active, forKey: SupporterRecord.defaultsActiveKey)
        cloud.synchronize()
    }
}
