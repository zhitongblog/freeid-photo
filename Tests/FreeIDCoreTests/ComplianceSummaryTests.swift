import XCTest
@testable import FreeIDCore

final class ComplianceSummaryTests: XCTestCase {

    func testBuildTextEnglishIncludesCoreFieldsAndChecklist() throws {
        let lib = try SpecLibrary.bundled()
        let spec = try XCTUnwrap(lib.spec(id: "us-passport"))
        let report = ComplianceReport(specID: spec.id, checks: [
            CheckResult(
                id: "headHeight",
                title: LocalizedText(en: "Head height", zh: "头高"),
                status: .pass,
                detail: LocalizedText(en: "30.0 mm (25–35 mm)", zh: "30.0 mm (25–35 mm)")
            ),
            CheckResult(
                id: "background",
                title: LocalizedText(en: "Background", zh: "背景"),
                status: .warn,
                detail: LocalizedText(en: "Natural background recommended", zh: "建议实拍白底")
            ),
        ])

        let text = ComplianceSummary.buildText(
            spec: spec, report: report, byteCount: 48 * 1024, languageCode: "en")

        XCTAssertTrue(text.contains("us-passport"))
        XCTAssertTrue(text.contains("51 × 51 mm"))
        XCTAssertTrue(text.contains("602 × 602 px"))
        XCTAssertTrue(text.contains("300 DPI"))
        XCTAssertTrue(text.contains("48.0 KB"))
        XCTAssertTrue(text.contains("Strict"))
        XCTAssertTrue(text.contains(spec.lastVerified))
        XCTAssertTrue(text.contains(spec.officialSourceURL))
        XCTAssertTrue(text.contains("1/2 passed"))
        XCTAssertTrue(text.contains("✓ Head height"))
        XCTAssertTrue(text.contains("! Background"))
    }

    func testBuildTextChineseIncludesTargetRangeAndAllowedPolicy() throws {
        let lib = try SpecLibrary.bundled()
        let spec = try XCTUnwrap(lib.spec(id: "cn-cet"))

        let text = ComplianceSummary.buildText(
            spec: spec, report: nil, byteCount: 55 * 1024, languageCode: "zh-Hans")

        XCTAssertTrue(text.contains("cn-cet"))
        XCTAssertTrue(text.contains("大学英语四六级报名照"))
        XCTAssertTrue(text.contains("55.0 KB"))
        XCTAssertTrue(text.contains("20–100 KB"))
        XCTAssertTrue(text.contains("允许"))
        XCTAssertTrue(text.contains("2026-12-26"))
        XCTAssertTrue(text.contains("https://cet.neea.edu.cn/"))
    }

    func testBuildTextHandlesNilReportAndNilByteCount() throws {
        let lib = try SpecLibrary.bundled()
        let spec = try XCTUnwrap(lib.spec(id: "sg-visa"))

        let text = ComplianceSummary.buildText(
            spec: spec, report: nil, byteCount: nil, languageCode: "en")

        XCTAssertTrue(text.contains("sg-visa"))
        XCTAssertTrue(text.contains("Target file size: 10–60 KB"))
        XCTAssertFalse(text.contains("Checklist:"))
    }
}
