package com.freeidphoto.app.core

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNotNull
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

class SpecLibraryTest {

    @Test
    fun loadsAll36BundledSpecs() {
        val lib = SpecLibrary.loadFromClassLoader()
        assertTrue("expected >= 36 specs, got ${lib.specs.size}", lib.specs.size >= 36)
        assertTrue("expected >= 20 countries, got ${lib.countries.size}", lib.countries.size >= 20)
        assertNotNull(lib.spec("us-passport"))
        assertNotNull(lib.spec("cn-1inch"))
        assertNotNull(lib.spec("cn-cet"))
        assertNotNull(lib.spec("es-passport"))
        assertNotNull(lib.spec("nl-passport"))
        assertNotNull(lib.spec("th-visa"))
        assertNotNull(lib.spec("kr-visa"))
        assertNotNull(lib.spec("sg-visa"))
    }

    @Test
    fun specIdsAreUniqueAndHaveValidRanges() {
        val lib = SpecLibrary.loadFromClassLoader()
        assertEquals(lib.specs.size, lib.specs.map { it.id }.toSet().size)
        for (s in lib.specs) {
            assertTrue("${s.id} URL", s.officialSourceURL.startsWith("http"))
            assertTrue("${s.id} verified", s.lastVerified.isNotBlank())
            assertTrue("${s.id} head range", s.headHeight.min < s.headHeight.max)
            assertTrue("${s.id} eye range", s.eyeLineFromBottom.min < s.eyeLineFromBottom.max)
        }
    }

    @Test
    fun customSpecAndMaxKBOverride() {
        val mm = PhotoSpec.custom(33.0, 48.0, minKB = 20, maxKB = 100)
        assertEquals("custom-33x48", mm.id)
        assertEquals(20, mm.fileSpec?.minKB)
        assertEquals(100, mm.fileSpec?.maxKB)

        val px = PhotoSpec.customPixels(295, 413, maxKB = 80)
        assertEquals(295, px.pixelWidth)
        assertEquals(413, px.pixelHeight)
        assertEquals(40, px.withMaxKBOverride(40).fileSpec?.maxKB)
    }
}

class ColorMathTest {
    @Test
    fun identicalColorsHaveZeroDeltaE() {
        assertEquals(0.0, ColorMath.deltaE("#FFFFFF", "#FFFFFF"), 0.001)
    }

    @Test
    fun whiteVsBlueIsLarge() {
        assertTrue(ColorMath.deltaE("#FFFFFF", "#3366CC") > 30.0)
    }

    @Test
    fun malformedHexIsInfinite() {
        assertEquals(Double.POSITIVE_INFINITY, ColorMath.deltaE("invalid", "#FFFFFF"), 0.0)
    }
}

class SpecValidatorTest {
    private fun compliantMetrics(spec: PhotoSpec) = FaceMetrics(
        faceCount = 1,
        headHeightFraction = spec.headHeight.midpoint / spec.outputSize.heightMM,
        eyeLineFromBottomFraction = spec.eyeLineFromBottom.midpoint / spec.outputSize.heightMM,
        faceCenterXFraction = 0.5,
        backgroundHex = spec.background.hex,
        backgroundUniformity = 0.98,
    )

    @Test
    fun everyBundledSpecHasCompliantConfiguration() {
        val lib = SpecLibrary.loadFromClassLoader()
        for (spec in lib.specs) {
            val report = SpecValidator.validate(compliantMetrics(spec), spec)
            assertTrue("${spec.id} should pass: ${report.checks}", report.isCompliant)
        }
    }

    @Test
    fun noFaceAndMultipleFacesFail() {
        val spec = SpecLibrary.loadFromClassLoader().spec("us-passport")!!
        assertFalse(SpecValidator.validate(compliantMetrics(spec).copy(faceCount = 0), spec).isCompliant)
        assertFalse(SpecValidator.validate(compliantMetrics(spec).copy(faceCount = 2), spec).isCompliant)
    }

    @Test
    fun strictSpecFailsWrongBackgroundWhileAllowedWarns() {
        val lib = SpecLibrary.loadFromClassLoader()
        val us = lib.spec("us-passport")!!
        val cn = lib.spec("cn-1inch")!!
        val usReport = SpecValidator.validate(compliantMetrics(us).copy(backgroundHex = "#3366CC"), us)
        val cnReport = SpecValidator.validate(compliantMetrics(cn).copy(backgroundHex = "#3366CC"), cn)
        assertFalse(usReport.isCompliant)
        assertTrue(cnReport.isCompliant)
        assertEquals(CheckStatus.WARN, cnReport.checks.first { it.id == "background.color" }.status)
    }
}

class ComplianceSummaryTest {
    @Test
    fun buildsLocalizedEnglishAndChineseSummaries() {
        val spec = SpecLibrary.loadFromClassLoader().spec("us-passport")!!
        val report = SpecValidator.validate(
            FaceMetrics(
                faceCount = 1,
                headHeightFraction = spec.headHeight.midpoint / spec.outputSize.heightMM,
                eyeLineFromBottomFraction = spec.eyeLineFromBottom.midpoint / spec.outputSize.heightMM,
                faceCenterXFraction = 0.5,
                backgroundHex = spec.background.hex,
            ),
            spec,
        )
        val en = ComplianceSummary.buildText(spec, report, 102400, "en")
        assertTrue(en.contains("zero AI edits"))
        assertTrue(en.contains("~100 KB"))
        assertTrue(en.contains("us-passport"))

        val zh = ComplianceSummary.buildText(spec, report, 102400, "zh-Hans")
        assertTrue(zh.contains("零 AI 修饰"))
        assertTrue(zh.contains("约 100 KB"))

        val markers = listOf(
            "zh-Hant" to "合規自檢報告",
            "ja" to "規格チェックレポート",
            "ko" to "규격 점검 요약",
            "fr-FR" to "Bilan de conformité",
            "de-DE" to "Prüfbericht",
            "it" to "Riepilogo conformità",
            "es-MX" to "Resumen de cumplimiento",
            "nl-NL" to "Conformiteitsoverzicht",
            "pt-BR" to "Resumo de conformidade",
        )
        for ((lang, marker) in markers) {
            val out = ComplianceSummary.buildText(spec, null, 64 * 1024, lang)
            assertTrue("Expected $lang to contain $marker", out.contains(marker))
        }
    }
}

class SupporterCatalogTest {
    @Test
    fun tiersAreUniqueAndMergeFiltersUnknownIds() {
        assertEquals(3, SupporterTier.entries.size)
        assertEquals(3, SupporterTier.productIds.size)
        assertNull(SupporterTier.fromProductId("bad.id"))

        val empty = SupporterRecord.EMPTY
        assertFalse(empty.isSupporter)
        assertEquals(empty, empty.merging(listOf("unknown")))

        val merged = empty.merging(listOf(SupporterTier.COFFEE.productId, SupporterTier.COFFEE.productId), nowMillis = 123L)
        assertTrue(merged.isSupporter)
        assertTrue(merged.hasPurchased(SupporterTier.COFFEE))
        assertFalse(merged.hasPurchased(SupporterTier.FEAST))
        assertEquals(listOf(SupporterTier.COFFEE.productId), merged.normalizedPurchasedIds)
        assertEquals(123L, merged.updatedAtMillis)
    }
}
