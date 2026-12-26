package com.freeidphoto.app.ui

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
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Check
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.HorizontalDivider
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.ModalBottomSheet
import androidx.compose.material3.OutlinedTextField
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
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import com.freeidphoto.app.BrandLang
import com.freeidphoto.app.S
import com.freeidphoto.app.core.DigitalEditPolicy
import com.freeidphoto.app.core.PhotoSpec
import kotlin.math.roundToInt

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun SpecPickerSheet(
    specs: List<PhotoSpec>,
    selected: PhotoSpec,
    onSelect: (PhotoSpec) -> Unit,
    onDismiss: () -> Unit,
) {
    val isZh = BrandLang.current == BrandLang.ZH || BrandLang.current == BrandLang.ZH_TW
    var query by remember { mutableStateOf("") }

    val filtered = remember(specs, query) {
        val q = query.trim().lowercase()
        if (q.isEmpty()) specs
        else specs.filter {
            it.id.lowercase().contains(q) ||
                it.country.lowercase().contains(q) ||
                it.displayName.en.lowercase().contains(q) ||
                it.displayName.zh.lowercase().contains(q)
        }
    }

    ModalBottomSheet(
        onDismissRequest = onDismiss,
        sheetState = rememberModalBottomSheetState(skipPartiallyExpanded = true),
    ) {
        Column(modifier = Modifier.fillMaxWidth().padding(horizontal = 16.dp)) {
            Row(
                modifier = Modifier.fillMaxWidth(),
                horizontalArrangement = Arrangement.SpaceBetween,
                verticalAlignment = Alignment.CenterVertically,
            ) {
                Text("${S.pickerTitle.t} (${specs.size})", style = MaterialTheme.typography.titleMedium, fontWeight = FontWeight.Bold)
                TextButton(onClick = onDismiss) { Text(S.done.t) }
            }
            OutlinedTextField(
                value = query,
                onValueChange = { query = it },
                placeholder = { Text(S.searchPlaceholder.t) },
                singleLine = true,
                modifier = Modifier.fillMaxWidth().padding(vertical = 8.dp),
            )
            LazyColumn(modifier = Modifier.fillMaxWidth().height(420.dp)) {
                items(filtered, key = { it.id }) { spec ->
                    Row(
                        modifier = Modifier
                            .fillMaxWidth()
                            .clickable {
                                onSelect(spec)
                                onDismiss()
                            }
                            .padding(vertical = 12.dp, horizontal = 4.dp),
                        verticalAlignment = Alignment.CenterVertically,
                    ) {
                        Column(modifier = Modifier.weight(1f)) {
                            Text(spec.displayName.text(isZh), style = MaterialTheme.typography.bodyLarge, fontWeight = FontWeight.Medium)
                            val policy = if (spec.digitalEditPolicy == DigitalEditPolicy.STRICT) " · Strict" else ""
                            Text(
                                "${spec.country} · ${spec.outputSize.widthMM.roundToInt()}×${spec.outputSize.heightMM.roundToInt()}mm · ${spec.pixelWidth}×${spec.pixelHeight}px$policy",
                                style = MaterialTheme.typography.bodySmall,
                                color = MaterialTheme.colorScheme.onSurfaceVariant,
                            )
                        }
                        if (spec.id == selected.id) {
                            Icon(Icons.Default.Check, contentDescription = null, tint = MaterialTheme.colorScheme.primary)
                        }
                    }
                    HorizontalDivider()
                }
            }
            Spacer(Modifier.height(12.dp))
        }
    }
}
