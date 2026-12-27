package com.freeidphoto.app.core

import kotlin.math.max
import kotlin.math.roundToInt

/**
 * Formats a shareable plain-text compliance summary in 11 languages:
 * en, zh-Hans, zh-Hant, ja, ko, fr, de, it, es, nl, pt.
 */
object ComplianceSummary {
    private data class Labels(
        val title: String,
        val spec: String,
        val size: String,
        val fileSize: String,
        val approxKB: (Int) -> String,
        val targetRange: (Int, Int) -> String,
        val targetMax: (Int) -> String,
        val targetMin: (Int) -> String,
        val editPolicy: String,
        val strictPolicy: String,
        val allowedPolicy: String,
        val lastVerified: String,
        val officialSource: String,
        val checks: (Int, Int) -> String,
        val useZhMessage: Boolean,
    )

    private fun labels(languageCode: String): Labels {
        val l = languageCode.lowercase()
        return when {
            l.startsWith("zh") -> {
                val hant = l.contains("hant") || l.contains("-tw") || l.contains("-hk") || l.contains("-mo")
                if (hant) Labels(
                    "FreeID Photo 合規自檢報告", "規格", "尺寸", "檔案大小",
                    { "約 $it KB" }, { a, b -> "（要求 $a–$b KB）" }, { "（上限 $it KB）" }, { "（下限 $it KB）" },
                    "編輯策略", "嚴格模式（僅裁切旋轉，零 AI 修飾）", "允許溫和背景與亮度調整",
                    "核驗日期", "官方來源", { p, t -> "檢查結果：$p/$t 項通過" }, true,
                ) else Labels(
                    "FreeID Photo 合规自检报告", "规格", "尺寸", "体积",
                    { "约 $it KB" }, { a, b -> "（要求 $a–$b KB）" }, { "（上限 $it KB）" }, { "（下限 $it KB）" },
                    "编辑策略", "严格模式（仅裁剪旋转，零 AI 修饰）", "允许温和背景与亮度调整",
                    "核验日期", "官方来源", { p, t -> "检查结果：$p/$t 项通过" }, true,
                )
            }
            l.startsWith("ja") -> Labels(
                "FreeID Photo 規格チェックレポート", "規格", "サイズ", "容量",
                { "約 $it KB" }, { a, b -> "（指定 $a–$b KB）" }, { "（上限 $it KB）" }, { "（下限 $it KB）" },
                "編集ポリシー", "厳格モード（トリミングのみ・AI加工なし）", "背景・明るさの軽微な調整を許可",
                "確認日", "公式ソース", { p, t -> "チェック結果：$p/$t 項目合格" }, false,
            )
            l.startsWith("ko") -> Labels(
                "FreeID Photo 규격 점검 요약", "규격", "크기", "파일 크기",
                { "약 $it KB" }, { a, b -> " (권장 $a–$b KB)" }, { " (상한 $it KB)" }, { " (하한 $it KB)" },
                "편집 정책", "엄격 모드 (자르기/회전만 · AI 보정 없음)", "배경/노출 미세 보정 허용",
                "확인일", "공식 출처", { p, t -> "점검 결과: $p/$t 통과" }, false,
            )
            l.startsWith("fr") -> Labels(
                "FreeID Photo — Bilan de conformité", "Format", "Dimensions", "Poids",
                { "~$it Ko" }, { a, b -> " (cible $a–$b Ko)" }, { " (max $it Ko)" }, { " (min $it Ko)" },
                "Politique d'édition", "Strict (recadrage pur, zéro retouche IA)", "Retouches légères fond/exposition autorisées",
                "Vérifié le", "Source officielle", { p, t -> "Contrôles : $p/$t réussis" }, false,
            )
            l.startsWith("de") -> Labels(
                "FreeID Photo — Prüfbericht", "Format", "Maße", "Dateigröße",
                { "~$it KB" }, { a, b -> " (Ziel $a–$b KB)" }, { " (max. $it KB)" }, { " (min. $it KB)" },
                "Bearbeitung", "Streng (nur Zuschnitt, ohne KI-Retusche)", "Leichte Hintergrund-/Lichtkorrektur erlaubt",
                "Geprüft am", "Offizielle Quelle", { p, t -> "Prüfungen: $p/$t bestanden" }, false,
            )
            l.startsWith("it") -> Labels(
                "FreeID Photo — Riepilogo conformità", "Formato", "Dimensioni", "Peso file",
                { "~$it KB" }, { a, b -> " (limite $a–$b KB)" }, { " (max $it KB)" }, { " (min $it KB)" },
                "Modifica", "Severo (solo ritaglio, zero ritocchi IA)", "Lieve regolazione sfondo/luce consentita",
                "Verificato il", "Fonte ufficiale", { p, t -> "Controlli: $p/$t superati" }, false,
            )
            l.startsWith("es") -> Labels(
                "FreeID Photo — Resumen de cumplimiento", "Formato", "Dimensiones", "Tamaño",
                { "~$it KB" }, { a, b -> " (objetivo $a–$b KB)" }, { " (máx. $it KB)" }, { " (mín. $it KB)" },
                "Política de edición", "Estricto (solo recorte, sin retoques IA)", "Ajustes suaves de fondo/luz permitidos",
                "Verificado el", "Fuente oficial", { p, t -> "Controles: $p/$t aprobados" }, false,
            )
            l.startsWith("nl") -> Labels(
                "FreeID Photo — Conformiteitsoverzicht", "Formaat", "Afmetingen", "Bestandsgrootte",
                { "~$it KB" }, { a, b -> " (doel $a–$b KB)" }, { " (max. $it KB)" }, { " (min. $it KB)" },
                "Bewerking", "Strikt (alleen bijsnijden, zonder AI-bewerking)", "Lichte achtergrond-/lichtaanpassing toegestaan",
                "Gecontroleerd op", "Officiële bron", { p, t -> "Controles: $p/$t geslaagd" }, false,
            )
            l.startsWith("pt") -> Labels(
                "FreeID Photo — Resumo de conformidade", "Formato", "Dimensões", "Tamanho",
                { "~$it KB" }, { a, b -> " (meta $a–$b KB)" }, { " (máx. $it KB)" }, { " (mín. $it KB)" },
                "Edição", "Rígido (apenas corte, sem retoque de IA)", "Ajustes suaves de fundo/luz permitidos",
                "Verificado em", "Fonte oficial", { p, t -> "Verificações: $p/$t aprovadas" }, false,
            )
            else -> Labels(
                "FreeID Photo Compliance Summary", "Spec", "Size", "File size",
                { "~$it KB" }, { a, b -> " (target $a–$b KB)" }, { " (max $it KB)" }, { " (min $it KB)" },
                "Edit policy", "Strict (crop/rotate only, zero AI edits)", "Edits allowed (gentle background/exposure normalization)",
                "Last verified", "Official source", { p, t -> "Checks: $p/$t passed" }, false,
            )
        }
    }

