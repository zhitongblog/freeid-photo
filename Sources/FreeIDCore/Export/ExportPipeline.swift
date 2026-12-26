#if canImport(CoreImage) && canImport(Vision)
import Foundation
import CoreImage
import CoreGraphics
import CoreText
import Vision
import ImageIO
import UniformTypeIdentifiers

/// Turns a captured photo into a spec-compliant output image: crop + align to the spec's
/// head/eye geometry, optional background replacement and subtle portrait tone/smoothing
/// (only when the spec's edit policy allows it), resize to the exact pixel dimensions, and
/// optionally lay copies onto a print sheet. All on-device, all Core Image.
public struct ExportPipeline: Sendable {

    public init() {}

    public enum ExportError: Error, CustomStringConvertible {
        case renderFailed
        case backgroundForbidden
        case encodeFailed
        public var description: String {
            switch self {
            case .renderFailed: return "image render failed"
            case .backgroundForbidden: return "this spec forbids digital background replacement"
            case .encodeFailed: return "image encoding failed"
            }
        }
    }

    public struct Options: Sendable, Equatable {
        /// Replace the background with a solid color. Rejected for `.strict` specs.
        public var replaceBackground: Bool
        /// Background color as #RRGGBB to composite behind the subject. When nil, the spec's
        /// own `background.hex` is used. Lets the user pick white / blue / red / gray.
        public var backgroundHex: String?
        /// Gentle exposure/brightness lift (-0.25 ... +0.25). Applied only on `.allowed` specs.
        public var brightnessBoost: Double
        /// Natural skin-texture smoothing (0.0 ... 1.0) that preserves eye/brow/hair detail.
        /// Applied only on `.allowed` specs.
        public var skinSmoothing: Double
        /// Automatically level minor head/camera roll (0.8°...12°) around the eye center.
        public var autoLevel: Bool
        /// Optional user fine-tuning of crop zoom & offset from the result screen.
        public var cropAdjustment: ExportGeometry.CropAdjustment

        public init(
            replaceBackground: Bool = false,
            backgroundHex: String? = nil,
            brightnessBoost: Double = 0.0,
            skinSmoothing: Double = 0.0,
            autoLevel: Bool = true,
            cropAdjustment: ExportGeometry.CropAdjustment = .identity
        ) {
            self.replaceBackground = replaceBackground
            self.backgroundHex = backgroundHex
            self.brightnessBoost = brightnessBoost
            self.skinSmoothing = skinSmoothing
            self.autoLevel = autoLevel
            self.cropAdjustment = cropAdjustment
        }
    }

    private let context = CIContext(options: [.useSoftwareRenderer: false])

