package com.freeidphoto.app.core

import kotlin.math.abs

data class FaceMetrics(
    val faceCount: Int,
    val headHeightFraction: Double,
    val eyeLineFromBottomFraction: Double,
    val faceCenterXFraction: Double,
    val rollDegrees: Double = 0.0,
    val yawDegrees: Double = 0.0,
    val pitchDegrees: Double = 0.0,
    val eyesOpen: Boolean = true,
    val mouthClosed: Boolean = true,
    val neutralExpression: Boolean = true,
    val wearingGlasses: Boolean = false,
    val lensGlareDetected: Boolean = false,
    val exposureBrightness: Double = 0.5,
    val faceLightingUniformity: Double = 0.9,
    val backgroundHex: String = "#FFFFFF",
    val backgroundUniformity: Double = 0.95,
)

enum class CheckStatus { PASS, WARN, FAIL }

data class ComplianceCheck(
    val id: String,
    val status: CheckStatus,
    val messageEn: String,
    val messageZh: String,
)

data class ComplianceReport(
    val specId: String,
    val checks: List<ComplianceCheck>,
) {
    val isCompliant: Boolean get() = checks.none { it.status == CheckStatus.FAIL }
    val passCount: Int get() = checks.count { it.status == CheckStatus.PASS }
    val totalCount: Int get() = checks.size
}