    fun buildText(
        spec: PhotoSpec,
        report: ComplianceReport?,
        byteCount: Int?,
        languageCode: String = "en",
    ): String {
        val lbl = labels(languageCode)
        val sep = if (lbl.useZhMessage) "：" else ": "
        val specName = if (lbl.useZhMessage) spec.displayName.zh else spec.displayName.en
        val sb = StringBuilder()

        sb.appendLine(lbl.title)
        sb.appendLine("${lbl.spec}$sep$specName (${spec.id})")
        sb.appendLine("${lbl.size}$sep${formatMM(spec.outputSize.widthMM)}×${formatMM(spec.outputSize.heightMM)} mm · ${spec.pixelWidth}×${spec.pixelHeight} px · ${spec.dpi} DPI")
        if (byteCount != null && byteCount > 0) {
            val kb = max(1, (byteCount + 512) / 1024)
            val min = spec.fileSpec?.minKB
            val max = spec.fileSpec?.maxKB
            val rangeNote = when {
                min != null && max != null -> lbl.targetRange(min, max)
                max != null -> lbl.targetMax(max)
                min != null -> lbl.targetMin(min)
                else -> ""
            }
            sb.appendLine("${lbl.fileSize}$sep${lbl.approxKB(kb)}$rangeNote")
        }
        val policy = if (spec.digitalEditPolicy == DigitalEditPolicy.STRICT) lbl.strictPolicy else lbl.allowedPolicy
        sb.appendLine("${lbl.editPolicy}$sep$policy")
        sb.appendLine("${lbl.lastVerified}$sep${spec.lastVerified}")
        sb.appendLine("${lbl.officialSource}$sep${spec.officialSourceURL}")
        if (report != null) {
            sb.appendLine(lbl.checks(report.passCount, report.totalCount))
            for (c in report.checks) {
                val mark = when (c.status) {
                    CheckStatus.PASS -> "✓"
                    CheckStatus.WARN -> "!"
                    CheckStatus.FAIL -> "✗"
                }
                sb.appendLine("  $mark ${if (lbl.useZhMessage) c.messageZh else c.messageEn}")
            }
        }
        return sb.toString().trimEnd()
    }

    private fun formatMM(v: Double): String =
        if (v == v.roundToInt().toDouble()) v.roundToInt().toString() else "%.1f".format(v)
}
