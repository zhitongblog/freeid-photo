package com.freeidphoto.app.ui

import android.content.Intent
import android.graphics.Bitmap
import androidx.compose.foundation.Image
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.Button
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.FilterChip
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.ModalBottomSheet
import androidx.compose.material3.OutlinedButton
import androidx.compose.material3.Switch
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.material3.rememberModalBottomSheetState
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableDoubleStateOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.asImageBitmap
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import com.freeidphoto.app.BrandLang
import com.freeidphoto.app.CutGuideStyle
import com.freeidphoto.app.ImageExporter
import com.freeidphoto.app.PrintPaper
import com.freeidphoto.app.S
import com.freeidphoto.app.core.PhotoSpec
import java.io.ByteArrayOutputStream

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun PrintSheetSheet(
    photo: Bitmap,
    spec: PhotoSpec,
    onDismiss: () -> Unit,
) {
    val context = LocalContext.current
    val isZh = BrandLang.current == BrandLang.ZH || BrandLang.current == BrandLang.ZH_TW
    var paper by remember { mutableStateOf(PrintPaper.FOUR_BY_SIX) }
    var cutStyle by remember { mutableStateOf(CutGuideStyle.SOLID) }
    var gapMM by remember { mutableDoubleStateOf(2.0) }
    var includeMemo by remember { mutableStateOf(false) }
    var savedBanner by remember { mutableStateOf(false) }

    val memo = if (includeMemo) {
        "FreeID · ${spec.displayName.text(isZh)} · ${spec.pixelWidth}×${spec.pixelHeight}px"
    } else null

    val (sheetBitmap, copies) = remember(photo, spec, paper, cutStyle, gapMM, memo) {
        ImageExporter.renderPrintSheet(photo, spec, paper, gapMM, cutStyle, memo)
    }

    ModalBottomSheet(
        onDismissRequest = onDismiss,
        sheetState = rememberModalBottomSheetState(skipPartiallyExpanded = true),
    ) {
        Column(
            modifier = Modifier
                .fillMaxWidth()
                .verticalScroll(rememberScrollState())
                .padding(horizontal = 16.dp, vertical = 8.dp),
            verticalArrangement = Arrangement.spacedBy(12.dp),
        ) {
            Row(
                modifier = Modifier.fillMaxWidth(),
                horizontalArrangement = Arrangement.SpaceBetween,
                verticalAlignment = Alignment.CenterVertically,
            ) {
                Text("${S.printSheet.t} ($copies×)", style = MaterialTheme.typography.titleMedium, fontWeight = FontWeight.Bold)
                TextButton(onClick = onDismiss) { Text(S.done.t) }
            }

            Image(
                bitmap = sheetBitmap.asImageBitmap(),
                contentDescription = S.printSheet.t,
                contentScale = ContentScale.Fit,
                modifier = Modifier.fillMaxWidth().height(220.dp),
            )

            Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                PrintPaper.entries.forEach { p ->
                    FilterChip(
                        selected = paper == p,
                        onClick = { paper = p; savedBanner = false },
                        label = { Text(p.label) },
                    )
                }
            }

            Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                listOf(
                    CutGuideStyle.SOLID to S.printCutSolid.t,
                    CutGuideStyle.DASHED to S.printCutDashed.t,
                    CutGuideStyle.NONE to S.printCutNone.t,
                ).forEach { (style, label) ->
                    FilterChip(selected = cutStyle == style, onClick = { cutStyle = style }, label = { Text(label) })
                }
            }

            Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                Text(S.printGapLabel.t, style = MaterialTheme.typography.bodyMedium)
                listOf(0.0, 2.0, 4.0).forEach { g ->
                    FilterChip(selected = gapMM == g, onClick = { gapMM = g }, label = { Text("${g.toInt()} mm") })
                }
            }

            Row(
                modifier = Modifier.fillMaxWidth(),
                horizontalArrangement = Arrangement.SpaceBetween,
                verticalAlignment = Alignment.CenterVertically,
            ) {
                Text(S.printMemoToggle.t, style = MaterialTheme.typography.bodyMedium)
                Switch(checked = includeMemo, onCheckedChange = { includeMemo = it })
            }

            Row(modifier = Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.spacedBy(10.dp)) {
                Button(
                    onClick = {
                        val baos = ByteArrayOutputStream()
                        sheetBitmap.compress(Bitmap.CompressFormat.JPEG, 95, baos)
                        savedBanner = ImageExporter.saveJpegToGallery(
                            context, baos.toByteArray(), "freeid_sheet_${spec.id}_${paper.name.lowercase()}.jpg",
                        )
                    },
                    modifier = Modifier.weight(1f),
                ) {
                    Text(if (savedBanner) S.saved.t else S.save.t)
                }
                OutlinedButton(
                    onClick = {
                        val pdfBytes = ImageExporter.renderPrintSheetPdf(sheetBitmap, paper)
                        val uri = ImageExporter.writeTempFile(context, pdfBytes, "freeid_sheet_${spec.id}.pdf")
                        val shareIntent = Intent(Intent.ACTION_SEND).apply {
                            type = "application/pdf"
                            putExtra(Intent.EXTRA_STREAM, uri)
                            addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
                        }
                        context.startActivity(Intent.createChooser(shareIntent, S.printAction.t))
                    },
                    modifier = Modifier.weight(1f),
                ) {
                    Text(S.printAction.t)
                }
            }
            Spacer(Modifier.height(16.dp))
        }
    }
}
