import Foundation

/// Formats a clean, shareable plain-text compliance summary for a finished ID photo.
/// Supports 11 languages: en, zh-Hans, zh-Hant, ja, ko, fr, de, it, es, nl, pt.
public struct ComplianceSummary: Sendable {
    private struct Labels {
        let title: String
        let spec: String
        let size: String
        let fileSize: String
        let approxKB: (Int) -> String
        let targetRange: (Int, Int) -> String
        let targetMax: (Int) -> String
        let targetMin: (Int) -> String
        let editPolicy: String
        let strictPolicy: String
        let allowedPolicy: String
        let lastVerified: String
        let officialSource: String
        let checks: (Int, Int) -> String
        let useZhMessage: Bool
    }

    private static func labels(for languageCode: String) -> Labels {
        let l = languageCode.lowercased()
        if l.hasPrefix("zh") {
            let hant = l.contains("hant") || l.contains("-tw") || l.contains("-hk") || l.contains("-mo")
            if hant {
                return Labels(
                    title: "FreeID Photo 合規自檢報告", spec: "規格", size: "尺寸", fileSize: "檔案大小",
                    approxKB: { "約 \($0) KB" },
                    targetRange: { "（要求 \($0)–\($1) KB）" }, targetMax: { "（上限 \($0) KB）" }, targetMin: { "（下限 \($0) KB）" },
                    editPolicy: "編輯策略", strictPolicy: "嚴格模式（僅裁切旋轉，零 AI 修飾）", allowedPolicy: "允許溫和背景與亮度調整",
                    lastVerified: "核驗日期", officialSource: "官方來源",
                    checks: { "檢查結果：\($0)/\($1) 項通過" }, useZhMessage: true
                )
            }
            return Labels(
                title: "FreeID Photo 合规自检报告", spec: "规格", size: "尺寸", fileSize: "体积",
                approxKB: { "约 \($0) KB" },
                targetRange: { "（要求 \($0)–\($1) KB）" }, targetMax: { "（上限 \($0) KB）" }, targetMin: { "（下限 \($0) KB）" },
                editPolicy: "编辑策略", strictPolicy: "严格模式（仅裁剪旋转，零 AI 修饰）", allowedPolicy: "允许温和背景与亮度调整",
                lastVerified: "核验日期", officialSource: "官方来源",
                checks: { "检查结果：\($0)/\($1) 项通过" }, useZhMessage: true
            )
        }
        if l.hasPrefix("ja") {
            return Labels(
                title: "FreeID Photo 規格チェックレポート", spec: "規格", size: "サイズ", fileSize: "容量",
                approxKB: { "約 \($0) KB" },
                targetRange: { "（指定 \($0)–\($1) KB）" }, targetMax: { "（上限 \($0) KB）" }, targetMin: { "（下限 \($0) KB）" },
                editPolicy: "編集ポリシー", strictPolicy: "厳格モード（トリミングのみ・AI加工なし）", allowedPolicy: "背景・明るさの軽微な調整を許可",
                lastVerified: "確認日", officialSource: "公式ソース",
                checks: { "チェック結果：\($0)/\($1) 項目合格" }, useZhMessage: false
            )
        }
        if l.hasPrefix("ko") {
            return Labels(
                title: "FreeID Photo 규격 점검 요약", spec: "규격", size: "크기", fileSize: "파일 크기",
                approxKB: { "약 \($0) KB" },
                targetRange: { " (권장 \($0)–\($1) KB)" }, targetMax: { " (상한 \($0) KB)" }, targetMin: { " (하한 \($0) KB)" },
                editPolicy: "편집 정책", strictPolicy: "엄격 모드 (자르기/회전만 · AI 보정 없음)", allowedPolicy: "배경/노출 미세 보정 허용",
                lastVerified: "확인일", officialSource: "공식 출처",
                checks: { "점검 결과: \($0)/\($1) 통과" }, useZhMessage: false
            )
        }
        if l.hasPrefix("fr") {
            return Labels(
                title: "FreeID Photo — Bilan de conformité", spec: "Format", size: "Dimensions", fileSize: "Poids",
                approxKB: { "~\($0) Ko" },
                targetRange: { " (cible \($0)–\($1) Ko)" }, targetMax: { " (max \($0) Ko)" }, targetMin: { " (min \($0) Ko)" },
                editPolicy: "Politique d'édition", strictPolicy: "Strict (recadrage pur, zéro retouche IA)", allowedPolicy: "Retouches légères fond/exposition autorisées",
                lastVerified: "Vérifié le", officialSource: "Source officielle",
                checks: { "Contrôles : \($0)/\($1) réussis" }, useZhMessage: false
            )
        }
        if l.hasPrefix("de") {
            return Labels(
                title: "FreeID Photo — Prüfbericht", spec: "Format", size: "Maße", fileSize: "Dateigröße",
                approxKB: { "~\($0) KB" },
                targetRange: { " (Ziel \($0)–\($1) KB)" }, targetMax: { " (max. \($0) KB)" }, targetMin: { " (min. \($0) KB)" },
                editPolicy: "Bearbeitung", strictPolicy: "Streng (nur Zuschnitt, ohne KI-Retusche)", allowedPolicy: "Leichte Hintergrund-/Lichtkorrektur erlaubt",
                lastVerified: "Geprüft am", officialSource: "Offizielle Quelle",
                checks: { "Prüfungen: \($0)/\($1) bestanden" }, useZhMessage: false
            )
        }
        if l.hasPrefix("it") {
            return Labels(
                title: "FreeID Photo — Riepilogo conformità", spec: "Formato", size: "Dimensioni", fileSize: "Peso file",
                approxKB: { "~\($0) KB" },
                targetRange: { " (limite \($0)–\($1) KB)" }, targetMax: { " (max \($0) KB)" }, targetMin: { " (min \($0) KB)" },
                editPolicy: "Modifica", strictPolicy: "Severo (solo ritaglio, zero ritocchi IA)", allowedPolicy: "Lieve regolazione sfondo/luce consentita",
                lastVerified: "Verificato il", officialSource: "Fonte ufficiale",
                checks: { "Controlli: \($0)/\($1) superati" }, useZhMessage: false
            )
        }
        if l.hasPrefix("es") {
            return Labels(
                title: "FreeID Photo — Resumen de cumplimiento", spec: "Formato", size: "Dimensiones", fileSize: "Tamaño",
                approxKB: { "~\($0) KB" },
                targetRange: { " (objetivo \($0)–\($1) KB)" }, targetMax: { " (máx. \($0) KB)" }, targetMin: { " (mín. \($0) KB)" },
                editPolicy: "Política de edición", strictPolicy: "Estricto (solo recorte, sin retoques IA)", allowedPolicy: "Ajustes suaves de fondo/luz permitidos",
                lastVerified: "Verificado el", officialSource: "Fuente oficial",
                checks: { "Controles: \($0)/\($1) aprobados" }, useZhMessage: false
            )
        }
        if l.hasPrefix("nl") {
            return Labels(
                title: "FreeID Photo — Conformiteitsoverzicht", spec: "Formaat", size: "Afmetingen", fileSize: "Bestandsgrootte",
                approxKB: { "~\($0) KB" },
                targetRange: { " (doel \($0)–\($1) KB)" }, targetMax: { " (max. \($0) KB)" }, targetMin: { " (min. \($0) KB)" },
                editPolicy: "Bewerking", strictPolicy: "Strikt (alleen bijsnijden, zonder AI-bewerking)", allowedPolicy: "Lichte achtergrond-/lichtaanpassing toegestaan",
                lastVerified: "Gecontroleerd op", officialSource: "Officiële bron",
                checks: { "Controles: \($0)/\($1) geslaagd" }, useZhMessage: false
            )
        }
        if l.hasPrefix("pt") {
            return Labels(
                title: "FreeID Photo — Resumo de conformidade", spec: "Formato", size: "Dimensões", fileSize: "Tamanho",
                approxKB: { "~\($0) KB" },
                targetRange: { " (meta \($0)–\($1) KB)" }, targetMax: { " (máx. \($0) KB)" }, targetMin: { " (mín. \($0) KB)" },
                editPolicy: "Edição", strictPolicy: "Rígido (apenas corte, sem retoque de IA)", allowedPolicy: "Ajustes suaves de fundo/luz permitidos",
                lastVerified: "Verificado em", officialSource: "Fonte oficial",
                checks: { "Verificações: \($0)/\($1) aprovadas" }, useZhMessage: false
            )
        }
        return Labels(
            title: "FreeID Photo Compliance Summary", spec: "Spec", size: "Size", fileSize: "File size",
            approxKB: { "~\($0) KB" },
            targetRange: { " (target \($0)–\($1) KB)" }, targetMax: { " (max \($0) KB)" }, targetMin: { " (min \($0) KB)" },
            editPolicy: "Edit policy", strictPolicy: "Strict (crop/rotate only, zero AI edits)", allowedPolicy: "Edits allowed (gentle background/exposure normalization)",
            lastVerified: "Last verified", officialSource: "Official source",
            checks: { "Checks: \($0)/\($1) passed" }, useZhMessage: false
        )
    }

