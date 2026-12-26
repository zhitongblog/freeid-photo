import Foundation
import SwiftUI
import FreeIDCore
#if canImport(UIKit)
import UIKit
#endif
#if canImport(AVFoundation)
import AVFoundation
#endif
#if canImport(CoreImage)
import CoreImage
#endif
#if canImport(CoreGraphics)
import CoreGraphics
#endif

/// App-wide state for the capture flow: which spec is selected, the latest live
/// compliance report from the camera, local history originals, and the captured/exported result.
@MainActor
@Observable
final class CaptureViewModel {
    let library: SpecLibrary
    var selectedSpec: PhotoSpec {
        didSet {
            camera.spec = selectedSpec
            recordRecentSpec(selectedSpec.id)
            // Sync default background swatch when switching to a general spec whose default
            // is e.g. blue (cn-grad 480x640), and automatically re-export if ResultScreen is open!
            if selectedSpec.docType == .general {
                backgroundHex = selectedSpec.background.hex
            }
            if selectedSpec.digitalEditPolicy == .strict {
                brightnessBoost = 0
                skinSmoothing = 0
            }
            cropAdjustment = .identity
            if showResult && exportedData != nil {
                reexportCurrent()
            }
        }
    }

    enum ShutterMode: String, CaseIterable, Sendable {
        case manual, timer3, timer5, auto

        var next: ShutterMode {
            switch self {
            case .manual: return .timer3
            case .timer3: return .timer5
            case .timer5: return .auto
            case .auto:   return .manual
            }
        }

        var timerSeconds: Int? {
            switch self {
            case .timer3: return 3
            case .timer5: return 5
            case .manual, .auto: return nil
            }
        }
    }

    /// Capture trigger mode: manual tap, 3s/5s self-timer, or auto-capture when aligned.
    var shutterMode: ShutterMode = .manual {
        didSet {
            cancelCountdown()
            readySince = nil
        }
    }
    /// Active countdown ticks remaining (nil when not counting down).
    var countdownRemaining: Int?
    private var countdownTask: Task<Void, Never>?

    /// Live coaching alerts derived from the latest compliance report.
    enum VisualAlert: String, Identifiable, Equatable, Sendable {
        case glare, shadow, tilt, lighting
        var id: String { rawValue }
    }

    /// Accessibility/senior/kids mode: enlarges live coaching text with higher contrast.
    var assistMode: Bool = false

    /// Optional max file size override (KB) set by the result screen; nil uses `spec.fileSpec?.maxKB`.
    var maxKBOverride: Int? = nil {
        didSet {
            guard maxKBOverride != oldValue, showResult, exportedData != nil else { return }
            reexportCurrent()
        }
    }

    /// Active visual warnings surfaced below the top bar during live framing.
    var currentVisualAlerts: [VisualAlert] = []

    /// Most recently selected bundled spec IDs (persisted in UserDefaults, max 5).
    private(set) var recentSpecIDs: [String] = []
    private static let recentSpecsKey = "freeid.recentSpecIDs"
    private static let saveCountKey = "freeid.successfulSaveCount"
    private static let lastReviewedVersionKey = "freeid.lastReviewedVersion"

    /// Latest live compliance report from the camera (nil until the first frame).
    var liveReport: ComplianceReport?
    /// Final spec-sized export, as JPEG data (Sendable across the capture boundary).
    var exportedData: Data?
    /// True while a capture is being processed.
    var isCapturing = false
    /// Drives presentation of the result screen.
    var showResult = false
    /// Set when a capture failed (e.g. no single face found at the moment of capture).
    var captureError: String?

    enum ResultSource { case camera, library }
    private(set) var resultSource: ResultSource = .camera

    /// Post-hoc compliance report on imported/history photos (or when switching spec on ResultScreen).
    var importReport: ComplianceReport?
    /// Full compliance checklist report for the active result (both camera and library).
    var resultReport: ComplianceReport?
    /// True while a picked photo is being decoded and exported.
    var isImporting = false

    let importer = PhotoImporter()
    let historyStore = PhotoHistoryStore()
    var historyEntries: [PhotoHistoryStore.Entry] = []