object SpecValidator {
    fun validate(metrics: FaceMetrics, spec: PhotoSpec): ComplianceReport {
        val checks = mutableListOf<ComplianceCheck>()
        val isStrict = spec.digitalEditPolicy == DigitalEditPolicy.STRICT

        // 1. Face count
        when {
            metrics.faceCount == 0 -> checks.add(
                ComplianceCheck("faceCount", CheckStatus.FAIL, "No face detected", "未检测到人脸")
            )
            metrics.faceCount > 1 -> checks.add(
                ComplianceCheck("faceCount", CheckStatus.FAIL, "Multiple faces detected", "检测到多张人脸")
            )
            else -> checks.add(
                ComplianceCheck("faceCount", CheckStatus.PASS, "Single face detected", "单人正脸")
            )
        }

        if (metrics.faceCount != 1) {
            return ComplianceReport(spec.id, checks)
        }

        // 2. Head height
        val headMM = metrics.headHeightFraction * spec.outputSize.heightMM
        checks.add(
            if (headMM in spec.headHeight) {
                ComplianceCheck("headHeight", CheckStatus.PASS, "Head height within spec", "头高占比合格")
            } else {
                ComplianceCheck(
                    "headHeight",
                    if (isStrict) CheckStatus.FAIL else CheckStatus.WARN,
                    "Head height outside official range",
                    "头高略超出官方范围",
                )
            }
        )

        // 3. Eye line
        val eyeMM = metrics.eyeLineFromBottomFraction * spec.outputSize.heightMM
        checks.add(
            if (eyeMM in spec.eyeLineFromBottom) {
                ComplianceCheck("eyeLine", CheckStatus.PASS, "Eye line within spec", "眼睛位置合格")
            } else {
                ComplianceCheck(
                    "eyeLine",
                    if (isStrict) CheckStatus.FAIL else CheckStatus.WARN,
                    "Eye line outside official range",
                    "眼睛高度略偏离范围",
                )
            }
        )

        // 4. Centering
        val offCenter = abs(metrics.faceCenterXFraction - 0.5)
        checks.add(
            if (offCenter <= 0.08) {
                ComplianceCheck("centering", CheckStatus.PASS, "Face centered", "人脸居中")
            } else {
                ComplianceCheck(
                    "centering",
                    if (isStrict) CheckStatus.FAIL else CheckStatus.WARN,
                    "Face is off-center",
                    "人脸略偏离中心",
                )
            }
        )

        // 5. Pose
        val tilted = abs(metrics.rollDegrees) > 5.0 || abs(metrics.yawDegrees) > 8.0 || abs(metrics.pitchDegrees) > 8.0
        checks.add(
            if (!tilted) {
                ComplianceCheck("pose", CheckStatus.PASS, "Head straight", "头部端正")
            } else {
                ComplianceCheck("pose", CheckStatus.FAIL, "Keep head straight and look at camera", "请坐正并直视镜头")
            }
        )

        // 6. Eyes & expression (advisory)
        if (spec.expression.eyesOpen) {
            checks.add(
                if (metrics.eyesOpen) ComplianceCheck("eyesOpen", CheckStatus.PASS, "Eyes open", "双眼睁开")
                else ComplianceCheck("eyesOpen", CheckStatus.WARN, "Keep eyes open", "请睁开双眼")
            )
        }
        if (spec.expression.mouthClosed) {
            checks.add(
                if (metrics.mouthClosed) ComplianceCheck("mouthClosed", CheckStatus.PASS, "Mouth closed", "嘴部闭合")
                else ComplianceCheck("mouthClosed", CheckStatus.WARN, "Keep mouth closed", "请轻闭嘴唇")
            )
        }
        if (spec.expression.neutral) {
            checks.add(
                if (metrics.neutralExpression) ComplianceCheck("neutral", CheckStatus.PASS, "Neutral expression", "表情自然")
                else ComplianceCheck("neutral", CheckStatus.WARN, "Keep a neutral expression", "请保持自然表情")
            )
        }

        // 7. Glasses
        if (metrics.wearingGlasses) {
            val status = when {
                spec.glasses == GlassesRule.FORBIDDEN -> CheckStatus.WARN
                metrics.lensGlareDetected -> CheckStatus.WARN
                else -> CheckStatus.PASS
            }
            val msgEn = if (metrics.lensGlareDetected) "Lens glare detected" else if (spec.glasses == GlassesRule.FORBIDDEN) "Glasses may be rejected" else "Glasses OK"
            val msgZh = if (metrics.lensGlareDetected) "检测到镜片反光" else if (spec.glasses == GlassesRule.FORBIDDEN) "此规格建议摘除眼镜" else "眼镜可接受"
            checks.add(ComplianceCheck("glasses", status, msgEn, msgZh))
        } else {
            checks.add(ComplianceCheck("glasses", CheckStatus.PASS, "No glasses", "未戴眼镜"))
        }

        // 8. Exposure & lighting
        val exposureOk = metrics.exposureBrightness in 0.28..0.85
        checks.add(
            if (exposureOk) ComplianceCheck("exposure", CheckStatus.PASS, "Exposure balanced", "曝光正常")
            else ComplianceCheck(
                "exposure",
                if (isStrict) CheckStatus.FAIL else CheckStatus.WARN,
                if (metrics.exposureBrightness < 0.28) "Image too dark" else "Image too bright",
                if (metrics.exposureBrightness < 0.28) "画面偏暗" else "画面过亮",
            )
        )

        checks.add(
            if (metrics.faceLightingUniformity >= 0.72) {
                ComplianceCheck("faceLighting", CheckStatus.PASS, "Even face lighting", "面部光线均匀")
            } else {
                ComplianceCheck(
                    "faceLighting",
                    if (isStrict) CheckStatus.FAIL else CheckStatus.WARN,
                    "Uneven face shadow detected",
                    "检测到面部阴影",
                )
            }
        )

        // 9. Background uniformity & color
        checks.add(
            if (metrics.backgroundUniformity >= spec.background.minUniformity) {
                ComplianceCheck("background.uniformity", CheckStatus.PASS, "Background uniform", "背景均匀")
            } else {
                ComplianceCheck("background.uniformity", CheckStatus.FAIL, "Background uneven", "背景不够均匀")
            }
        )

        val delta = ColorMath.deltaE(metrics.backgroundHex, spec.background.hex)
        checks.add(
            if (delta <= spec.background.toleranceDeltaE) {
                ComplianceCheck("background.color", CheckStatus.PASS, "Background color matches", "背景颜色符合要求")
            } else {
                ComplianceCheck(
                    "background.color",
                    if (isStrict) CheckStatus.FAIL else CheckStatus.WARN,
                    "Background color differs from spec",
                    "背景颜色与规格不符",
                )
            }
        )

        return ComplianceReport(spec.id, checks)
    }
}