    /// Produce the final, spec-sized photo from a source image and its metrics.
    public func export(
        image cg: CGImage, spec: PhotoSpec, metrics: FaceMetrics, options: Options = .init()
    ) throws -> CGImage {
        if options.replaceBackground && spec.digitalEditPolicy == .strict {
            throw ExportError.backgroundForbidden
        }
        let targetW = spec.pixelWidth, targetH = spec.pixelHeight

        // Optional auto-leveling for subtle head/camera tilt (0.8°...12°). Pure geometric
        // rotation around the eye midpoint — safe for both strict and allowed specs.
        let leveledCG: CGImage
        if options.autoLevel, abs(metrics.rollDegrees) >= 0.8, abs(metrics.rollDegrees) <= 12.0,
           let rotated = straighten(cg, rollDegrees: metrics.rollDegrees,
                                    pivotX: metrics.faceCenterX, pivotY: metrics.eyeLineY) {
            leveledCG = rotated
        } else {
            leveledCG = cg
        }

        // Optional subject retouching (brightness + subtle skin smoothing) — ONLY when the
        // destination country allows digital editing, and applied to the foreground BEFORE
        // compositing onto the solid background so a pure #FFFFFF backdrop never shifts grey
        // or blows out when the user adjusts brightness!
        let sourceCG: CGImage
        if spec.digitalEditPolicy == .allowed,
           (abs(options.brightnessBoost) > 0.001 || options.skinSmoothing > 0.001) {
            let retouched = applyPortraitRetouch(
                CIImage(cgImage: leveledCG),
                brightnessBoost: options.brightnessBoost,
                skinSmoothing: options.skinSmoothing)
            guard let rendered = context.createCGImage(retouched, from: retouched.extent) else {
                throw ExportError.renderFailed
            }
            sourceCG = rendered
        } else {
            sourceCG = leveledCG
        }

        // Background-replaced path: replace the background on the WHOLE source, then place it on
        // a color canvas using the IDEAL (unclamped) crop. Areas the source doesn't cover are
        // filled with the same background color — that's what gives proper top/bottom/side
        // whitespace even when the source is a tight headshot.
        if options.replaceBackground {
            let hex = options.backgroundHex ?? spec.background.hex
            let replaced = try replaceBackground(of: sourceCG, originalForMask: leveledCG, with: hex)
            guard let baseCG = context.createCGImage(replaced, from: replaced.extent) else {
                throw ExportError.renderFailed
            }
            let rect = ExportGeometry.idealCropRect(
                imageWidth: sourceCG.width, imageHeight: sourceCG.height,
                spec: spec, metrics: metrics, adjustment: options.cropAdjustment)
            guard let out = compose(baseCG, crop: rect, targetW: targetW, targetH: targetH, hex: hex) else {
                throw ExportError.renderFailed
            }
            return out
        }

        // Strict path (no editing) or unreplaced allowed path: crop clamped to the source, resize only.
        let rect = ExportGeometry.cropRect(
            imageWidth: sourceCG.width, imageHeight: sourceCG.height,
            spec: spec, metrics: metrics, adjustment: options.cropAdjustment)
        let ci = CIImage(cgImage: sourceCG)
        let ciCrop = CGRect(
            x: rect.x, y: Double(sourceCG.height) - rect.y - rect.height,
            width: rect.width, height: rect.height)
        var working = ci.cropped(to: ciCrop)
        working = working.transformed(by: CGAffineTransform(
            translationX: -working.extent.origin.x, y: -working.extent.origin.y))
        let sx = Double(targetW) / working.extent.width, sy = Double(targetH) / working.extent.height
        working = working.transformed(by: CGAffineTransform(scaleX: sx, y: sy))
        guard let out = context.createCGImage(
            working, from: CGRect(x: 0, y: 0, width: Double(targetW), height: Double(targetH))) else {
            throw ExportError.renderFailed
        }
        return out
    }

    /// Rotate the image by `-rollDegrees` around the normalized (top-left origin) eye pivot
    /// while preserving original canvas dimensions via edge clamping so crop math stays intact.
    public func straighten(
        _ cg: CGImage, rollDegrees: Double, pivotX: Double = 0.5, pivotY: Double = 0.5
    ) -> CGImage? {
        let w = Double(cg.width), h = Double(cg.height)
        let extent = CGRect(x: 0, y: 0, width: w, height: h)
        let px = pivotX * w
        let py = (1.0 - pivotY) * h // Core Image origin is bottom-left
        let radians = -rollDegrees * .pi / 180.0
        let transform = CGAffineTransform(translationX: px, y: py)
            .rotated(by: radians)
            .translatedBy(x: -px, y: -py)
        let rotated = CIImage(cgImage: cg)
            .clampedToExtent()
            .transformed(by: transform)
            .cropped(to: extent)
        return context.createCGImage(rotated, from: extent)
    }