    /// Chosen background color (#RRGGBB). Applied on edit-allowed general specs.
    var backgroundHex: String = BackgroundChoice.white.hex
    /// Gentle brightness lift (-0.20 ... +0.20) on edit-allowed specs.
    var brightnessBoost: Double = 0.0
    /// Natural skin smoothing (0.0 ... 1.0) on edit-allowed specs.
    var skinSmoothing: Double = 0.0
    /// Optional crop fine-tuning (zoom & vertical/horizontal nudge) on the result screen.
    var cropAdjustment: ExportGeometry.CropAdjustment = .identity

    /// True when the back camera is active.
    var usingBackCamera = false

    let camera = CameraController()
    #if canImport(AVFoundation)
    private let speechSynthesizer = AVSpeechSynthesizer()
    #endif
    private var lastSpokenHint: CaptureHint?
    private var lastSpokenAt: Date = .distantPast
    #if canImport(CoreGraphics)
    private var sourceImage: CGImage?
    #endif
    private var lastLibraryData: Data?
    private var lastMetrics: FaceMetrics?
    private var readySince: Date?
    private var reexportGeneration: Int = 0

    init() {
        let lib = (try? SpecLibrary.bundled()) ?? SpecLibrary(specs: [])
        self.library = lib
        let savedRecents = UserDefaults.standard.stringArray(forKey: Self.recentSpecsKey) ?? []
        self.recentSpecIDs = savedRecents.filter { lib.spec(id: $0) != nil }
        self.selectedSpec = (savedRecents.first.flatMap { lib.spec(id: $0) })
            ?? lib.spec(id: "cn-1inch")
            ?? lib.specs.first
            ?? CaptureViewModel.placeholderSpec
        self.historyEntries = historyStore.loadEntries()
        camera.spec = selectedSpec
        camera.onReport = { [weak self] report in
            self?.handleLiveReport(report)
        }
    }

    var recentSpecs: [PhotoSpec] {
        recentSpecIDs.compactMap { library.spec(id: $0) }
    }

    private func recordRecentSpec(_ id: String) {
        guard library.spec(id: id) != nil else { return }
        var list = recentSpecIDs.filter { $0 != id }
        list.insert(id, at: 0)
        if list.count > 5 { list = Array(list.prefix(5)) }
        recentSpecIDs = list
        UserDefaults.standard.set(list, forKey: Self.recentSpecsKey)
    }

    /// Record a successful save of a photo or print sheet. Returns true once per app version
    /// starting on the 2nd successful save so the UI can gently request an App Store review.
    func recordSuccessfulSave() -> Bool {
        let count = UserDefaults.standard.integer(forKey: Self.saveCountKey) + 1
        UserDefaults.standard.set(count, forKey: Self.saveCountKey)
        let currentVersion = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.2.0"
        let lastReviewed = UserDefaults.standard.string(forKey: Self.lastReviewedVersionKey)
        guard count >= 2, lastReviewed != currentVersion else { return false }
        UserDefaults.standard.set(currentVersion, forKey: Self.lastReviewedVersionKey)
        return true
    }

    /// Tapping the shutter either shoots immediately, starts/cancels the self-timer, or shoots immediately in auto mode.
    func triggerShutter() {
        if countdownRemaining != nil {
            cancelCountdown()
            return
        }
        guard let seconds = shutterMode.timerSeconds else {
            capture()
            return
        }
        startCountdown(seconds: seconds)
    }

    func cancelCountdown() {
        countdownTask?.cancel()
        countdownTask = nil
        countdownRemaining = nil
    }

    private func startCountdown(seconds: Int) {
        cancelCountdown()
        countdownRemaining = seconds
        countdownTask = Task { [weak self] in
            for remaining in stride(from: seconds, through: 1, by: -1) {
                guard !Task.isCancelled, let self else { return }
                self.countdownRemaining = remaining
                #if canImport(UIKit)
                let gen = UIImpactFeedbackGenerator(style: .light)
                gen.impactOccurred()
                #endif
                try? await Task.sleep(for: .seconds(1))
            }
            guard !Task.isCancelled, let self else { return }
            self.countdownRemaining = nil
            self.countdownTask = nil
            #if canImport(UIKit)
            let gen = UIImpactFeedbackGenerator(style: .medium)
            gen.impactOccurred()
            #endif
            self.capture()
        }
    }

