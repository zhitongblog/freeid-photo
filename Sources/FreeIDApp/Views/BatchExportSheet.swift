import SwiftUI
import StoreKit
import FreeIDCore
#if canImport(UIKit)
import UIKit
#endif

/// Lets the user export the current captured/imported photo across multiple specs at once,
/// save all outputs to the Photo Library, or share the generated files together.
struct BatchExportSheet: View {
    @Bindable var model: CaptureViewModel
    @Environment(\.dismiss) private var dismiss
    @Environment(\.requestReview) private var requestReview

    @State private var selectedIDs: Set<String> = []
    @State private var isExporting = false
    @State private var exportedItems: [(spec: PhotoSpec, data: Data)] = []
    @State private var saveState: ResultScreen.SaveState = .idle

    private static let companionIDs = ["cn-1inch", "cn-2inch", "cn-idcard", "us-passport"]

    private var popularSpecs: [PhotoSpec] {
        var ids = [model.selectedSpec.id] + Self.companionIDs
        var seen = Set<String>()
        ids = ids.filter { seen.insert($0).inserted }
        var result: [PhotoSpec] = []
        for id in ids {
            if id == model.selectedSpec.id {
                result.append(model.selectedSpec)
            } else if let spec = model.library.specs.first(where: { $0.id == id }) {
                result.append(spec)
            }
        }
        return result
    }

    private var groupedOtherSpecs: [(country: String, specs: [PhotoSpec])] {
        let popularSet = Set(popularSpecs.map(\.id))
        let remaining = model.library.specs.filter { !popularSet.contains($0.id) }
        let byCountry = Dictionary(grouping: remaining, by: \.country)
        return byCountry.keys.sorted().map { country in
            (country: country, specs: (byCountry[country] ?? []).sorted { $0.id < $1.id })
        }
    }

    private var selectedSpecs: [PhotoSpec] {
        var allCandidates = popularSpecs
        let seen = Set(allCandidates.map(\.id))
        for spec in model.library.specs where !seen.contains(spec.id) {
            allCandidates.append(spec)
        }
        return allCandidates.filter { selectedIDs.contains($0.id) }
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    Text(S.batchExportSubtitle.t)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .listRowBackground(Color.clear)
                        .listRowInsets(EdgeInsets(top: 4, leading: 16, bottom: 4, trailing: 16))
                }

                if !exportedItems.isEmpty {
                    exportedSection
                }

                Section {
                    ForEach(popularSpecs) { spec in
                        specRow(spec)
                    }
                }

                ForEach(groupedOtherSpecs, id: \.country) { group in
                    Section(SpecText.country(group.country).t) {
                        ForEach(group.specs) { spec in
                            specRow(spec)
                        }
                    }
                }
            }
            .listStyle(.insetGrouped)
            .safeAreaInset(edge: .bottom) {
                bottomBar
            }
            .navigationTitle(S.batchExportTitle.t)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button(S.done.t) { dismiss() }
                }
            }
            .onAppear {
                if selectedIDs.isEmpty {
                    selectedIDs = Set(popularSpecs.map(\.id))
                }
            }
        }
    }

    private var exportedSection: some View {
        Section {
            HStack(spacing: 8) {
                Image(systemName: "checkmark.seal.fill")
                    .foregroundStyle(.green)
                Text(String(format: S.batchExportDone.t, exportedItems.count))
                    .font(.subheadline.weight(.semibold))
            }

            ForEach(exportedItems, id: \.spec.id) { item in
                HStack(spacing: 12) {
                    #if canImport(UIKit)
                    if let ui = UIImage(data: item.data) {
                        Image(uiImage: ui)
                            .resizable()
                            .scaledToFit()
                            .frame(width: 34, height: 44)
                            .clipShape(RoundedRectangle(cornerRadius: 4))
                            .overlay(
                                RoundedRectangle(cornerRadius: 4)
                                    .stroke(.secondary.opacity(0.2), lineWidth: 0.5)
                            )
                    }
                    #endif
                    VStack(alignment: .leading, spacing: 2) {
                        Text(SpecText.name(item.spec))
                            .font(.subheadline.weight(.medium))
                        Text("\(item.spec.pixelWidth)×\(item.spec.pixelHeight)px · \(max(1, (item.data.count + 512) / 1024)) KB")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .monospacedDigit()
                    }
                    Spacer()
                }
            }

            HStack(spacing: 12) {
                Button {
                    saveAll()
                } label: {
                    Label(saveLabel, systemImage: saveState == .saved ? "checkmark" : "square.and.arrow.down")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .disabled(saveState == .saving || saveState == .saved)

                let urls = shareURLs(exportedItems)
                ShareLink(items: urls) {
                    Label(S.share.t, systemImage: "square.and.arrow.up")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
            }
            .padding(.vertical, 4)
        }
    }

    private func specRow(_ spec: PhotoSpec) -> some View {
        let isSelected = selectedIDs.contains(spec.id)
        return Button {
            if isSelected {
                selectedIDs.remove(spec.id)
            } else {
                selectedIDs.insert(spec.id)
            }
            saveState = .idle
        } label: {
            HStack(spacing: 12) {
                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .foregroundStyle(isSelected ? Color.accentColor : Color.secondary)
                    .font(.title3)
                VStack(alignment: .leading, spacing: 2) {
                    Text(SpecText.name(spec))
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(.primary)
                    Text("\(spec.pixelWidth)×\(spec.pixelHeight)px · \(spec.dpi)dpi")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .monospacedDigit()
                }
                Spacer()
                Circle()
                    .fill(Color(hex: spec.background.hex))
                    .frame(width: 14, height: 14)
                    .overlay(Circle().stroke(.gray.opacity(0.4), lineWidth: 0.5))
            }
        }
        .buttonStyle(.plain)
    }

    private var bottomBar: some View {
        VStack(spacing: 8) {
            if selectedIDs.isEmpty {
                Text(S.batchExportSelectPrompt.t)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Button {
                runBatchExport()
            } label: {
                HStack(spacing: 8) {
                    if isExporting {
                        ProgressView()
                            .tint(.white)
                    } else {
                        Image(systemName: "square.stack.3d.up.fill")
                    }
                    Text(S.batchExportAction.t)
                }
                .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
            .disabled(selectedIDs.isEmpty || isExporting)
        }
        .padding(.horizontal)
        .padding(.vertical, 12)
        .background(.regularMaterial)
    }

    private func runBatchExport() {
        let specs = selectedSpecs
        guard !specs.isEmpty else { return }
        isExporting = true
        saveState = .idle
        exportedItems = []
        Task { @MainActor in
            await Task.yield()
            let results = model.exportBatch(specs: specs)
            exportedItems = results
            isExporting = false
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

    private func saveAll() {
        let items = exportedItems
        guard !items.isEmpty else { return }
        saveState = .saving
        Task { @MainActor in
            var allOK = true
            for item in items {
                let ok = await withCheckedContinuation { continuation in
                    PhotoLibrarySaver.save(item.data) { saved in
                        continuation.resume(returning: saved)
                    }
                }
                if !ok { allOK = false }
            }
            saveState = allOK ? .saved : .failed
            if allOK && model.recordSuccessfulSave() {
                requestReview()
            }
        }
    }

    private func shareURLs(_ items: [(spec: PhotoSpec, data: Data)]) -> [URL] {
        items.compactMap { item in
            let url = FileManager.default.temporaryDirectory
                .appendingPathComponent("FreeID-\(item.spec.id).jpg")
            do {
                try item.data.write(to: url)
                return url
            } catch {
                return nil
            }
        }
    }
}