    /// Subtle, studio-natural brightness and skin-texture refinement. Never plastic: mixes a
    /// gentle surface blur at low opacity and restores fine luminance micro-edges so eyes,
    /// eyelashes, brows, and hair strands stay crisp.
    public func applyPortraitRetouch(
        _ input: CIImage, brightnessBoost: Double, skinSmoothing: Double
    ) -> CIImage {
        let extent = input.extent
        var current = input

        let clampedSmooth = min(1.0, max(0.0, skinSmoothing))
        if clampedSmooth > 0.001 {
            let blurRadius = max(1.2, min(6.0, extent.width * 0.0045)) * (0.5 + 0.5 * clampedSmooth)
            if let blur = CIFilter(name: "CIGaussianBlur") {
                blur.setValue(current.clampedToExtent(), forKey: kCIInputImageKey)
                blur.setValue(blurRadius, forKey: kCIInputRadiusKey)
                if let soft = blur.outputImage?.cropped(to: extent),
                   let dissolve = CIFilter(name: "CIDissolveTransition") {
                    dissolve.setValue(current, forKey: kCIInputImageKey)
                    dissolve.setValue(soft, forKey: kCIInputTargetImageKey)
                    // Cap blend at 38% so skin pores look rested, never airbrushed/fake.
                    dissolve.setValue(clampedSmooth * 0.38, forKey: kCIInputTimeKey)
                    if let blended = dissolve.outputImage?.cropped(to: extent) {
                        current = blended
                    }
                }
            }
            if let sharpen = CIFilter(name: "CISharpenLuminance") {
                sharpen.setValue(current, forKey: kCIInputImageKey)
                sharpen.setValue(clampedSmooth * 0.32, forKey: kCIInputSharpnessKey)
                if let crisp = sharpen.outputImage?.cropped(to: extent) {
                    current = crisp
                }
            }
        }

        let clampedBri = min(0.25, max(-0.25, brightnessBoost))
        if abs(clampedBri) > 0.001 {
            if let exp = CIFilter(name: "CIExposureAdjust") {
                exp.setValue(current, forKey: kCIInputImageKey)
                exp.setValue(clampedBri * 1.1, forKey: kCIInputEVKey)
                if let out = exp.outputImage?.cropped(to: extent) {
                    current = out
                }
            }
            // Protect highlights when lifting brightness so foreheads don't clip.
            if clampedBri > 0, let hs = CIFilter(name: "CIHighlightShadowAdjust") {
                hs.setValue(current, forKey: kCIInputImageKey)
                hs.setValue(max(0.75, 1.0 - clampedBri * 0.8), forKey: "inputHighlightAmount")
                hs.setValue(min(0.35, clampedBri * 0.9), forKey: "inputShadowAmount")
                if let out = hs.outputImage?.cropped(to: extent) {
                    current = out
                }
            }
        }

        return current
    }

    /// Draw `src` onto a `hex`-filled `targetW×targetH` canvas so the (possibly out-of-bounds)
    /// crop rect maps to the full output; uncovered areas stay the background color.
    private func compose(_ src: CGImage, crop rect: ExportGeometry.PixelRect,
                         targetW: Int, targetH: Int, hex: String) -> CGImage? {
        let scale = Double(targetW) / rect.width
        let W = Double(src.width), H = Double(src.height)
        let cs = CGColorSpaceCreateDeviceRGB()
        guard let ctx = CGContext(data: nil, width: targetW, height: targetH, bitsPerComponent: 8,
                                  bytesPerRow: 0, space: cs,
                                  bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return nil }
        let rgb = ColorMath.rgb(fromHex: hex) ?? .init(r: 1, g: 1, b: 1)
        ctx.setFillColor(CGColor(red: rgb.r, green: rgb.g, blue: rgb.b, alpha: 1))
        ctx.fill(CGRect(x: 0, y: 0, width: targetW, height: targetH))
        // CGContext is bottom-left; rect is top-left. Place the whole source scaled so the crop
        // window lands on the output: crop bottom-left = (rect.x, H - rect.y - rect.height).
        let drawRect = CGRect(x: -rect.x * scale,
                              y: -(H - rect.y - rect.height) * scale,
                              width: W * scale, height: H * scale)
        ctx.interpolationQuality = .high
        ctx.draw(src, in: drawRect)
        return ctx.makeImage()
    }

