#if canImport(CoreImage) && canImport(Vision)
import XCTest
import CoreGraphics
import ImageIO
@testable import FreeIDCore

/// The print sheet is what a photo lab actually prints, so its physical geometry has to be
/// exact: wrong pixel dimensions at the spec's DPI and the lab prints ID photos at the wrong
/// size, which is invisible on screen and only discovered after paying for the prints.
final class PrintSheetTests: XCTestCase {

    private let pipeline = ExportPipeline()

    /// A 25×35mm 一寸 at 300dpi — the most common sheet subject.
    private func oneInchSpec() throws -> PhotoSpec {
        let lib = try SpecLibrary.bundled()
        return try XCTUnwrap(lib.spec(id: "cn-1inch"))
    }

    private func solidPhoto(_ spec: PhotoSpec) -> CGImage {
        let ctx = CGContext(data: nil, width: spec.pixelWidth, height: spec.pixelHeight,
                            bitsPerComponent: 8, bytesPerRow: 0,
                            space: CGColorSpaceCreateDeviceRGB(),
                            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
        ctx.setFillColor(CGColor(red: 0.2, green: 0.4, blue: 0.8, alpha: 1))
        ctx.fill(CGRect(x: 0, y: 0, width: spec.pixelWidth, height: spec.pixelHeight))
        return ctx.makeImage()!
    }

    /// Each paper must come out at its true physical size in pixels at the spec's DPI:
    /// 6×4in → 1800×1200, 7×5in → 2100×1500, A4 → 2480×3508.
    func testSheetPixelSizeMatchesPaperAtSpecDPI() throws {
        let spec = try oneInchSpec()
        let photo = solidPhoto(spec)
        let expected: [ExportPipeline.PrintPaper: (Int, Int)] = [
            .fourBySix: (1800, 1200),
            .lSize: (1500, 1051),
            .fiveBySeven: (2100, 1500),
            .a4: (2480, 3508),
        ]
        for (paper, size) in expected {
            let sheet = try XCTUnwrap(pipeline.printSheet(photo: photo, spec: spec, paper: paper))
            XCTAssertEqual(sheet.image.width, size.0, "\(paper) width")
            XCTAssertEqual(sheet.image.height, size.1, "\(paper) height")
        }
    }

    /// The advertised copy count must be what actually gets drawn — it's the number the user
    /// picks the paper on.
    func testCopyCountMatchesWhatFits() throws {
        let spec = try oneInchSpec()
        let photo = solidPhoto(spec)
        for paper in ExportPipeline.PrintPaper.allCases {
            let sheet = try XCTUnwrap(pipeline.printSheet(photo: photo, spec: spec, paper: paper))
            XCTAssertEqual(sheet.copies, pipeline.copiesPerSheet(spec: spec, paper: paper))
            XCTAssertGreaterThan(sheet.copies, 0)
        }
        // A 一寸 on 4×6 is the canonical case: 5 across, 2 down.
        XCTAssertEqual(pipeline.copiesPerSheet(spec: spec, paper: .fourBySix), 10)
    }

    /// The block of photos is centred, so the leftover paper is split evenly instead of
    /// piling onto two edges. Checked by confirming the margins on opposite edges match.
    func testPhotoBlockIsCentred() throws {
        let spec = try oneInchSpec()
        let sheet = try XCTUnwrap(
            pipeline.printSheet(photo: solidPhoto(spec), spec: spec, paper: .fourBySix))
        let img = sheet.image
        let width = img.width, height = img.height
        let bytesPerRow = width * 4
        var pixels = [UInt8](repeating: 0, count: bytesPerRow * height)
        let ctx = CGContext(data: &pixels, width: width, height: height, bitsPerComponent: 8,
                            bytesPerRow: bytesPerRow, space: CGColorSpaceCreateDeviceRGB(),
                            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
        ctx.draw(img, in: CGRect(x: 0, y: 0, width: width, height: height))

        /// Is this pixel part of a photo (the blue fill), rather than paper or a cut line?
        func isPhoto(x: Int, y: Int) -> Bool {
            let i = y * bytesPerRow + x * 4
            return pixels[i] < 128 && pixels[i + 2] > 128
        }
        // Bounding box over the whole sheet, not a single scan line: a mid-height row can
        // fall in the gap between two rows of photos and find nothing.
        var minX = width, maxX = -1, minY = height, maxY = -1
        for y in 0..<height {
            for x in 0..<width where isPhoto(x: x, y: y) {
                minX = min(minX, x); maxX = max(maxX, x)
                minY = min(minY, y); maxY = max(maxY, y)
            }
        }
        XCTAssertGreaterThanOrEqual(maxX, 0, "no photo pixels found on the sheet")

        let leftMargin = minX
        let rightMargin = width - 1 - maxX
        let topMargin = minY
        let bottomMargin = height - 1 - maxY
        // Allow a couple of pixels for the integer split and the hairline cut guides.
        XCTAssertLessThanOrEqual(abs(leftMargin - rightMargin), 3, "horizontal margins differ")
        XCTAssertLessThanOrEqual(abs(topMargin - bottomMargin), 3, "vertical margins differ")
    }

    func testJPEGEnforcesMinAndMaxKBLimitsAndStaysDecodable() throws {
        let spec = PhotoSpec.custom(widthMM: 25, heightMM: 35, dpi: 300, minKB: 45, maxKB: 80)
        let img = solidPhoto(spec)
        let data = try pipeline.jpegData(img, spec: spec)
        XCTAssertGreaterThanOrEqual(data.count, 45 * 1024, "must pad above minKB")
        XCTAssertLessThanOrEqual(data.count, 80 * 1024, "must stay within maxKB")

        // Verify ImageIO decodes the padded JPEG cleanly with original pixel dimensions and DPI.
        let src = try XCTUnwrap(CGImageSourceCreateWithData(data as CFData, nil))
        let decoded = try XCTUnwrap(CGImageSourceCreateImageAtIndex(src, 0, nil))
        XCTAssertEqual(decoded.width, spec.pixelWidth)
        XCTAssertEqual(decoded.height, spec.pixelHeight)
        let props = try XCTUnwrap(CGImageSourceCopyPropertiesAtIndex(src, 0, nil) as? [CFString: Any])
        XCTAssertEqual(props[kCGImagePropertyDPIWidth] as? Int, 300)
    }

    func testPortraitRetouchBrightensImageOnlyOnAllowedSpecs() throws {
        let cn = try oneInchSpec()
        let us = try XCTUnwrap(try SpecLibrary.bundled().spec(id: "us-passport"))
        let base = solidPhoto(cn) // mid-tone blue/slate fill

        let retouchedCI = pipeline.applyPortraitRetouch(
            CIImage(cgImage: base), brightnessBoost: 0.18, skinSmoothing: 0.6)
        let ctx = CIContext()
        let retouchedCG = try XCTUnwrap(ctx.createCGImage(retouchedCI, from: retouchedCI.extent))
        XCTAssertEqual(retouchedCG.width, base.width)
        XCTAssertEqual(retouchedCG.height, base.height)

        func meanChannelSum(_ img: CGImage) -> Int {
            var px = [UInt8](repeating: 0, count: 4)
            let c = CGContext(data: &px, width: 1, height: 1, bitsPerComponent: 8, bytesPerRow: 4,
                              space: CGColorSpaceCreateDeviceRGB(),
                              bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
            c.draw(img, in: CGRect(x: 0, y: 0, width: 1, height: 1))
            return Int(px[0]) + Int(px[1]) + Int(px[2])
        }
        XCTAssertGreaterThan(meanChannelSum(retouchedCG), meanChannelSum(base))

        // On a strict spec (US), passing brightness/smoothing leaves pixels untouched.
        let m = FaceMetrics(
            imageWidth: base.width, imageHeight: base.height, faceCount: 1,
            crownY: 0.15, chinY: 0.70, eyeLineY: 0.42, faceCenterX: 0.5,
            rollDegrees: 0, yawDegrees: 0, pitchDegrees: 0,
            eyesOpen: true, mouthClosed: true, neutralExpression: true,
            backgroundUniformity: 0.95, backgroundMeanHex: "#FFFFFF",
            glassesDetected: false, glareOnGlasses: false, brightness: 0.5)
        let strictPlain = try pipeline.export(image: base, spec: us, metrics: m)
        let strictWithSliders = try pipeline.export(
            image: base, spec: us, metrics: m,
            options: .init(brightnessBoost: 0.20, skinSmoothing: 0.8))
        XCTAssertEqual(meanChannelSum(strictPlain), meanChannelSum(strictWithSliders))
    }

    func testPrintSheetPDFProducesValidExactSizeDocument() throws {
        let spec = try oneInchSpec()
        let photo = solidPhoto(spec)
        let pdfData = try XCTUnwrap(pipeline.printSheetPDF(photo: photo, spec: spec, paper: .lSize))
        XCTAssertGreaterThan(pdfData.count, 500)
        XCTAssertEqual(String(decoding: pdfData.prefix(5), as: UTF8.self), "%PDF-")

        let provider = try XCTUnwrap(CGDataProvider(data: pdfData as CFData))
        let doc = try XCTUnwrap(CGPDFDocument(provider))
        XCTAssertEqual(doc.numberOfPages, 1)
        let page = try XCTUnwrap(doc.page(at: 1))
        let box = page.getBoxRect(.mediaBox)
        // L-size 127×89mm in PDF points (72 pt/in)
        XCTAssertEqual(box.width, 127.0 * 72.0 / 25.4, accuracy: 0.5)
        XCTAssertEqual(box.height, 89.0 * 72.0 / 25.4, accuracy: 0.5)
    }

    func testStraightenPreservesDimensions() throws {
        let spec = try oneInchSpec()
        let base = solidPhoto(spec)
        let leveled = try XCTUnwrap(pipeline.straighten(base, rollDegrees: 4.5, pivotX: 0.5, pivotY: 0.4))
        XCTAssertEqual(leveled.width, base.width)
        XCTAssertEqual(leveled.height, base.height)
    }

    func testCutGuideStylesRenderDifferently() throws {
        let spec = try oneInchSpec()
        let photo = solidPhoto(spec)
        let solid = try XCTUnwrap(pipeline.printSheet(
            photo: photo, spec: spec, paper: .fourBySix, cutStyle: .solid))
        let dashed = try XCTUnwrap(pipeline.printSheet(
            photo: photo, spec: spec, paper: .fourBySix, cutStyle: .dashed))
        let none = try XCTUnwrap(pipeline.printSheet(
            photo: photo, spec: spec, paper: .fourBySix, cutStyle: .none))

        func countGrayGuidePixels(_ img: CGImage) -> Int {
            let w = img.width, h = img.height
            let bpr = w * 4
            var px = [UInt8](repeating: 0, count: bpr * h)
            let c = CGContext(data: &px, width: w, height: h, bitsPerComponent: 8, bytesPerRow: bpr,
                              space: CGColorSpaceCreateDeviceRGB(),
                              bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
            c.draw(img, in: CGRect(x: 0, y: 0, width: w, height: h))
            var count = 0
            for y in 0..<h {
                for x in 0..<w {
                    let i = y * bpr + x * 4
                    let r = Int(px[i]), g = Int(px[i + 1]), b = Int(px[i + 2])
                    if r > 140 && r < 230 && abs(r - g) < 5 && abs(g - b) < 5 {
                        count += 1
                    }
                }
            }
            return count
        }

        let solidCount = countGrayGuidePixels(solid.image)
        let dashedCount = countGrayGuidePixels(dashed.image)
        let noneCount = countGrayGuidePixels(none.image)

        XCTAssertEqual(noneCount, 0, "none style must not draw any cut guide pixels")
        XCTAssertGreaterThan(dashedCount, 0, "dashed style must draw cut guide pixels")
        XCTAssertGreaterThan(solidCount, dashedCount, "solid style must draw more pixels than dashed")
    }

    func testGapMMClampsAndAffectsCopyCount() throws {
        let spec = try oneInchSpec()
        // Clamping negative gapMM to 0 yields the same count as 0.
        XCTAssertEqual(
            pipeline.copiesPerSheet(spec: spec, paper: .fourBySix, gapMM: -5),
            pipeline.copiesPerSheet(spec: spec, paper: .fourBySix, gapMM: 0)
        )
        // Clamping excessive gapMM to 8 yields the same count as 8.
        XCTAssertEqual(
            pipeline.copiesPerSheet(spec: spec, paper: .fourBySix, gapMM: 50),
            pipeline.copiesPerSheet(spec: spec, paper: .fourBySix, gapMM: 8)
        )
        // Large gap reduces how many photos fit on a 4×6 sheet compared to tight gap.
        let tight = pipeline.copiesPerSheet(spec: spec, paper: .fourBySix, gapMM: 0)
        let wide = pipeline.copiesPerSheet(spec: spec, paper: .fourBySix, gapMM: 8)
        XCTAssertGreaterThanOrEqual(tight, wide)
    }

    func testMemoLabelDrawsOutsidePhotoGridAndInPDF() throws {
        let spec = try oneInchSpec()
        let photo = solidPhoto(spec)
        let withoutMemo = try XCTUnwrap(pipeline.printSheet(
            photo: photo, spec: spec, paper: .fourBySix, cutStyle: .none, memoText: nil))
        let withMemo = try XCTUnwrap(pipeline.printSheet(
            photo: photo, spec: spec, paper: .fourBySix, cutStyle: .none, memoText: "CN 1-inch • 25x35mm"))

        func hasDarkTextInBottomMargin(_ img: CGImage) -> Bool {
            let w = img.width, h = img.height
            let bpr = w * 4
            var px = [UInt8](repeating: 0, count: bpr * h)
            let c = CGContext(data: &px, width: w, height: h, bitsPerComponent: 8, bytesPerRow: bpr,
                              space: CGColorSpaceCreateDeviceRGB(),
                              bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
            c.draw(img, in: CGRect(x: 0, y: 0, width: w, height: h))
            // Bottom 50px band in top-down buffer coordinates.
            for y in (h - 50)..<h {
                for x in 0..<w {
                    let i = y * bpr + x * 4
                    let r = Int(px[i]), g = Int(px[i + 1]), b = Int(px[i + 2])
                    // Subtle gray text (not pure white paper and not blue photo).
                    if r < 200 && g < 200 && b < 200 && abs(r - b) < 15 {
                        return true
                    }
                }
            }
            return false
        }

        XCTAssertFalse(hasDarkTextInBottomMargin(withoutMemo.image))
        XCTAssertTrue(hasDarkTextInBottomMargin(withMemo.image))

        let pdfWithMemo = try XCTUnwrap(pipeline.printSheetPDF(
            photo: photo, spec: spec, paper: .lSize,
            gapMM: 2.0, cutStyle: .dashed, memoText: "CN 1-inch • 25x35mm"))
        XCTAssertEqual(String(decoding: pdfWithMemo.prefix(5), as: UTF8.self), "%PDF-")
        let provider = try XCTUnwrap(CGDataProvider(data: pdfWithMemo as CFData))
        let doc = try XCTUnwrap(CGPDFDocument(provider))
        XCTAssertEqual(doc.numberOfPages, 1)
    }
}
#endif