    private func handleLiveReport(_ report: ComplianceReport) {
        liveReport = report
        let alerts = Self.visualAlerts(from: report)
        if currentVisualAlerts != alerts {
            currentVisualAlerts = alerts
        }
        let autoEnabled = usingBackCamera || shutterMode == .auto
        guard autoEnabled, !showResult, !isCapturing, !isImporting, countdownRemaining == nil else {
            readySince = nil
            return
        }
        let hint = liveHint
        let now = Date()
        if hint == .ready {
            if readySince == nil {
                readySince = now
                if usingBackCamera { speakIfNeeded(hint: .ready, now: now) }
            } else if let since = readySince, now.timeIntervalSince(since) >= 1.2 {
                readySince = nil
                #if canImport(UIKit)
                UINotificationFeedbackGenerator().notificationOccurred(.success)
                #endif
                capture()
            }
        } else {
            readySince = nil
            if usingBackCamera { speakIfNeeded(hint: hint, now: now) }
        }
    }

    private func speakIfNeeded(hint: CaptureHint, now: Date) {
        #if canImport(AVFoundation)
        let interval = (hint == lastSpokenHint) ? 4.0 : 2.2
        guard now.timeIntervalSince(lastSpokenAt) >= interval, !speechSynthesizer.isSpeaking else { return }
        let phrase: String
        switch hint {
        case .ready:      phrase = S.coachReady.t
        case .findFace:   phrase = S.coachFindFace.t
        case .onePerson:  phrase = S.coachOnePerson.t
        case .straighten: phrase = S.coachStraighten.t
        case .moveCloser: phrase = S.coachCloser.t
        case .moveBack:   phrase = S.coachBack.t
        }
        let utterance = AVSpeechUtterance(string: phrase)
        utterance.rate = AVSpeechUtteranceDefaultSpeechRate
        speechSynthesizer.speak(utterance)
        lastSpokenHint = hint
        lastSpokenAt = now
        #endif
    }

    struct BackgroundChoice: Identifiable, Equatable {
        let name: String
        let hex: String
        var id: String { hex }
        static let white = BackgroundChoice(
            name: Loc8(zh: "白底", zhTW: "白底", en: "White", ja: "白", ko: "흰색", fr: "Blanc", de: "Weiß", it: "Bianco").t, hex: "#FFFFFF")
        static let blue = BackgroundChoice(
            name: Loc8(zh: "蓝底", zhTW: "藍底", en: "Blue", ja: "青", ko: "파랑", fr: "Bleu", de: "Blau", it: "Blu").t, hex: "#438EDB")
        static let red = BackgroundChoice(
            name: Loc8(zh: "红底", zhTW: "紅底", en: "Red", ja: "赤", ko: "빨강", fr: "Rouge", de: "Rot", it: "Rosso").t, hex: "#D9001B")
        static let all: [BackgroundChoice] = [.white, .blue, .red]
    }

    var canChooseBackground: Bool {
        selectedSpec.digitalEditPolicy == .allowed && selectedSpec.docType == .general
    }

    /// Portrait brightness & natural skin smoothing are available on any edit-allowed spec,
    /// and strictly hidden on `.strict` specs (US, UK, Canada, etc.).
    var canRetouchPortrait: Bool {
        selectedSpec.digitalEditPolicy == .allowed
    }

    var hasActiveAdjustments: Bool {
        abs(brightnessBoost) > 0.005 || skinSmoothing > 0.005
    }

    var isFramingWithinSpec: Bool {
        guard let report = resultReport else { return true }
        let framingIDs: Set<String> = ["headHeight", "eyeLine", "centering"]
        return !report.checks.contains { framingIDs.contains($0.id) && $0.status == .fail }
    }

    var backgroundLockedToSpec: Bool {
        selectedSpec.digitalEditPolicy == .allowed && selectedSpec.docType != .general
    }

    /// Pick a background color and instantly re-export the current shot.
    func chooseBackground(_ hex: String) {
        backgroundHex = hex
        guard canChooseBackground, exportedData != nil else { return }
        reexportCurrent()
    }