    /// Composite the foreground person over a solid background color using person
    /// segmentation. Used only when the spec allows digital editing.
    public func replaceBackground(of cg: CGImage, with hex: String) throws -> CIImage {
        try replaceBackground(of: cg, originalForMask: cg, with: hex)
    }

    private func replaceBackground(of cg: CGImage, originalForMask maskSrc: CGImage, with hex: String) throws -> CIImage {
        let ci = CIImage(cgImage: cg)
        let handler = VNImageRequestHandler(cgImage: maskSrc, options: [:])
        let req = VNGeneratePersonSegmentationRequest()
        req.qualityLevel = .accurate
        req.outputPixelFormat = kCVPixelFormatType_OneComponent8
        try handler.perform([req])
        guard let mask = req.results?.first?.pixelBuffer else { return ci }

        var maskCI = CIImage(cvPixelBuffer: mask)
        // Scale the mask to the image size.
        let s = CGAffineTransform(
            scaleX: ci.extent.width / maskCI.extent.width,
            y: ci.extent.height / maskCI.extent.height)
        maskCI = maskCI.transformed(by: s)

        // Edge-halo / color-spill reduction:
        // 1) Slightly erode the outer 0.6..1.3 px of the segmentation mask so mixed background
        //    fringe pixels are pushed out before feathering.
        let erodeRadius = min(1.3, max(0.6, ci.extent.width * 0.0008))
        if let erode = CIFilter(name: "CIMorphologyMinimum") {
            erode.setValue(maskCI.clampedToExtent(), forKey: kCIInputImageKey)
            erode.setValue(erodeRadius, forKey: kCIInputRadiusKey)
            if let eroded = erode.outputImage?.cropped(to: ci.extent) {
                maskCI = eroded
            }
        }

        // 2) Subtle edge feathering (~0.12% of image width, clamped to 0.7..1.8 px) so hair and
        //    shoulder contours blend smoothly without harsh stair-stepping or halos.
        let radius = min(1.8, max(0.7, ci.extent.width * 0.0012))
        if let blur = CIFilter(name: "CIGaussianBlur") {
            blur.setValue(maskCI.clampedToExtent(), forKey: kCIInputImageKey)
            blur.setValue(radius, forKey: kCIInputRadiusKey)
            if let blurred = blur.outputImage?.cropped(to: ci.extent) {
                maskCI = blurred
            }
        }

        // 3) Slightly pull the outer transition fringe toward neutral luminance so colored-wall
        //    reflections don't leave a cyan/yellow halo against a crisp white/blue backdrop.
        var fg = ci
        if let desat = CIFilter(name: "CIColorControls") {
            desat.setValue(ci, forKey: kCIInputImageKey)
            desat.setValue(0.65, forKey: kCIInputSaturationKey)
            if let muted = desat.outputImage?.cropped(to: ci.extent),
               let coreMaskFilter = CIFilter(name: "CIMorphologyMinimum") {
                coreMaskFilter.setValue(maskCI.clampedToExtent(), forKey: kCIInputImageKey)
                coreMaskFilter.setValue(max(1.5, radius * 1.4), forKey: kCIInputRadiusKey)
                if let coreMask = coreMaskFilter.outputImage?.cropped(to: ci.extent),
                   let fringeBlend = CIFilter(name: "CIBlendWithMask") {
                    fringeBlend.setValue(ci, forKey: kCIInputImageKey)
                    fringeBlend.setValue(muted, forKey: kCIInputBackgroundImageKey)
                    fringeBlend.setValue(coreMask, forKey: kCIInputMaskImageKey)
                    if let dehalo = fringeBlend.outputImage?.cropped(to: ci.extent) {
                        fg = dehalo
                    }
                }
            }
        }

        let rgb = ColorMath.rgb(fromHex: hex) ?? .init(r: 1, g: 1, b: 1)
        let bg = CIImage(color: CIColor(red: rgb.r, green: rgb.g, blue: rgb.b))
            .cropped(to: ci.extent)

        let blend = CIFilter(name: "CIBlendWithMask")!
        blend.setValue(fg, forKey: kCIInputImageKey)
        blend.setValue(bg, forKey: kCIInputBackgroundImageKey)
        blend.setValue(maskCI, forKey: kCIInputMaskImageKey)
        return blend.outputImage ?? ci
    }

