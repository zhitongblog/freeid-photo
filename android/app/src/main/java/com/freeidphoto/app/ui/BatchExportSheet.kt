package com.freeidphoto.app.ui

import android.content.Intent
import android.graphics.Bitmap
import android.net.Uri
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.material3.Button
import androidx.compose.material3.Checkbox
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.ModalBottomSheet
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.material3.rememberModalBottomSheetState
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import com.freeidphoto.app.BrandLang
import com.freeidphoto.app.ImageExporter
import com.freeidphoto.app.S
import com.freeidphoto.app.core.PhotoSpec

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun BatchExportSheet(
    source: Bitmap,
    allSpecs: List<PhotoSpec>,
    currentSpec: PhotoSpec,
    onDismiss: () -> Unit,
) {
    val context = LocalContext.current
    val isZh = BrandLang.current == BrandLang.ZH || BrandLang.current == BrandLang.ZH_TW
    val companions = remember(allSpecs, currentSpec) {
        val ids = listOf(currentSpec.id, "cn-1inch", "cn-2inch", "cn-idcard", "us-passport").distinct()
        ids.mapNotNull { id -> allSpecs.firstOrNull { it.id == id } }
    }
    var selectedIds by remember { mutableStateOf(companions.map { it.id }.toSet()) }
    var exportedCount by remember { mutableStateOf<Int?>(null) }

    ModalBottomSheet(
        onDismissRequest = onDismiss,
        sheetState = rememberModalBottomSheetState(skipPartiallyExpanded = true),
    ) {
        Column(
            modifier = Modifier.fillMaxWidth().padding(horizontal = 16.dp),
            verticalArrangement = Arrangement.spacedBy(8.dp),
        ) {
            Row(
                modifier = Modifier.fillMaxWidth(),
                horizontalArrangement = Arrangement.SpaceBetween,
                verticalAlignment = Alignment.CenterVertically,
            ) {
                Text(S.batchExportTitle.t, style = MaterialTheme.typography.titleMedium, fontWeight = FontWeight.Bold)
                TextButton(onClick = onDismiss) { Text(S.done.t) }
            }

            LazyColumn(modifier = Modifier.fillMaxWidth().height(260.dp)) {
                items(companions, key = { it.id }) { spec ->
                    val checked = spec.id in selectedIds
                    Row(
                        modifier = Modifier
                            .fillMaxWidth()
                            .clickable {
                                selectedIds = if (checked) selectedIds - spec.id else selectedIds + spec.id
                            }
                            .padding(vertical = 6.dp),
                        verticalAlignment = Alignment.CenterVertically,
                    ) {
                        Checkbox(
                            checked = checked,
                            onCheckedChange = { c ->
                                selectedIds = if (c) selectedIds + spec.id else selectedIds - spec.id
                            },
                        )
                        Column {
                            Text(spec.displayName.text(isZh), style = MaterialTheme.typography.bodyLarge)
                            Text("${spec.pixelWidth}×${spec.pixelHeight}px", style = MaterialTheme.typography.bodySmall)
                        }
                    }
                }
            }

            Button(
                enabled = selectedIds.isNotEmpty(),
                onClick = {
                    val chosen = companions.filter { it.id in selectedIds }
                    val uris = ArrayList<Uri>()
                    for (spec in chosen) {
                        val bytes = ImageExporter.cropAndEncode(source, spec)
                        ImageExporter.saveJpegToGallery(context, bytes, "freeid_${spec.id}.jpg")
                        uris.add(ImageExporter.writeTempFile(context, bytes, "freeid_${spec.id}.jpg"))
                    }
                    exportedCount = chosen.size
                    if (uris.isNotEmpty()) {
                        val intent = Intent(Intent.ACTION_SEND_MULTIPLE).apply {
                            type = "image/jpeg"
                            putParcelableArrayListExtra(Intent.EXTRA_STREAM, uris)
                            addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
                        }
                        context.startActivity(Intent.createChooser(intent, S.batchExportTitle.t))
                    }
                },
                modifier = Modifier.fillMaxWidth(),
            ) {
                Text(if (exportedCount != null) "${S.saved.t} ($exportedCount)" else S.batchExportAction.t)
            }
            Spacer(Modifier.height(16.dp))
        }
    }
}
