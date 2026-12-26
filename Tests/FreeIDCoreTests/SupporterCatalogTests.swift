import XCTest
@testable import FreeIDCore

final class SupporterCatalogTests: XCTestCase {

    private var suiteName: String!
    private var defaults: UserDefaults!

    override func setUp() {
        super.setUp()
        suiteName = "com.freeidphoto.tests.supporter.\(UUID().uuidString)"
        defaults = UserDefaults(suiteName: suiteName)!
    }

    override func tearDown() {
        if let suiteName {
            defaults.removePersistentDomain(forName: suiteName)
        }
        defaults = nil
        suiteName = nil
        super.tearDown()
    }

    func testAllThreeTiersHaveUniqueProductIDsAndDefaults() {
        let tiers = SupporterTier.allCases
        XCTAssertEqual(tiers.count, 3)
        XCTAssertEqual(SupporterTier.productIDs.count, 3)
        for tier in tiers {
            XCTAssertTrue(tier.productID.hasPrefix("com.freeidphoto.tip."))
            XCTAssertFalse(tier.icon.isEmpty)
            XCTAssertFalse(tier.defaultPriceZh.isEmpty)
            XCTAssertFalse(tier.defaultPriceEn.isEmpty)
            XCTAssertEqual(SupporterTier.from(productID: tier.productID), tier)
        }
        XCTAssertNil(SupporterTier.from(productID: "com.freeidphoto.unknown"))
    }

    func testEmptyRecordIsInactive() {
        let record = SupporterRecord.empty
        XCTAssertFalse(record.active)
        XCTAssertTrue(record.purchasedIDs.isEmpty)
        XCTAssertNil(record.updatedAt)
        for tier in SupporterTier.allCases {
            XCTAssertFalse(record.hasPurchased(tier))
        }
    }

    func testMergingValidIDsActivatesSupporterAndDeduplicates() {
        let t1 = Date(timeIntervalSince1970: 1_700_000_000)
        let first = SupporterRecord.empty.merging(
            incomingIDs: [SupporterTier.coffee.productID, SupporterTier.coffee.productID],
            now: t1
        )
        XCTAssertTrue(first.active)
        XCTAssertEqual(first.purchasedIDs, [SupporterTier.coffee.productID])
        XCTAssertTrue(first.hasPurchased(.coffee))
        XCTAssertFalse(first.hasPurchased(.meal))
        XCTAssertEqual(first.updatedAt, t1)

        let t2 = Date(timeIntervalSince1970: 1_700_000_500)
        let second = first.merging(
            incomingIDs: [SupporterTier.feast.productID, SupporterTier.meal.productID],
            now: t2
        )
        XCTAssertTrue(second.active)
        XCTAssertEqual(second.purchasedIDs, [
            SupporterTier.coffee.productID,
            SupporterTier.feast.productID,
            SupporterTier.meal.productID,
        ])
        XCTAssertEqual(second.updatedAt, t2)
    }

    func testMergingUnknownIDsIsNoOp() {
        let untouched = SupporterRecord.empty.merging(incomingIDs: ["com.example.fake", ""])
        XCTAssertEqual(untouched, .empty)
        XCTAssertFalse(untouched.active)
    }

    func testInitFiltersUnknownIDsButPreservesExplicitActiveFlag() {
        let record = SupporterRecord(active: true, purchasedIDs: ["bad-id"])
        XCTAssertTrue(record.active)
        XCTAssertTrue(record.purchasedIDs.isEmpty)
    }

    func testCodableRoundTrip() throws {
        let ts = Date(timeIntervalSince1970: 1_700_001_000)
        let original = SupporterRecord(
            active: true,
            purchasedIDs: [SupporterTier.meal.productID, SupporterTier.coffee.productID],
            updatedAt: ts
        )
        let data = try JSONEncoder().encode(original)
        let decoded = try JSONDecoder().decode(SupporterRecord.self, from: data)
        XCTAssertEqual(decoded, original)
    }

    func testUserDefaultsPersistenceRoundTrip() {
        XCTAssertEqual(SupporterRecord.load(from: defaults), .empty)

        let ts = Date(timeIntervalSince1970: 1_700_002_000)
        let saved = SupporterRecord.empty.merging(
            incomingIDs: [SupporterTier.feast.productID],
            now: ts
        )
        saved.save(to: defaults)

        let loaded = SupporterRecord.load(from: defaults)
        XCTAssertTrue(loaded.active)
        XCTAssertEqual(loaded.purchasedIDs, [SupporterTier.feast.productID])
        XCTAssertEqual(loaded.updatedAt?.timeIntervalSince1970 ?? 0, ts.timeIntervalSince1970, accuracy: 0.001)
    }
}