    /// Papers a photo sheet can be laid out on. The imperial sizes and L-size (89×127mm)
    /// are what drugstore/convenience-store print counters accept (Walgreens, CVS, 7-Eleven,
    /// 沖印店); A4 is for printing at home or at an office printer.
    public enum PrintPaper: String, CaseIterable, Sendable {
        case fourBySix, lSize, fiveBySeven, a4

        /// Millimetres, in the orientation the sheet is laid out in.
        public var sizeMM: (width: Double, height: Double) {
            switch self {
            case .fourBySix:   return (152.4, 101.6)   // 6×4 in, landscape
            case .lSize:       return (127.0, 89.0)    // Japan / East Asia L-size (89×127mm), landscape
            case .fiveBySeven: return (177.8, 127.0)   // 7×5 in, landscape
            case .a4:          return (210.0, 297.0)   // A4, portrait
            }
        }
    }

    /// Cut-guide line style drawn around each photo cell on a print sheet.
    public enum CutGuideStyle: String, CaseIterable, Identifiable, Sendable {
        case solid
        case dashed
        case none

        public var id: String { rawValue }
    }

    /// Generate a print-ready single-page PDF sized in exact physical points (72 pt/in) so
    /// home printers, AirPrint, and convenience-store kiosks print at true 1:1 dimensions.
    public func printSheetPDF(
        photo: CGImage, spec: PhotoSpec, paper: PrintPaper,
        gapMM: Double = 2.0, cutStyle: CutGuideStyle = .solid, memoText: String? = nil
    ) -> Data? {
        let size = paper.sizeMM
        let ptPerMM = 72.0 / 25.4
        let pageW = size.width * ptPerMM
        let pageH = size.height * ptPerMM
        var mediaBox = CGRect(x: 0, y: 0, width: pageW, height: pageH)

        let data = NSMutableData()
        guard let consumer = CGDataConsumer(data: data as CFMutableData),
              let ctx = CGContext(consumer: consumer, mediaBox: &mediaBox, nil) else {
            return nil
        }

        let clampedGapMM = min(8.0, max(0.0, gapMM))
        let cellW = spec.outputSize.widthMM * ptPerMM
        let cellH = spec.outputSize.heightMM * ptPerMM
        let gap = clampedGapMM * ptPerMM
        let cols = max(1, Int(((pageW + gap) / (cellW + gap)).rounded(.down)))
        let rows = max(1, Int(((pageH + gap) / (cellH + gap)).rounded(.down)))

        let trimmedMemo = memoText?.trimmingCharacters(in: .whitespacesAndNewlines)
        let hasMemo = !(trimmedMemo?.isEmpty ?? true)
        let memoFontSize: CGFloat = 6.5
        let memoReserve: Double = hasMemo ? 12.0 : 0.0

        let usedW = Double(cols) * cellW + Double(cols - 1) * gap
        let usedH = Double(rows) * cellH + Double(rows - 1) * gap
        let originX = max(0, (pageW - usedW) / 2)
        var originY = max(0, (pageH - usedH) / 2)
        if hasMemo && originY < memoReserve && (pageH - usedH) >= memoReserve {
            originY = memoReserve + (pageH - usedH - memoReserve) / 2
        }

        ctx.beginPDFPage(nil)
        ctx.setFillColor(CGColor(red: 1, green: 1, blue: 1, alpha: 1))
        ctx.fill(mediaBox)
        ctx.interpolationQuality = .high

        if cutStyle != .none {
            ctx.setStrokeColor(CGColor(red: 0.72, green: 0.72, blue: 0.72, alpha: 1))
            ctx.setLineWidth(0.5)
            if cutStyle == .dashed {
                ctx.setLineDash(phase: 0, lengths: [3.0, 2.5])
            } else {
                ctx.setLineDash(phase: 0, lengths: [])
            }
        }

        for r in 0..<rows {
            for c in 0..<cols {
                let cell = CGRect(
                    x: originX + Double(c) * (cellW + gap),
                    y: originY + Double(r) * (cellH + gap),
                    width: cellW, height: cellH)
                ctx.draw(photo, in: cell)
                if cutStyle != .none {
                    ctx.stroke(cell.insetBy(dx: -0.25, dy: -0.25))
                }
            }
        }

        if let memo = trimmedMemo, !memo.isEmpty, originY >= 8.0 {
            drawMemoLabel(
                memo, in: ctx, pageWidth: pageW, bottomBandHeight: originY, fontSize: memoFontSize)
        }

        ctx.endPDFPage()
        ctx.closePDF()
        return data as Data
    }

