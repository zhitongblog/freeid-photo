package com.freeidphoto.app.core

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import kotlin.math.roundToInt

@Serializable
data class LocalizedText(
    val en: String,
    val zh: String = en,
) {
    fun text(isZh: Boolean): String = if (isZh) zh else en
}

@Serializable
data class OutputSize(
    val widthMM: Double,
    val heightMM: Double,
)

@Serializable
data class MMRange(
    val min: Double,
    val max: Double,
) {
    val midpoint: Double get() = (min + max) / 2.0
    operator fun contains(value: Double): Boolean = value in min..max
}

@Serializable
data class BackgroundRule(
    val name: LocalizedText,
    val hex: String,
    val toleranceDeltaE: Double = 12.0,
    val minUniformity: Double = 0.85,
)

@Serializable
enum class DigitalEditPolicy {
    @SerialName("strict") STRICT,
    @SerialName("allowed") ALLOWED,
}

@Serializable
data class ExpressionRule(
    val neutral: Boolean = true,
    val mouthClosed: Boolean = true,
    val eyesOpen: Boolean = true,
)

@Serializable
enum class GlassesRule {
    @SerialName("forbidden") FORBIDDEN,
    @SerialName("allowedNoGlare") ALLOWED_NO_GLARE,
    @SerialName("allowed") ALLOWED,
}

@Serializable
data class FileSpec(
    val pixelWidth: Int? = null,
    val pixelHeight: Int? = null,
    val minKB: Int? = null,
    val maxKB: Int? = null,
    val format: String = "jpeg",
)

@Serializable
data class PhotoSpec(
    val id: String,
    val country: String,
    val docType: String,
    val displayName: LocalizedText,
    val outputSize: OutputSize,
    val dpi: Int = 300,
    val headHeight: MMRange,
    val eyeLineFromBottom: MMRange,
    val background: BackgroundRule,
    val digitalEditPolicy: DigitalEditPolicy,
    val expression: ExpressionRule = ExpressionRule(),
    val glasses: GlassesRule = GlassesRule.ALLOWED_NO_GLARE,
    val fileSpec: FileSpec? = null,
    val officialSourceURL: String,
    val lastVerified: String,
) {
    val pixelWidth: Int
        get() = fileSpec?.pixelWidth ?: (outputSize.widthMM / 25.4 * dpi).roundToInt()

    val pixelHeight: Int
        get() = fileSpec?.pixelHeight ?: (outputSize.heightMM / 25.4 * dpi).roundToInt()

    fun withMaxKBOverride(maxKB: Int?): PhotoSpec {
        if (maxKB == null) return this
        val current = fileSpec ?: FileSpec(pixelWidth = pixelWidth, pixelHeight = pixelHeight)
        return copy(fileSpec = current.copy(maxKB = maxKB))
    }

    companion object {
        fun custom(
            widthMM: Double,
            heightMM: Double,
            dpi: Int = 300,
            bgHex: String = "#FFFFFF",
            minKB: Int? = null,
            maxKB: Int? = null,
        ): PhotoSpec {
            val w = widthMM.coerceIn(15.0, 200.0)
            val h = heightMM.coerceIn(15.0, 200.0)
            val id = "custom-${w.roundToInt()}x${h.roundToInt()}"
            return PhotoSpec(
                id = id,
                country = "CUSTOM",
                docType = "general",
                displayName = LocalizedText(
                    en = "Custom ${w.roundToInt()}×${h.roundToInt()} mm",
                    zh = "自定义 ${w.roundToInt()}×${h.roundToInt()} 毫米",
                ),
                outputSize = OutputSize(w, h),
                dpi = dpi,
                headHeight = MMRange(h * 0.50, h * 0.72),
                eyeLineFromBottom = MMRange(h * 0.48, h * 0.68),
                background = BackgroundRule(
                    name = LocalizedText(en = "White", zh = "纯白"),
                    hex = bgHex,
                ),
                digitalEditPolicy = DigitalEditPolicy.ALLOWED,
                fileSpec = if (minKB != null || maxKB != null) FileSpec(minKB = minKB, maxKB = maxKB) else null,
                officialSourceURL = "https://doaipm.com",
                lastVerified = "2026-12-26",
            )
        }

        fun customPixels(
            widthPX: Int,
            heightPX: Int,
            dpi: Int = 300,
            bgHex: String = "#FFFFFF",
            minKB: Int? = null,
            maxKB: Int? = null,
        ): PhotoSpec {
            val pw = widthPX.coerceIn(100, 4000)
            val ph = heightPX.coerceIn(100, 4000)
            val wMM = pw * 25.4 / dpi
            val hMM = ph * 25.4 / dpi
            return PhotoSpec(
                id = "custom-${pw}x${ph}px",
                country = "CUSTOM",
                docType = "general",
                displayName = LocalizedText(
                    en = "Custom ${pw}×${ph} px",
                    zh = "自定义 ${pw}×${ph} 像素",
                ),
                outputSize = OutputSize(wMM, hMM),
                dpi = dpi,
                headHeight = MMRange(hMM * 0.50, hMM * 0.72),
                eyeLineFromBottom = MMRange(hMM * 0.48, hMM * 0.68),
                background = BackgroundRule(
                    name = LocalizedText(en = "White", zh = "纯白"),
                    hex = bgHex,
                ),
                digitalEditPolicy = DigitalEditPolicy.ALLOWED,
                fileSpec = FileSpec(pixelWidth = pw, pixelHeight = ph, minKB = minKB, maxKB = maxKB),
                officialSourceURL = "https://doaipm.com",
                lastVerified = "2026-12-26",
            )
        }
    }
}