    /// Reset brightness & smoothing sliders and re-export cleanly.
    func resetAdjustments() {
        brightnessBoost = 0
        skinSmoothing = 0
        reexportCurrent()
    }

    /// Reset crop zoom/position fine-tuning back to automatic spec framing.
    func resetCropAdjustment() {
        cropAdjustment = .identity
        reexportCurrent()
    }

    private static func visualAlerts(from report: ComplianceReport) -> [VisualAlert] {
        guard report.checks.first(where: { $0.id == "faceCount" })?.status == .pass else {
            return []
        }
        var alerts: [VisualAlert] = []
        if report.checks.contains(where: {
            $0.id == "glasses" && $0.status != .pass && $0.detail.en.localizedCaseInsensitiveContains("glare")
        }) {
            alerts.append(.glare)
        }
        if report.checks.contains(where: {
            ($0.id == "faceLighting" || $0.id == "background.uniformity") && $0.status != .pass
        }) {
            alerts.append(.shadow)
        }
        if report.checks.contains(where: { $0.id == "pose" && $0.status != .pass }) {
            alerts.append(.tilt)
        }
        if report.checks.contains(where: { $0.id == "exposure" && $0.status != .pass }) {
            alerts.append(.lighting)
        }
        return alerts
    }

    private func effectiveSpec(for spec: PhotoSpec) -> PhotoSpec {
        guard let override = maxKBOverride, override > 0 else { return spec }
        let existing = spec.fileSpec
        let clampedMin = existing?.minKB.map { min($0, override) }
        let overriddenFileSpec = FileSpec(
            pixelWidth: existing?.pixelWidth,
            pixelHeight: existing?.pixelHeight,
            minKB: clampedMin,
            maxKB: override,
            format: existing?.format ?? "JPEG"
        )
        return PhotoSpec(
            id: spec.id,
            country: spec.country,
            docType: spec.docType,
            displayName: spec.displayName,
            outputSize: spec.outputSize,
            dpi: spec.dpi,
            headHeight: spec.headHeight,
            eyeLineFromBottom: spec.eyeLineFromBottom,
            background: spec.background,
            digitalEditPolicy: spec.digitalEditPolicy,
            expression: spec.expression,
            glasses: spec.glasses,
            fileSpec: overriddenFileSpec,
            officialSourceURL: spec.officialSourceURL,
            lastVerified: spec.lastVerified
        )
    }

    /// Re-export the active shot (camera or library/history) with current `selectedSpec`,
    /// `backgroundHex`, `brightnessBoost`, `skinSmoothing`, `cropAdjustment`, and `maxKBOverride`.
    func reexportCurrent() {
        guard exportedData != nil else { return }
        reexportGeneration += 1
        let gen = reexportGeneration
        let spec = effectiveSpec(for: selectedSpec)
        let hex = canChooseBackground ? backgroundHex : nil
        let bri = canRetouchPortrait ? brightnessBoost : 0
        let smooth = canRetouchPortrait ? skinSmoothing : 0
        let adj = cropAdjustment

        switch resultSource {
        case .camera:
            camera.reexport(spec: spec, backgroundHex: hex, brightnessBoost: bri, skinSmoothing: smooth, cropAdjustment: adj) { [weak self] res in
                Task { @MainActor in
                    guard let self, self.reexportGeneration == gen, let res else { return }
                    self.exportedData = res.data
                    self.resultReport = res.report
                }
            }
        case .library:
            importer.reexport(spec: spec, backgroundHex: hex, brightnessBoost: bri, skinSmoothing: smooth, cropAdjustment: adj) { [weak self] res in
                Task { @MainActor in
                    guard let self, self.reexportGeneration == gen, let res else { return }
                    self.exportedData = res.data
                    self.importReport = res.report
                    self.resultReport = res.report
                }
            }
        }
    }

