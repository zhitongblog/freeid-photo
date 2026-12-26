package com.freeidphoto.app

import android.content.ContentValues
import android.content.Context
import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.DashPathEffect
import android.graphics.Paint
import android.graphics.Rect
import android.graphics.RectF
import android.graphics.pdf.PdfDocument
import android.net.Uri
import android.os.Build
import android.os.Environment
import android.provider.MediaStore
import androidx.core.content.FileProvider
import com.freeidphoto.app.core.PhotoSpec
import java.io.ByteArrayOutputStream
import java.io.File
import kotlin.math.floor
import kotlin.math.max
import kotlin.math.min
import kotlin.math.roundToInt

enum class PrintPaper(val label: String, val widthMM: Double, val heightMM: Double) {
    FOUR_BY_SIX("4×6\"", 152.4, 101.6),
    L_SIZE("L (89×127)", 127.0, 89.0),
    FIVE_BY_SEVEN("5×7\"", 177.8, 127.0),
    A4("A4", 210.0, 297.0),
}

enum class CutGuideStyle { SOLID, DASHED, NONE }

object ImageExporter {
    fun cropAndEncode(
        source: Bitmap,
        spec: PhotoSpec,
        maxKBOverride: Int? = null,
    ): ByteArray {
        val targetW = spec.pixelWidth
        val targetH = spec.pixelHeight
        val targetAspect = targetW.toFloat() / targetH.toFloat()
        val srcAspect = source.width.toFloat() / source.height.toFloat()

        val cropRect = if (srcAspect > targetAspect) {
            val w = (source.height * targetAspect).roundToInt()
            val left = (source.width - w) / 2
            Rect(left, 0, left + w, source.height)
        } else {
            val h = (source.width / targetAspect).roundToInt()
            val top = (source.height - h) / 2
            Rect(0, top, source.width, top + h)
        }

        val out = Bitmap.createBitmap(targetW, targetH, Bitmap.Config.ARGB_8888)
        val canvas = Canvas(out)
        val bg = try { Color.parseColor(spec.background.hex) } catch (_: Exception) { Color.WHITE }
        canvas.drawColor(bg)
        canvas.drawBitmap(source, cropRect, Rect(0, 0, targetW, targetH), Paint(Paint.ANTI_ALIAS_FLAG or Paint.FILTER_BITMAP_FLAG))

        val effectiveMaxKB = maxKBOverride ?: spec.fileSpec?.maxKB
        val maxBytes = effectiveMaxKB?.let { it * 1024 }
        var quality = 92
        var bytes: ByteArray
        do {
            val baos = ByteArrayOutputStream()
            out.compress(Bitmap.CompressFormat.JPEG, quality, baos)
            bytes = baos.toByteArray()
            quality -= 6
        } while (maxBytes != null && bytes.size > maxBytes && quality >= 30)

        out.recycle()
        return bytes
    }

    fun copiesPerSheet(spec: PhotoSpec, paper: PrintPaper, gapMM: Double = 2.0): Int {
        val g = gapMM.coerceIn(0.0, 8.0)
        val cols = max(1, floor((paper.widthMM + g) / (spec.outputSize.widthMM + g)).toInt())
        val rows = max(1, floor((paper.heightMM + g) / (spec.outputSize.heightMM + g)).toInt())
        return cols * rows
    }