    /// Lay copies of `photo` onto `paper` at the spec's DPI, and report how many fit.
    /// Returns nil if the sheet can't be rendered.
    public func printSheet(
        photo: CGImage, spec: PhotoSpec, paper: PrintPaper,
        gapMM: Double = 2.0, cutStyle: CutGuideStyle = .solid, memoText: String? = nil
    ) -> (image: CGImage, copies: Int)? {
        let size = paper.sizeMM
        guard let sheet = printSheet(photo: photo, spec: spec,
                                     paperWidthMM: size.width, paperHeightMM: size.height,
                                     gapMM: gapMM, cutStyle: cutStyle, memoText: memoText)
        else { return nil }
        return (sheet, copiesPerSheet(spec: spec, paper: paper, gapMM: gapMM))
    }

    /// How many spec-sized photos fit on `paper`. Same tiling math as `printSheet`, kept
    /// pure so the UI can show the count before spending time rendering the sheet.
    public func copiesPerSheet(spec: PhotoSpec, paper: PrintPaper, gapMM: Double = 2.0) -> Int {
        let size = paper.sizeMM
        let pxPerMM = Double(spec.dpi) / 25.4
        let sheetW = Int((size.width * pxPerMM).rounded())
        let sheetH = Int((size.height * pxPerMM).rounded())
        let clampedGapMM = min(8.0, max(0.0, gapMM))
        let gap = Int((clampedGapMM * pxPerMM).rounded())
        let cols = max(1, (sheetW + gap) / (spec.pixelWidth + gap))
        let rows = max(1, (sheetH + gap) / (spec.pixelHeight + gap))
        return cols * rows
    }