    /// Build a print sheet (JPEG) from whichever source produced the current result.
    func makePrintSheet(paper: ExportPipeline.PrintPaper,
                        completion: @escaping @Sendable (Data?) -> Void) {
        let spec = selectedSpec
        let hex = canChooseBackground ? backgroundHex : nil
        let bri = canRetouchPortrait ? brightnessBoost : 0
        let smooth = canRetouchPortrait ? skinSmoothing : 0
        let adj = cropAdjustment
        switch resultSource {
        case .camera:
            camera.printSheet(spec: spec, paper: paper, backgroundHex: hex,
                              brightnessBoost: bri, skinSmoothing: smooth, cropAdjustment: adj, completion: completion)
        case .library:
            importer.printSheet(spec: spec, paper: paper, backgroundHex: hex,
                                brightnessBoost: bri, skinSmoothing: smooth, cropAdjustment: adj, completion: completion)
        }
    }

    /// Build a true-size PDF print sheet from whichever source produced the current result.
    func makePrintSheetPDF(paper: ExportPipeline.PrintPaper,
                           completion: @escaping @Sendable (Data?) -> Void) {
        let spec = selectedSpec
        let hex = canChooseBackground ? backgroundHex : nil
        let bri = canRetouchPortrait ? brightnessBoost : 0
        let smooth = canRetouchPortrait ? skinSmoothing : 0
        let adj = cropAdjustment
        switch resultSource {
        case .camera:
            camera.printSheetPDF(spec: spec, paper: paper, backgroundHex: hex,
                                 brightnessBoost: bri, skinSmoothing: smooth, cropAdjustment: adj, completion: completion)
        case .library:
            importer.printSheetPDF(spec: spec, paper: paper, backgroundHex: hex,
                                   brightnessBoost: bri, skinSmoothing: smooth, cropAdjustment: adj, completion: completion)
        }
    }

    func copies(on paper: ExportPipeline.PrintPaper) -> Int {
        ExportPipeline().copiesPerSheet(spec: selectedSpec, paper: paper)
    }

    /// Export the current captured or imported photo across multiple selected specs using
    /// `ExportPipeline`. Strict specs never receive background replacement or retouching.
    func exportBatch(specs: [PhotoSpec]) -> [(spec: PhotoSpec, data: Data)] {
        guard !specs.isEmpty else { return [] }
        #if canImport(CoreImage) && canImport(Vision)
        let ciContext = CIContext(options: [.useSoftwareRenderer: false])
        let cg: CGImage?
        if let existing = sourceImage {
            cg = existing
        } else if let data = lastLibraryData {
            cg = ImageLoading.uprightCGImage(from: data, context: ciContext)
        } else {
            cg = nil
        }
        guard let sourceCG = cg else { return [] }
        let metrics: FaceMetrics
        if let saved = lastMetrics {
            metrics = saved
        } else if let detected = try? VisionComplianceEngine().metrics(from: sourceCG), detected.faceCount == 1 {
            metrics = detected
        } else {
            return []
        }
        let pipeline = ExportPipeline()
        var results: [(spec: PhotoSpec, data: Data)] = []
        results.reserveCapacity(specs.count)
        for rawSpec in specs {
            let spec = effectiveSpec(for: rawSpec)
            let isStrict = spec.digitalEditPolicy == .strict
            let useBG = !isStrict && spec.docType == .general
            let opts = ExportPipeline.Options(
                replaceBackground: !isStrict,
                backgroundHex: useBG ? backgroundHex : nil,
                brightnessBoost: isStrict ? 0 : brightnessBoost,
                skinSmoothing: isStrict ? 0 : skinSmoothing,
                cropAdjustment: cropAdjustment
            )
            guard let exported = try? pipeline.export(image: sourceCG, spec: spec, metrics: metrics, options: opts),
                  let data = try? pipeline.jpegData(exported, spec: spec) else {
                continue
            }
            results.append((spec: rawSpec, data: data))
        }
        return results
        #else
        return []
        #endif
    }

    private func cacheSource(jpegData: Data, metrics: FaceMetrics) {
        lastLibraryData = jpegData
        lastMetrics = metrics
        #if canImport(CoreImage)
        let ciContext = CIContext(options: [.useSoftwareRenderer: false])
        sourceImage = ImageLoading.uprightCGImage(from: jpegData, context: ciContext)
        #endif
    }

