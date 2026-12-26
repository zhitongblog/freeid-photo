import Foundation

/// Pure, UI-free definition of the optional one-time tip tiers and supporter state.
///
/// Matches SoloMD's sponsorship system: all three tiers unlock the exact same
/// `✨ Supporter` badge — there are no locked features, no subscriptions, and no
/// tiered perks. Keeping this model in `FreeIDCore` lets `swift test` cover all
/// catalog, merge, and persistence behavior without a live App Store.
public enum SupporterTier: String, CaseIterable, Identifiable, Codable, Sendable {
    case coffee
    case meal
    case feast

    public var id: String { productID }

    public var productID: String {
        switch self {
        case .coffee: return "com.freeidphoto.tip.coffee"
        case .meal:   return "com.freeidphoto.tip.meal"
        case .feast:  return "com.freeidphoto.tip.feast"
        }
    }

    public var icon: String {
        switch self {
        case .coffee: return "☕"
        case .meal:   return "🍜"
        case .feast:  return "🚀"
        }
    }

    public var defaultPriceZh: String {
        switch self {
        case .coffee: return "¥8"
        case .meal:   return "¥28"
        case .feast:  return "¥68"
        }
    }

    public var defaultPriceEn: String {
        switch self {
        case .coffee: return "$0.99"
        case .meal:   return "$2.99"
        case .feast:  return "$9.99"
        }
    }

    public static let productIDs: Set<String> = Set(allCases.map(\.productID))

    public static func from(productID: String) -> SupporterTier? {
        allCases.first { $0.productID == productID }
    }
}

/// Persisted supporter entitlement snapshot.
public struct SupporterRecord: Equatable, Codable, Sendable {
    public static let defaultsIDsKey = "freeidphoto.supporter.purchasedIDs.v1"
    public static let defaultsActiveKey = "freeidphoto.supporter.active.v1"
    public static let defaultsUpdatedAtKey = "freeidphoto.supporter.updatedAt.v1"

    public let active: Bool
    public let purchasedIDs: [String]
    public let updatedAt: Date?

    public init(active: Bool, purchasedIDs: [String], updatedAt: Date? = nil) {
        let validSorted = Array(Set(purchasedIDs).intersection(SupporterTier.productIDs)).sorted()
        self.purchasedIDs = validSorted
        self.active = active || !validSorted.isEmpty
        self.updatedAt = updatedAt
    }

    public static let empty = SupporterRecord(active: false, purchasedIDs: [], updatedAt: nil)

    public func hasPurchased(_ tier: SupporterTier) -> Bool {
        purchasedIDs.contains(tier.productID)
    }

    /// Merges newly verified or restored product IDs, ignoring unknown IDs.
    /// Returns `self` unchanged if no valid new IDs were added and `active` is unchanged.
    public func merging<S: Sequence>(incomingIDs: S, now: Date = Date()) -> SupporterRecord where S.Element == String {
        let validIncoming = Set(incomingIDs).intersection(SupporterTier.productIDs)
        guard !validIncoming.isEmpty else { return self }
        let merged = Set(purchasedIDs).union(validIncoming)
        return SupporterRecord(active: true, purchasedIDs: Array(merged), updatedAt: now)
    }

    /// Loads a `SupporterRecord` from a `UserDefaults` store.
    public static func load(from defaults: UserDefaults) -> SupporterRecord {
        let ids = defaults.stringArray(forKey: defaultsIDsKey) ?? []
        let active = defaults.bool(forKey: defaultsActiveKey)
        let ts = defaults.object(forKey: defaultsUpdatedAtKey) as? Double
        return SupporterRecord(
            active: active,
            purchasedIDs: ids,
            updatedAt: ts.map { Date(timeIntervalSince1970: $0) }
        )
    }

    /// Saves this `SupporterRecord` to a `UserDefaults` store.
    public func save(to defaults: UserDefaults) {
        defaults.set(purchasedIDs, forKey: Self.defaultsIDsKey)
        defaults.set(active, forKey: Self.defaultsActiveKey)
        if let updatedAt {
            defaults.set(updatedAt.timeIntervalSince1970, forKey: Self.defaultsUpdatedAtKey)
        } else {
            defaults.removeObject(forKey: Self.defaultsUpdatedAtKey)
        }
    }
}
