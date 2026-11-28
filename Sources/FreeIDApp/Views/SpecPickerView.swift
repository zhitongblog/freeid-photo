import SwiftUI
import FreeIDCore

/// Pick a country + document type, search by keyword/dimensions, or enter a custom size
/// with optional file-size (KB) limit. Selecting one updates the live viewfinder immediately.
struct SpecPickerView: View {
    @Bindable var model: CaptureViewModel
    @Binding var isPresented: Bool

    enum CustomUnit: String, CaseIterable { case mm, px }

    @State private var query = ""
    @State private var customUnit: CustomUnit = .mm
    @State private var customWidthMM = "25"
    @State private var customHeightMM = "35"
    @State private var customWidthPX = "295"
    @State private var customHeightPX = "413"
    @State private var customMaxKB = ""

    var body: some View {
        NavigationStack {
            List {
                if query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && !model.recentSpecs.isEmpty {
                    Section(S.recentSpecs.t) {
                        ForEach(model.recentSpecs) { spec in
                            Button {
                                model.selectedSpec = spec
                                isPresented = false
                            } label: {
                                row(spec)
                            }
                        }
                    }
                }

                ForEach(filteredGroups, id: \.country) { group in
                    Section(SpecText.country(group.country).t) {
                        ForEach(group.specs) { spec in
                            Button {
                                model.selectedSpec = spec
                                isPresented = false
                            } label: {
                                row(spec)
                            }
                        }
                    }
                }

                Section(S.customSize.t) {
                    VStack(spacing: 10) {
                        Picker("", selection: $customUnit) {
                            Text(S.unitMM.t).tag(CustomUnit.mm)
                            Text(S.unitPX.t).tag(CustomUnit.px)
                        }
                        .pickerStyle(.segmented)

                        HStack(spacing: 10) {
                            if customUnit == .mm {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(S.widthMM.t).font(.caption).foregroundStyle(.secondary)
                                    TextField("25", text: $customWidthMM)
                                        .keyboardType(.decimalPad)
                                        .textFieldStyle(.roundedBorder)
                                }
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(S.heightMM.t).font(.caption).foregroundStyle(.secondary)
                                    TextField("35", text: $customHeightMM)
                                        .keyboardType(.decimalPad)
                                        .textFieldStyle(.roundedBorder)
                                }
                            } else {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(S.widthPX.t).font(.caption).foregroundStyle(.secondary)
                                    TextField("295", text: $customWidthPX)
                                        .keyboardType(.numberPad)
                                        .textFieldStyle(.roundedBorder)
                                }
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(S.heightPX.t).font(.caption).foregroundStyle(.secondary)
                                    TextField("413", text: $customHeightPX)
                                        .keyboardType(.numberPad)
                                        .textFieldStyle(.roundedBorder)
                                }
                            }
                            VStack(alignment: .leading, spacing: 4) {
                                Text(S.maxKBLabel.t).font(.caption).foregroundStyle(.secondary)
                                TextField("100", text: $customMaxKB)
                                    .keyboardType(.numberPad)
                                    .textFieldStyle(.roundedBorder)
                            }
                        }
                        Button {
                            applyCustomSpec()
                        } label: {
                            Text(S.useCustomSize.t)
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.borderedProminent)
                        .disabled(!isCustomValid)
                    }
                    .padding(.vertical, 4)
                }
            }
            .searchable(text: $query, prompt: S.searchSpecs.t)
            .navigationTitle(S.chooseDoc.t)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button(S.cancel.t) { isPresented = false }
                }
            }
        }
    }

    private var isCustomValid: Bool {
        switch customUnit {
        case .mm:
            guard let w = Double(customWidthMM), let h = Double(customHeightMM) else { return false }
            return w >= 10 && w <= 120 && h >= 10 && h <= 160
        case .px:
            guard let w = Int(customWidthPX), let h = Int(customHeightPX) else { return false }
            return w >= 100 && w <= 4000 && h >= 100 && h <= 4000
        }
    }

    private func applyCustomSpec() {
        let maxKB = Int(customMaxKB.trimmingCharacters(in: .whitespaces))
        let validMaxKB = (maxKB != nil && maxKB! >= 10) ? maxKB : nil
        switch customUnit {
        case .mm:
            guard let w = Double(customWidthMM), let h = Double(customHeightMM) else { return }
            model.selectedSpec = PhotoSpec.custom(widthMM: w, heightMM: h, maxKB: validMaxKB)
        case .px:
            guard let w = Int(customWidthPX), let h = Int(customHeightPX) else { return }
            model.selectedSpec = PhotoSpec.customPixels(widthPX: w, heightPX: h, maxKB: validMaxKB)
        }
        isPresented = false
    }

    private var filteredGroups: [(country: String, specs: [PhotoSpec])] {
        let q = query.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !q.isEmpty else { return model.specsGroupedByCountry() }
        return model.specsGroupedByCountry().compactMap { group in
            let countryMatch = SpecText.country(group.country).t.lowercased().contains(q)
                || group.country.lowercased().contains(q)
            let matches = group.specs.filter { spec in
                if countryMatch { return true }
                let hay = [
                    spec.id,
                    spec.displayName.en,
                    spec.displayName.zh,
                    SpecText.name(spec),
                    "\(Int(spec.outputSize.widthMM))x\(Int(spec.outputSize.heightMM))",
                    "\(Int(spec.outputSize.widthMM))×\(Int(spec.outputSize.heightMM))",
                    "\(spec.pixelWidth)x\(spec.pixelHeight)",
                ].joined(separator: " ").lowercased()
                return hay.contains(q)
            }
            return matches.isEmpty ? nil : (group.country, matches)
        }
    }

    private func row(_ spec: PhotoSpec) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(SpecText.name(spec))
                    .font(.body).foregroundStyle(.primary)
                Text("\(Int(spec.outputSize.widthMM))×\(Int(spec.outputSize.heightMM))mm · "
                     + "\(spec.pixelWidth)×\(spec.pixelHeight)px")
                    .font(.caption).foregroundStyle(.secondary)
            }
            Spacer()
            if spec.id == model.selectedSpec.id {
                Image(systemName: "checkmark").foregroundStyle(.tint)
            }
        }
    }
}