    /// Import a photo from the user's library (or from local History when `saveToHistory == false`).
    func importPhoto(_ fileData: Data, metricsOverride: FaceMetrics? = nil, saveToHistory: Bool = true) {
        guard !isImporting else { return }
        cancelCountdown()
        isImporting = true
        captureError = nil
        brightnessBoost = 0
        skinSmoothing = 0
        cropAdjustment = .identity
        let spec = effectiveSpec(for: selectedSpec)
        let hex = canChooseBackground ? backgroundHex : nil
        importer.load(fileData, spec: spec, backgroundHex: hex,
                      metricsOverride: metricsOverride) { [weak self] result in
            Task { @MainActor in
                guard let self else { return }
                self.isImporting = false
                switch result {
                case .success(let outcome):
                    self.resultSource = .library
                    self.exportedData = outcome.data
                    self.importReport = outcome.report
                    self.resultReport = outcome.report
                    self.cacheSource(jpegData: outcome.sourceJPEG, metrics: outcome.metrics)
                    if saveToHistory {
                        self.recordHistory(jpegData: outcome.sourceJPEG, metrics: outcome.metrics, specID: spec.id)
                    }
                    self.showResult = true
                case .failure(let error):
                    #if DEBUG
                    Self.breadcrumb("import failed: \(error) (\(fileData.count) bytes)")
                    #endif
                    self.captureError = Self.message(for: error)
                }
            }
        }
    }

    /// Open a saved local original from `PhotoHistoryStore` and export it in `selectedSpec`.
    func loadHistoryEntry(_ entry: PhotoHistoryStore.Entry) {
        guard let data = historyStore.imageData(for: entry.id) else {
            deleteHistoryEntry(entry.id)
            return
        }
        importPhoto(data, metricsOverride: entry.metrics, saveToHistory: false)
    }

    func deleteHistoryEntry(_ id: UUID) {
        historyStore.delete(id: id)
        historyEntries = historyStore.loadEntries()
    }

    func clearHistory() {
        historyStore.clearAll()
        historyEntries = []
    }

    private func recordHistory(jpegData: Data, metrics: FaceMetrics, specID: String) {
        _ = historyStore.saveOriginal(jpegData: jpegData, metrics: metrics, specID: specID)
        historyEntries = historyStore.loadEntries()
    }

    #if DEBUG
    func runImportLaunchHookIfRequested() {
        let args = ProcessInfo.processInfo.arguments
        guard let i = args.firstIndex(of: "-import-photo"), i + 1 < args.count else { return }
        if let j = args.firstIndex(of: "-spec"), j + 1 < args.count,
           let spec = library.spec(id: args[j + 1]) {
            selectedSpec = spec
        }
        let path = args[i + 1]
        guard let data = FileManager.default.contents(atPath: path) else {
            Self.breadcrumb("cannot read \(path)")
            captureError = S.importUnreadable.t
            return
        }
        var override: FaceMetrics?
        if let m = args.firstIndex(of: "-metrics"), m + 1 < args.count,
           let raw = FileManager.default.contents(atPath: args[m + 1]) {
            override = try? JSONDecoder().decode(FaceMetrics.self, from: raw)
            Self.breadcrumb("metrics override: \(override == nil ? "FAILED TO DECODE" : "loaded")")
        }
        Self.breadcrumb("importing \(data.count) bytes as \(selectedSpec.id)")
        importPhoto(data, metricsOverride: override)
    }

    static func breadcrumb(_ line: String) {
        let url = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("harness.log")
        let text = line + "\n"
        if let handle = try? FileHandle(forWritingTo: url) {
            handle.seekToEndOfFile(); handle.write(Data(text.utf8)); try? handle.close()
        } else {
            try? text.write(to: url, atomically: true, encoding: .utf8)
        }
    }
    #endif

    private static func message(for error: PhotoImporter.ImportError) -> String {
        switch error {
        case .noFace:        return S.importNoFace.t
        case .multipleFaces: return S.importManyFaces.t
        case .decodeFailed, .analysisFailed:  return S.importUnreadable.t
        case .exportFailed:  return S.captureError.t
        }
    }

