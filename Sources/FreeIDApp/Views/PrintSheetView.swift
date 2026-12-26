import SwiftUI
import StoreKit
import FreeIDCore
#if canImport(UIKit)
import UIKit
import Photos
#endif

/// Writes JPEG bytes into the user's photo library. Shared by the single photo and the
/// print sheet so both report identical states.
enum PhotoLibrarySaver {
    static func save(_ data: Data, completion: @escaping @Sendable (Bool) -> Void) {
        #if canImport(UIKit)
        PHPhotoLibrary.requestAuthorization(for: .addOnly) { status in
            guard status == .authorized || status == .limited else { completion(false); return }
            PHPhotoLibrary.shared().performChanges {
                PHAssetCreationRequest.forAsset().addResource(with: .photo, data: data, options: nil)
            } completionHandler: { ok, _ in completion(ok) }
        }
        #else
        completion(false)
        #endif
    }
}

/// Lays copies of the finished photo onto one sheet of photo paper.
///
/// The cheapest way to get physical ID photos is to hand a print counter (or your own
/// printer) a single correctly-sized file with as many copies as fit — that is what this
/// produces. The sheet carries the spec's DPI so the lab prints it at true size.
struct PrintSheetView: View {
    @Bindable var model: CaptureViewModel
    @Environment(\.dismiss) private var dismiss
    @Environment(\.requestReview) private var requestReview

    @State private var paper: ExportPipeline.PrintPaper = .fourBySix
    @State private var cutStyle: ExportPipeline.CutGuideStyle = .solid
    @State private var gapMM: Double = 2
    @State private var includeMemo = false
    @State private var sheetData: Data?
    @State private var pdfData: Data?
    @State private var isRendering = false
    @State private var saveState: ResultScreen.SaveState = .idle
    @State private var failed = false

    private static let gapOptions: [Double] = [0, 2, 4]