    public static func buildText(
        spec: PhotoSpec,
        report: ComplianceReport?,
        byteCount: Int?,
        languageCode: String = "en"
    ) -> String {
        let lbl = labels(for: languageCode)
        let sep = lbl.useZhMessage ? "：" : ": "
        let specName = lbl.useZhMessage ? spec.displayName.zh : spec.displayName.en
        var lines: [String] = [
            lbl.title,
            "\(lbl.spec)\(sep)\(specName) (\(spec.id))",
            "\(lbl.size)\(sep)\(formatMM(spec.outputSize.widthMM))×\(formatMM(spec.outputSize.heightMM)) mm · \(spec.pixelWidth)×\(spec.pixelHeight) px · \(spec.dpi) DPI",
        ]

        if let byteCount, byteCount > 0 {
            let kb = max(1, (byteCount + 512) / 1024)
            let rangeNote: String
            switch (spec.fileSpec?.minKB, spec.fileSpec?.maxKB) {
            case let (lo?, hi?): rangeNote = lbl.targetRange(lo, hi)
            case let (nil, hi?): rangeNote = lbl.targetMax(hi)
            case let (lo?, nil): rangeNote = lbl.targetMin(lo)
            default: rangeNote = ""
            }
            lines.append("\(lbl.fileSize)\(sep)\(lbl.approxKB(kb))\(rangeNote)")
        }

        let policy = spec.digitalEditPolicy == .strict ? lbl.strictPolicy : lbl.allowedPolicy
        lines.append("\(lbl.editPolicy)\(sep)\(policy)")
        lines.append("\(lbl.lastVerified)\(sep)\(spec.lastVerified)")
        lines.append("\(lbl.officialSource)\(sep)\(spec.officialSourceURL)")

        if let report {
            let passed = report.checks.filter { $0.status == .pass }.count
            lines.append(lbl.checks(passed, report.checks.count))
            for check in report.checks {
                let mark: String
                switch check.status {
                case .pass: mark = "✓"
                case .warn: mark = "!"
                case .fail: mark = "✗"
                }
                let msg = lbl.useZhMessage ? check.title.zh : check.title.en
                lines.append("  \(mark) \(msg)")
            }
        }

        return lines.joined(separator: "\n")
    }

    private static func formatMM(_ value: Double) -> String {
        value.rounded() == value ? String(Int(value)) : String(format: "%.1f", value)
    }
}