    /// Lay multiple copies of the photo onto a print sheet at the spec's DPI.
    /// `paperWidthMM`/`paperHeightMM` default to a 6x4 inch print.
    public func printSheet(
        photo: CGImage, spec: PhotoSpec,
        paperWidthMM: Double = 152.4, paperHeightMM: Double = 101.6,
        gapMM: Double = 2.0, cutStyle: CutGuideStyle = .solid, memoText: String? = nil
    ) -> CGImage? {
        let dpi = Double(spec.dpi)
        let pxPerMM = dpi / 25.4
        let pxPerPt = dpi / 72.0
        let sheetW = Int((paperWidthMM * pxPerMM).rounded())
        let sheetH = Int((paperHeightMM * pxPerMM).rounded())
        let cellW = spec.pixelWidth, cellH = spec.pixelHeight
        let clampedGapMM = min(8.0, max(0.0, gapMM))
        let gap = Int((clampedGapMM * pxPerMM).rounded())

        let cs = CGColorSpaceCreateDeviceRGB()
        guard let ctx = CGContext(
            data: nil, width: sheetW, height: sheetH, bitsPerComponent: 8,
            bytesPerRow: 0, space: cs, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)
        else { return nil }
        ctx.setFillColor(CGColor(red: 1, green: 1, blue: 1, alpha: 1))
        ctx.fill(CGRect(x: 0, y: 0, width: sheetW, height: sheetH))

        let cols = max(1, (sheetW + gap) / (cellW + gap))
        let rows = max(1, (sheetH + gap) / (cellH + gap))

        let trimmedMemo = memoText?.trimmingCharacters(in: .whitespacesAndNewlines)
        let hasMemo = !(trimmedMemo?.isEmpty ?? true)
        let memoFontSize = CGFloat(6.5 * pxPerPt)
        let memoReserve = hasMemo ? Int((12.0 * pxPerPt).rounded()) : 0

        // Centre the block of photos. Laying it out from one corner piles all the leftover
        // paper onto the opposite two edges, which is harder to cut and reads as a mistake.
        let usedW = cols * cellW + (cols - 1) * gap
        let usedH = rows * cellH + (rows - 1) * gap
        let originX = max(0, (sheetW - usedW) / 2)
        var originY = max(0, (sheetH - usedH) / 2)
        if hasMemo && originY < memoReserve && (sheetH - usedH) >= memoReserve {
            originY = memoReserve + (sheetH - usedH - memoReserve) / 2
        }

        if cutStyle != .none {
            ctx.setStrokeColor(CGColor(red: 0.72, green: 0.72, blue: 0.72, alpha: 1))
            ctx.setLineWidth(1)
            if cutStyle == .dashed {
                ctx.setLineDash(phase: 0, lengths: [3.0 * pxPerPt, 2.5 * pxPerPt])
            } else {
                ctx.setLineDash(phase: 0, lengths: [])
            }
        }
        for r in 0..<rows {
            for c in 0..<cols {
                let cell = CGRect(x: originX + c * (cellW + gap), y: originY + r * (cellH + gap),
                                  width: cellW, height: cellH)
                ctx.draw(photo, in: cell)
                // A hairline just outside each photo: a white-background ID photo on white
                // paper has no visible edge, and you can't cut what you can't see.
                if cutStyle != .none {
                    ctx.stroke(cell.insetBy(dx: -0.5, dy: -0.5))
                }
            }
        }

        if let memo = trimmedMemo, !memo.isEmpty, originY >= Int((8.0 * pxPerPt).rounded()) {
            drawMemoLabel(
                memo, in: ctx, pageWidth: Double(sheetW),
                bottomBandHeight: Double(originY), fontSize: memoFontSize)
        }

        return ctx.makeImage()
    }

    private func drawMemoLabel(
        _ text: String, in ctx: CGContext,
        pageWidth: Double, bottomBandHeight: Double, fontSize: CGFloat
    ) {
        let font = CTFontCreateWithName("Helvetica" as CFString, fontSize, nil)
        let color = CGColor(red: 0.45, green: 0.45, blue: 0.45, alpha: 1.0)
        let attrs: [NSAttributedString.Key: Any] = [
            NSAttributedString.Key(kCTFontAttributeName as String): font,
            NSAttributedString.Key(kCTForegroundColorAttributeName as String): color,
        ]
        let line = CTLineCreateWithAttributedString(NSAttributedString(string: text, attributes: attrs))
        let bounds = CTLineGetBoundsWithOptions(line, .useOpticalBounds)
        let x = max(0, (pageWidth - Double(bounds.width)) / 2.0)
        let centeredY = (bottomBandHeight - Double(bounds.height)) / 2.0
        let bottomMarginY = min(centeredY, Double(fontSize) * 1.1)
        let y = max(1.0, bottomMarginY) - Double(bounds.origin.y)
        ctx.saveGState()
        ctx.textMatrix = .identity
        ctx.textPosition = CGPoint(x: x, y: y)
        CTLineDraw(line, ctx)
        ctx.restoreGState()
    }

    // MARK: - Encoding