    fun renderPrintSheet(
        photo: Bitmap,
        spec: PhotoSpec,
        paper: PrintPaper,
        gapMM: Double = 2.0,
        cutStyle: CutGuideStyle = CutGuideStyle.SOLID,
        memoText: String? = null,
    ): Pair<Bitmap, Int> {
        val pxPerMM = spec.dpi / 25.4
        val sheetW = (paper.widthMM * pxPerMM).roundToInt()
        val sheetH = (paper.heightMM * pxPerMM).roundToInt()
        val cellW = (spec.outputSize.widthMM * pxPerMM).roundToInt()
        val cellH = (spec.outputSize.heightMM * pxPerMM).roundToInt()
        val gapPx = (gapMM.coerceIn(0.0, 8.0) * pxPerMM).roundToInt()

        val cols = max(1, (sheetW + gapPx) / max(1, cellW + gapPx))
        val rows = max(1, (sheetH + gapPx) / max(1, cellH + gapPx))

        val blockW = cols * cellW + (cols - 1) * gapPx
        val blockH = rows * cellH + (rows - 1) * gapPx
        val startX = (sheetW - blockW) / 2
        val startY = max(0, (sheetH - blockH) / 2 - if (!memoText.isNullOrBlank()) 18 else 0)

        val sheet = Bitmap.createBitmap(sheetW, sheetH, Bitmap.Config.ARGB_8888)
        val canvas = Canvas(sheet)
        canvas.drawColor(Color.WHITE)

        val imgPaint = Paint(Paint.ANTI_ALIAS_FLAG or Paint.FILTER_BITMAP_FLAG)
        val linePaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = Color.rgb(180, 180, 180)
            style = Paint.Style.STROKE
            strokeWidth = max(1f, (pxPerMM * 0.15).toFloat())
            if (cutStyle == CutGuideStyle.DASHED) {
                pathEffect = DashPathEffect(floatArrayOf(12f, 10f), 0f)
            }
        }

        for (r in 0 until rows) {
            for (c in 0 until cols) {
                val left = startX + c * (cellW + gapPx)
                val top = startY + r * (cellH + gapPx)
                val dst = RectF(left.toFloat(), top.toFloat(), (left + cellW).toFloat(), (top + cellH).toFloat())
                canvas.drawBitmap(photo, null, dst, imgPaint)
                if (cutStyle != CutGuideStyle.NONE) {
                    canvas.drawRect(dst, linePaint)
                }
            }
        }

        if (!memoText.isNullOrBlank()) {
            val textPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
                color = Color.rgb(115, 115, 115)
                textSize = max(18f, min(sheetH * 0.02f, 34f))
                textAlign = Paint.Align.CENTER
            }
            val baseline = sheetH - max(18f, textPaint.textSize * 0.8f)
            canvas.drawText(memoText, sheetW / 2f, baseline, textPaint)
        }

        return sheet to (cols * rows)
    }

    fun renderPrintSheetPdf(sheet: Bitmap, paper: PrintPaper): ByteArray {
        val pageW = (paper.widthMM * 72.0 / 25.4).roundToInt()
        val pageH = (paper.heightMM * 72.0 / 25.4).roundToInt()
        val doc = PdfDocument()
        val pageInfo = PdfDocument.PageInfo.Builder(pageW, pageH, 1).create()
        val page = doc.startPage(pageInfo)
        page.canvas.drawBitmap(sheet, null, Rect(0, 0, pageW, pageH), Paint(Paint.FILTER_BITMAP_FLAG))
        doc.finishPage(page)
        val baos = ByteArrayOutputStream()
        doc.writeTo(baos)
        doc.close()
        return baos.toByteArray()
    }

    fun saveJpegToGallery(context: Context, bytes: ByteArray, fileName: String): Boolean {
        val resolver = context.contentResolver
        val values = ContentValues().apply {
            put(MediaStore.Images.Media.DISPLAY_NAME, fileName)
            put(MediaStore.Images.Media.MIME_TYPE, "image/jpeg")
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                put(MediaStore.Images.Media.RELATIVE_PATH, "${Environment.DIRECTORY_PICTURES}/FreeIDPhoto")
                put(MediaStore.Images.Media.IS_PENDING, 1)
            }
        }
        val uri = resolver.insert(MediaStore.Images.Media.EXTERNAL_CONTENT_URI, values) ?: return false
        return try {
            resolver.openOutputStream(uri)?.use { it.write(bytes) } ?: return false
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                values.clear()
                values.put(MediaStore.Images.Media.IS_PENDING, 0)
                resolver.update(uri, values, null, null)
            }
            true
        } catch (_: Exception) {
            resolver.delete(uri, null, null)
            false
        }
    }

    fun writeTempFile(context: Context, bytes: ByteArray, fileName: String): Uri {
        val dir = File(context.cacheDir, "exports").apply { mkdirs() }
        val file = File(dir, fileName)
        file.writeBytes(bytes)
        return FileProvider.getUriForFile(context, "${context.packageName}.fileprovider", file)
    }
}
