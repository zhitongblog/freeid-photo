package com.freeidphoto.app.core

import kotlin.math.pow
import kotlin.math.sqrt

data class RGB(val r: Double, val g: Double, val b: Double)

object ColorMath {
    fun rgbFromHex(hex: String): RGB? {
        val clean = hex.trim().removePrefix("#")
        if (clean.length != 6) return null
        val value = clean.toIntOrNull(16) ?: return null
        return RGB(
            r = ((value shr 16) and 0xFF) / 255.0,
            g = ((value shr 8) and 0xFF) / 255.0,
            b = (value and 0xFF) / 255.0,
        )
    }

    fun deltaE(hexA: String, hexB: String): Double {
        val a = rgbFromHex(hexA) ?: return Double.POSITIVE_INFINITY
        val b = rgbFromHex(hexB) ?: return Double.POSITIVE_INFINITY
        val la = toLab(a)
        val lb = toLab(b)
        val dl = la[0] - lb[0]
        val da = la[1] - lb[1]
        val db = la[2] - lb[2]
        return sqrt(dl * dl + da * da + db * db)
    }

    private fun linearize(c: Double): Double =
        if (c <= 0.04045) c / 12.92 else ((c + 0.055) / 1.055).pow(2.4)

    private fun f(t: Double): Double =
        if (t > 0.008856) t.pow(1.0 / 3.0) else 7.787 * t + 16.0 / 116.0

    private fun toLab(rgb: RGB): DoubleArray {
        val r = linearize(rgb.r)
        val g = linearize(rgb.g)
        val b = linearize(rgb.b)

        val x = (r * 0.4124 + g * 0.3576 + b * 0.1805) / 0.95047
        val y = (r * 0.2126 + g * 0.7152 + b * 0.0722) / 1.00000
        val z = (r * 0.0193 + g * 0.1192 + b * 0.9505) / 1.08883

        val fx = f(x)
        val fy = f(y)
        val fz = f(z)
        return doubleArrayOf(116.0 * fy - 16.0, 500.0 * (fx - fy), 200.0 * (fy - fz))
    }
}
