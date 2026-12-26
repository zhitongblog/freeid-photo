import Foundation

/// Builds a clean, shareable plain-text compliance summary for an exported ID photo.
/// Kept pure in `FreeIDCore` so the app share sheet, CLI, and MCP server can share it.
public struct ComplianceSummary: Sendable {

    public static func buildText(
        spec: PhotoSpec,
        report: ComplianceReport?,
        byteCount: Int?,
        languageCode: String = "en"
    ) -> String {
        let isZh = languageCode.lowercased().hasPrefix("zh")
        let name = spec.displayName.text(forLanguage: languageCode)
        let mmW = formatMM(spec.outputSize.widthMM)
        let mmH = formatMM(spec.outputSize.heightMM)

        var lines: [String] = []
        lines.append(isZh ? "FreeID Photo 合规检查摘要" : "FreeID Photo Compliance Summary")
        lines.append(String(repeating: "—", count: 32))
        lines.append(isZh ? "规格：\(name) (\(spec.id))" : "Spec: \(name) (\(spec.id))")
        lines.append(isZh
            ? "尺寸：\(mmW) × \(mmH) mm | \(spec.pixelWidth) × \(spec.pixelHeight) px @ \(spec.dpi) DPI"
            : "Size: \(mmW) × \(mmH) mm | \(spec.pixelWidth) × \(spec.pixelHeight) px @ \(spec.dpi) DPI")

        if let fileLine = fileSizeLine(spec: spec, byteCount: byteCount, isZh: isZh) {
            lines.append(fileLine)
        }

        let policyText: String
        switch spec.digitalEditPolicy {
        case .strict:
            policyText = isZh
                ? "严格原图（禁止 AI 换底/修图）"
                : "Strict (zero AI edits; crop/resize only)"
        case .allowed:
            policyText = isZh
                ? "允许轻微数字背景替换与亮度调整"
                : "Allowed (background normalization permitted)"
        }
        lines.append(isZh ? "编辑策略：\(policyText)" : "Edit policy: \(policyText)")

        if !spec.lastVerified.isEmpty {
            lines.append(isZh ? "规范核验日期：\(spec.lastVerified)" : "Last verified: \(spec.lastVerified)")
        }
        if !spec.officialSourceURL.isEmpty {
            lines.append(isZh ? "官方来源：\(spec.officialSourceURL)" : "Official source: \(spec.officialSourceURL)")
        }

        if let report {
            let passCount = report.checks.filter { $0.status == .pass }.count
            let totalCount = report.checks.count
            let overallLabel: String
            switch report.overall {
            case .pass: overallLabel = isZh ? "通过" : "PASS"
            case .warn: overallLabel = isZh ? "提示" : "WARN"
            case .fail: overallLabel = isZh ? "未通过" : "FAIL"
            }
            lines.append("")
            lines.append(isZh
                ? "检查结果：\(overallLabel) (\(passCount)/\(totalCount) 项通过)"
                : "Checklist: \(overallLabel) (\(passCount)/\(totalCount) passed)")
            for check in report.checks {
                let marker: String
                switch check.status {
                case .pass: marker = "✓"
                case .warn: marker = "!"
                case .fail: marker = "✗"
                }
                let title = check.title.text(forLanguage: languageCode)
                let detail = check.detail.text(forLanguage: languageCode)
                lines.append("  \(marker) \(title): \(detail)")
            }
        }

        return lines.joined(separator: "\n")
    }

    private static func fileSizeLine(spec: PhotoSpec, byteCount: Int?, isZh: Bool) -> String? {
        let kbString: String? = byteCount.map { bytes in
            String(format: "%.1f KB", Double(bytes) / 1024.0)
        }
        let targetString: String? = {
            guard let fs = spec.fileSpec else { return nil }
            switch (fs.minKB, fs.maxKB) {
            case let (lo?, hi?):
                return "\(lo)–\(hi) KB"
            case let (lo?, nil):
                return "≥\(lo) KB"
            case let (nil, hi?):
                return "≤\(hi) KB"
            case (nil, nil):
                return nil
            }
        }()

        switch (kbString, targetString) {
        case let (actual?, target?):
            return isZh
                ? "文件大小：\(actual)（要求：\(target)）"
                : "File size: \(actual) (target: \(target))"
        case let (actual?, nil):
            return isZh ? "文件大小：\(actual)" : "File size: \(actual)"
        case let (nil, target?):
            return isZh ? "目标文件大小：\(target)" : "Target file size: \(target)"
        case (nil, nil):
            return nil
        }
    }

    private static func formatMM(_ value: Double) -> String {
        if abs(value.rounded() - value) < 0.05 {
            return String(format: "%.0f", value)
        }
        return String(format: "%.1f", value)
    }
}