    /// Problems the user has to fix themselves (or self-check via advisory warnings like
    /// glasses/expression) on an imported photo.
    var importIssues: [Loc8] {
        guard let report = importReport else { return [] }
        let bgHandled = selectedSpec.digitalEditPolicy == .allowed
        var seen = Set<String>()
        let relevant = report.checks.filter { c in
            if c.status == .fail { return true }
            if c.status == .warn && (c.id == "glasses" || c.id == "neutral" || c.id == "mouthClosed" || c.id == "eyesOpen") {
                return true
            }
            return false
        }
        return relevant.compactMap { check -> Loc8? in
            if bgHandled && check.id.hasPrefix("background.") { return nil }
            guard let text = Self.issueText(check.id), seen.insert(text.en).inserted else { return nil }
            return text
        }
    }

    private static func issueText(_ id: String) -> Loc8? {
        switch id {
        case "pose":        return S.issuePose
        case "eyesOpen":    return S.issueEyes
        case "mouthClosed", "neutral": return S.issueExpression
        case "glasses":     return S.issueGlasses
        case "exposure":    return S.issueLighting
        case "faceLighting":return S.issueFaceLighting
        case "background.uniformity", "background.color": return S.issueBackground
        case "headHeight", "eyeLine", "centering": return S.issueFraming
        default: return nil
        }
    }

    func flipCamera() {
        camera.switchCamera()
        usingBackCamera.toggle()
        readySince = nil
        lastSpokenHint = nil
        #if canImport(AVFoundation)
        if !usingBackCamera && speechSynthesizer.isSpeaking {
            speechSynthesizer.stopSpeaking(at: .immediate)
        }
        #endif
    }

    var isLiveCompliant: Bool { liveReport?.isCompliant ?? false }

    var hasFace: Bool {
        liveReport?.checks.first { $0.id == "faceCount" }?.status == .pass
    }

    var liveHint: CaptureHint {
        guard let report = liveReport else { return .findFace }
        if !hasFace {
            let many = report.checks.contains { $0.id == "faceCount" && $0.detail.en.contains("More") }
            return many ? .onePerson : .findFace
        }
        func bad(_ id: String) -> Bool {
            report.checks.first { $0.id == id }?.status != .pass
        }
        if bad("pose") { return .straighten }
        if bad("headHeight") || bad("eyeLine") {
            let small = report.checks.first { $0.id == "headHeight" }?.detail.en.contains("small") ?? true
            return small ? .moveCloser : .moveBack
        }
        return .ready
    }

    enum CaptureHint: Equatable { case findFace, onePerson, straighten, moveCloser, moveBack, ready }

    func capture() {
        guard !isCapturing else { return }
        cancelCountdown()
        isCapturing = true
        captureError = nil
        brightnessBoost = 0
        skinSmoothing = 0
        cropAdjustment = .identity
        let spec = selectedSpec
        camera.captureAndExport(backgroundHex: canChooseBackground ? backgroundHex : nil) { [weak self] outcome in
            Task { @MainActor in
                guard let self else { return }
                self.isCapturing = false
                if let outcome {
                    self.resultSource = .camera
                    self.importReport = nil
                    self.resultReport = outcome.report
                    self.exportedData = outcome.exportedData
                    self.cacheSource(jpegData: outcome.sourceJPEG, metrics: outcome.metrics)
                    self.recordHistory(jpegData: outcome.sourceJPEG, metrics: outcome.metrics, specID: spec.id)
                    self.showResult = true
                } else {
                    self.captureError = S.captureError.t
                }
            }
        }
    }

    func specsGroupedByCountry() -> [(country: String, specs: [PhotoSpec])] {
        library.countries.map { ($0, library.specs(country: $0)) }
    }

    static let placeholderSpec = PhotoSpec(
        id: "none", country: "??", docType: .general,
        displayName: LocalizedText(en: "No specs", zh: "无规格"),
        outputSize: PhysicalSize(widthMM: 35, heightMM: 45), dpi: 300,
        headHeight: RangeMM(min: 30, max: 36), eyeLineFromBottom: RangeMM(min: 28, max: 34),
        background: BackgroundRule(name: "White", hex: "#FFFFFF", toleranceDeltaE: 12, minUniformity: 0.85),
        digitalEditPolicy: .allowed,
        expression: ExpressionRule(neutral: true, mouthClosed: true, eyesOpen: true),
        glasses: .forbidden, fileSpec: nil, officialSourceURL: "", lastVerified: "")
}
