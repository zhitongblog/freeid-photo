package com.freeidphoto.app.core

import kotlin.math.max
import kotlin.math.roundToInt

object ComplianceSummary {
    fun buildText(
        spec: PhotoSpec,
        report: ComplianceReport?,
        byteCount: Int?,
        languageCode: String = "en",
    ): String {
        val isZh = languageCode.lowercase().startsWith("zh")
        val sb = StringBuilder()

        if (isZh) {
            sb.appendLine("FreeID Photo 合规自检报告")
            sb.appendLine("规格：${spec.displayName.zh} (${spec.id})")
            sb.appendLine("尺寸：${formatMM(spec.outputSize.widthMM)}×${formatMM(spec.outputSize.heightMM)} mm · ${spec.pixelWidth}×${spec.pixelHeight} px · ${spec.dpi} DPI")
            if (byteCount != null && byteCount > 0) {
                val kb = max(1, (byteCount + 512) / 1024)
                sb.appendLine("体积：约 $kb KB${formatTargetKB(spec, true)}")
            }
            val policy = if (spec.digitalEditPolicy == DigitalEditPolicy.STRICT) {
                "严格模式（仅裁剪旋转，零 AI 修饰）"
            } else {
                "允许温和背景与亮度调整"
            }
            sb.appendLine("编辑策略：$policy")
            sb.appendLine("核验日期：${spec.lastVerified}")
            sb.appendLine("官方来源：${spec.officialSourceURL}")
            if (report != null) {
                sb.appendLine("检查结果：${report.passCount}/${report.totalCount} 项通过")
                for (c in report.checks) {
                    val mark = when (c.status) {
                        CheckStatus.PASS -> "✓"
                        CheckStatus.WARN -> "!"
                        CheckStatus.FAIL -> "✗"
                    }
                    sb.appendLine("  $mark ${c.messageZh}")
                }
            }
        } else {
            sb.appendLine("FreeID Photo Compliance Summary")
            sb.appendLine("Spec: ${spec.displayName.en} (${spec.id})")
            sb.appendLine("Size: ${formatMM(spec.outputSize.widthMM)}×${formatMM(spec.outputSize.heightMM)} mm · ${spec.pixelWidth}×${spec.pixelHeight} px · ${spec.dpi} DPI")
            if (byteCount != null && byteCount > 0) {
                val kb = max(1, (byteCount + 512) / 1024)
                sb.appendLine("File size: ~$kb KB${formatTargetKB(spec, false)}")
            }
            val policy = if (spec.digitalEditPolicy == DigitalEditPolicy.STRICT) {
                "Strict (crop/rotate only, zero AI edits)"
            } else {
                "Edits allowed (gentle background/exposure normalization)"
            }
            sb.appendLine("Edit policy: $policy")
            sb.appendLine("Last verified: ${spec.lastVerified}")
            sb.appendLine("Official source: ${spec.officialSourceURL}")
            if (report != null) {
                sb.appendLine("Checks: ${report.passCount}/${report.totalCount} passed")
                for (c in report.checks) {
                    val mark = when (c.status) {
                        CheckStatus.PASS -> "✓"
                        CheckStatus.WARN -> "!"
                        CheckStatus.FAIL -> "✗"
                    }
                    sb.appendLine("  $mark ${c.messageEn}")
                }
            }
        }

        return sb.toString().trimEnd()
    }

    private fun formatMM(v: Double): String =
        if (v == v.roundToInt().toDouble()) v.roundToInt().toString() else "%.1f".format(v)

    private fun formatTargetKB(spec: PhotoSpec, isZh: Boolean): String {
        val min = spec.fileSpec?.minKB
        val max = spec.fileSpec?.maxKB
        return when {
            min != null && max != null -> if (isZh) "（要求 $min–$max KB）" else " (target $min–$max KB)"
            max != null -> if (isZh) "（上限 $max KB）" else " (max $max KB)"
            min != null -> if (isZh) "（下限 $min KB）" else " (min $min KB)"
            else -> ""
        }
    }
}