    var body: some View {
        NavigationStack {
            GeometryReader { geo in
                let isWide = geo.size.width > 560 && geo.size.width > geo.size.height * 0.85
                ScrollView {
                    VStack(spacing: 16) {
                        Picker("", selection: $paper) {
                            ForEach(ExportPipeline.PrintPaper.allCases, id: \.self) { p in
                                Text(label(for: p)).tag(p)
                            }
                        }
                        .pickerStyle(.segmented)
                        .padding(.horizontal)

                        printOptionsCard

                        Text(S.printSheetNote.t)
                            .font(.caption).foregroundStyle(.secondary)
                            .multilineTextAlignment(.center).padding(.horizontal)

                        ZStack {
                            #if canImport(UIKit)
                            if let data = sheetData, let ui = UIImage(data: data) {
                                Image(uiImage: ui)
                                    .resizable().scaledToFit()
                                    .clipShape(RoundedRectangle(cornerRadius: 6))
                                    .shadow(radius: 6)
                            }
                            #endif
                            if isRendering { ProgressView() }
                            if failed && !isRendering {
                                Text(S.sheetFailed.t).font(.callout).foregroundStyle(.secondary)
                            }
                        }
                        .frame(maxWidth: .infinity, maxHeight: isWide ? max(220, geo.size.height * 0.52) : 340)
                        .padding(.horizontal)

                        Spacer(minLength: 0)

                        Button { saveSheet() } label: {
                            Label(saveLabel, systemImage: saveState == .saved ? "checkmark" : "square.and.arrow.down")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.borderedProminent)
                        .disabled(sheetData == nil || saveState == .saving || saveState == .saved)
                        .padding(.horizontal)

                        #if canImport(UIKit)
                        if pdfData != nil {
                            Button { printWithAirPrint() } label: {
                                Label(S.printAirPrint.t, systemImage: "printer.fill")
                                    .frame(maxWidth: .infinity)
                            }
                            .buttonStyle(.bordered)
                            .padding(.horizontal)
                        }
                        #endif

                        HStack(spacing: 12) {
                            if let data = sheetData {
                                ShareLink(item: shareURL(data)) {
                                    Label(S.share.t, systemImage: "square.and.arrow.up")
                                        .frame(maxWidth: .infinity)
                                }
                                .buttonStyle(.bordered)
                            }
                            if let pdf = pdfData {
                                ShareLink(item: sharePDFURL(pdf)) {
                                    Label(S.exportPDF.t, systemImage: "doc.richtext")
                                        .frame(maxWidth: .infinity)
                                }
                                .buttonStyle(.bordered)
                            }
                        }
                        .padding(.horizontal)
                    }
                    .padding(.vertical)
                    .frame(minHeight: geo.size.height)
                }
            }
            .navigationTitle(S.printSheet.t)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) { Button(S.done.t) { dismiss() } }
            }
        }
        .onAppear { render() }
        .onChange(of: paper) { _, _ in render() }
        .onChange(of: cutStyle) { _, _ in render() }
        .onChange(of: gapMM) { _, _ in render() }
        .onChange(of: includeMemo) { _, _ in render() }
    }

    private var printOptionsCard: some View {
        VStack(spacing: 10) {
            HStack(spacing: 10) {
                Text(S.printCutStyleLabel.t)
                    .font(.caption.weight(.medium))
                    .foregroundStyle(.secondary)
                    .frame(width: 72, alignment: .leading)
                Picker(S.printCutStyleLabel.t, selection: $cutStyle) {
                    Text(S.printCutSolid.t).tag(ExportPipeline.CutGuideStyle.solid)
                    Text(S.printCutDashed.t).tag(ExportPipeline.CutGuideStyle.dashed)
                    Text(S.printCutNone.t).tag(ExportPipeline.CutGuideStyle.none)
                }
                .pickerStyle(.segmented)
            }

            HStack(spacing: 10) {
                Text(S.printGapLabel.t)
                    .font(.caption.weight(.medium))
                    .foregroundStyle(.secondary)
                    .frame(width: 72, alignment: .leading)
                Picker(S.printGapLabel.t, selection: $gapMM) {
                    ForEach(Self.gapOptions, id: \.self) { g in
                        Text("\(Int(g)) mm").tag(g)
                    }
                }
                .pickerStyle(.segmented)
            }

            Toggle(S.printMemoToggle.t, isOn: $includeMemo)
                .font(.caption.weight(.medium))
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .background(.secondary.opacity(0.08), in: RoundedRectangle(cornerRadius: 12))
        .padding(.horizontal)
    }

    /// "4×6″ · 6 copies" — the copy count is the number people actually choose on.
    private func label(for p: ExportPipeline.PrintPaper) -> String {
        let name: String
        switch p {
        case .fourBySix:   name = "4×6″"
        case .lSize:       name = S.paperLSize.t
        case .fiveBySeven: name = "5×7″"
        case .a4:          name = "A4"
        }
        let count = ExportPipeline().copiesPerSheet(spec: model.selectedSpec, paper: p, gapMM: gapMM)
        return name + " · " + String(format: S.copiesFormat.t, count)
    }

    private func render() {
        isRendering = true
        failed = false
        saveState = .idle
        sheetData = nil
        pdfData = nil
        let targetPaper = paper
        let targetCutStyle = cutStyle
        let targetGap = gapMM
        let targetMemo: String? = includeMemo
            ? "FreeID · \(SpecText.name(model.selectedSpec)) · \(model.selectedSpec.pixelWidth)×\(model.selectedSpec.pixelHeight)px"
            : nil
        let spec = model.selectedSpec
        guard let sourceData = model.exportedData else {
            isRendering = false
            failed = true
            return
        }
        Task.detached(priority: .userInitiated) {
            let pipeline = ExportPipeline()
            #if canImport(UIKit)
            let cg = UIImage(data: sourceData)?.cgImage
            #else
            let cg: CGImage? = nil
            #endif
            guard let cg else {
                await MainActor.run {
                    guard paper == targetPaper, cutStyle == targetCutStyle, gapMM == targetGap else { return }
                    isRendering = false
                    failed = true
                }
                return
            }
            let renderedJPEG: Data? = {
                guard let result = pipeline.printSheet(
                    photo: cg, spec: spec, paper: targetPaper,
                    gapMM: targetGap, cutStyle: targetCutStyle, memoText: targetMemo
                ) else { return nil }
                return try? pipeline.jpegData(result.image, quality: 0.95, dpi: spec.dpi)
            }()
            let renderedPDF = pipeline.printSheetPDF(
                photo: cg, spec: spec, paper: targetPaper,
                gapMM: targetGap, cutStyle: targetCutStyle, memoText: targetMemo
            )
            await MainActor.run {
                guard paper == targetPaper, cutStyle == targetCutStyle,
                      gapMM == targetGap,
                      (includeMemo ? targetMemo != nil : targetMemo == nil) else { return }
                isRendering = false
                sheetData = renderedJPEG
                pdfData = renderedPDF
                failed = (renderedJPEG == nil)
            }
        }
    }

    private var saveLabel: String {
        switch saveState {
        case .idle: return S.saveToPhotos.t
        case .saving: return S.saving.t
        case .saved: return S.saved.t
        case .failed: return S.tryAgain.t
        }
    }

    private func saveSheet() {
        guard let data = sheetData else { return }
        saveState = .saving
        PhotoLibrarySaver.save(data) { ok in
            Task { @MainActor in
                saveState = ok ? .saved : .failed
                if ok && model.recordSuccessfulSave() {
                    requestReview()
                }
            }
        }
    }

    #if canImport(UIKit)
    private func printWithAirPrint() {
        guard let pdfData, UIPrintInteractionController.canPrint(pdfData) else { return }
        let controller = UIPrintInteractionController.shared
        let info = UIPrintInfo(dictionary: nil)
        info.outputType = .photo
        info.jobName = "FreeID-\(model.selectedSpec.id)-\(paper.rawValue)"
        controller.printInfo = info
        controller.printingItem = pdfData
        controller.present(animated: true)
    }
    #endif

    private func shareURL(_ data: Data) -> URL {
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent("FreeID-\(model.selectedSpec.id)-sheet.jpg")
        try? data.write(to: url)
        return url
    }

    private func sharePDFURL(_ data: Data) -> URL {
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent("FreeID-\(model.selectedSpec.id)-sheet.pdf")
        try? data.write(to: url)
        return url
    }
}