    /// Encode as JPEG honoring the spec's DPI and optional `fileSpec` (minKB / maxKB) limits.
    public func jpegData(_ cg: CGImage, spec: PhotoSpec) throws -> Data {
        try jpegData(cg, quality: 0.95, dpi: spec.dpi,
                     minKB: spec.fileSpec?.minKB, maxKB: spec.fileSpec?.maxKB)
    }

    /// Encode as JPEG. Pass `dpi` to stamp the resolution into the file — print shops and
    /// AirPrint size the paper from it, so a sheet without it can come out scaled wrong.
    /// When `minKB` or `maxKB` are set, adjusts JPEG quality (and if needed, lossless JPEG
    /// comment padding) so the returned bytes fit the required file-size window.
    public func jpegData(
        _ cg: CGImage, quality: Double = 0.95, dpi: Int? = nil,
        minKB: Int? = nil, maxKB: Int? = nil
    ) throws -> Data {
        func rawJPEG(q: Double) throws -> Data {
            var props: [CFString: Any] = [kCGImageDestinationLossyCompressionQuality: q]
            if let dpi {
                props[kCGImagePropertyDPIWidth] = dpi
                props[kCGImagePropertyDPIHeight] = dpi
            }
            return try encode(cg, type: UTType.jpeg.identifier, properties: props)
        }

        var data = try rawJPEG(q: quality)
        let maxBytes = maxKB.map { $0 * 1024 }
        let minBytes = minKB.map { $0 * 1024 }

        // 1. If over maxKB, binary-search for the highest quality that fits within maxBytes.
        if let maxBytes, data.count > maxBytes {
            var lo = 0.05
            var hi = quality
            var best: Data?
            for _ in 0..<8 {
                let mid = (lo + hi) / 2.0
                let candidate = try rawJPEG(q: mid)
                if candidate.count <= maxBytes {
                    best = candidate
                    lo = mid
                } else {
                    hi = mid
                }
            }
            data = try best ?? rawJPEG(q: 0.05)
        }

        // 2. If under minKB, first try maximum quality (if within maxBytes), then pad with
        //    standards-compliant JPEG COM (0xFF 0xFE) segments right after SOI (0xFF 0xD8).
        if let minBytes, data.count < minBytes {
            if quality < 1.0 {
                let maxQ = try rawJPEG(q: 1.0)
                if maxBytes == nil || maxQ.count <= maxBytes! {
                    data = maxQ
                }
            }
            if data.count < minBytes, data.count >= 2, data[0] == 0xFF, data[1] == 0xD8 {
                let headroom = maxBytes.map { max(0, $0 - minBytes) } ?? 4096
                let targetBytes = minBytes + min(1024, headroom / 2)
                var needed = targetBytes - data.count
                var padded = Data([0xFF, 0xD8])
                while needed > 0 {
                    // Each COM segment is 0xFF 0xFE + 2-byte length (payload + 2) + payload.
                    let payloadLen = max(1, min(60000, needed - 4))
                    let segLen = UInt16(payloadLen + 2)
                    padded.append(contentsOf: [0xFF, 0xFE, UInt8(segLen >> 8), UInt8(segLen & 0xFF)])
                    padded.append(Data(repeating: 0x20, count: payloadLen))
                    needed -= (payloadLen + 4)
                }
                padded.append(data.dropFirst(2))
                data = padded
            }
        }

        return data
    }
    public func pngData(_ cg: CGImage) throws -> Data {
        try encode(cg, type: UTType.png.identifier, properties: [:])
    }

    private func encode(_ cg: CGImage, type: String, properties: [CFString: Any]) throws -> Data {
        let data = NSMutableData()
        guard let dest = CGImageDestinationCreateWithData(data, type as CFString, 1, nil) else {
            throw ExportError.encodeFailed
        }
        CGImageDestinationAddImage(dest, cg, properties as CFDictionary)
        guard CGImageDestinationFinalize(dest) else { throw ExportError.encodeFailed }
        return data as Data
    }

    private func render(_ ci: CIImage) -> CGImage? {
        context.createCGImage(ci, from: ci.extent)
    }
}
#endif
