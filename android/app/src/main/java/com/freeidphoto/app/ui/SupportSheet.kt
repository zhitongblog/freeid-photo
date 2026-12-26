package com.freeidphoto.app.ui

import android.app.Activity
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.ModalBottomSheet
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.material3.rememberModalBottomSheetState
import androidx.compose.runtime.Composable
import androidx.compose.runtime.collectAsState
import androidx.compose.runtime.getValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.freeidphoto.app.S
import com.freeidphoto.app.SupporterStore
import com.freeidphoto.app.core.SupporterTier

val BrandBlue = Color(0xFF5C8FFA)
val BrandPurple = Color(0xFF9E66F5)
val BrandGradient = Brush.horizontalGradient(listOf(BrandBlue, BrandPurple))
val DarkSheetBg = Color(0xFF0E1024)

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun SupportSheet(
    store: SupporterStore,
    onDismiss: () -> Unit,
) {
    val record by store.record.collectAsState()
    val feedback by store.feedback.collectAsState()
    val context = LocalContext.current
    val activity = context as? Activity

    ModalBottomSheet(
        onDismissRequest = {
            store.clearFeedback()
            onDismiss()
        },
        sheetState = rememberModalBottomSheetState(skipPartiallyExpanded = true),
        containerColor = DarkSheetBg,
    ) {
        Column(
            modifier = Modifier
                .fillMaxWidth()
                .verticalScroll(rememberScrollState())
                .padding(horizontal = 20.dp, vertical = 8.dp),
            verticalArrangement = Arrangement.spacedBy(14.dp),
        ) {
            Row(
                modifier = Modifier.fillMaxWidth(),
                horizontalArrangement = Arrangement.SpaceBetween,
                verticalAlignment = Alignment.CenterVertically,
            ) {
                Text(S.supportTitle.t, color = Color.White, fontSize = 19.sp, fontWeight = FontWeight.Bold)
                TextButton(onClick = onDismiss) {
                    Text(S.done.t, color = Color.White.copy(alpha = 0.9f))
                }
            }

            // Badge Banner & Clear Voluntary Notice
            Column(
                modifier = Modifier
                    .fillMaxWidth()
                    .clip(RoundedCornerShape(16.dp))
                    .background(Color.White.copy(alpha = if (record.isSupporter) 0.12f else 0.06f))
                    .border(
                        width = 1.dp,
                        color = if (record.isSupporter) BrandBlue.copy(alpha = 0.6f) else Color.White.copy(alpha = 0.18f),
                        shape = RoundedCornerShape(16.dp),
                    )
                    .padding(16.dp),
                horizontalAlignment = Alignment.CenterHorizontally,
                verticalArrangement = Arrangement.spacedBy(10.dp),
            ) {
                Box(
                    modifier = Modifier
                        .clip(CircleShape)
                        .then(
                            if (record.isSupporter) Modifier.background(BrandGradient)
                            else Modifier.background(Color.White.copy(alpha = 0.12f)),
                        )
                        .padding(horizontal = 14.dp, vertical = 6.dp),
                ) {
                    Text(
                        text = "✨ ${if (record.isSupporter) S.supportBadgeName.t else S.supportBadgePending.t}",
                        color = Color.White,
                        fontSize = 13.sp,
                        fontWeight = FontWeight.SemiBold,
                    )
                }

                Text(
                    text = if (record.isSupporter) S.supportBadgeActiveBody.t else S.supportVoluntaryBody.t,
                    color = Color.White.copy(alpha = 0.82f),
                    fontSize = 13.sp,
                    lineHeight = 19.sp,
                    textAlign = TextAlign.Center,
                )
            }

            // 3 Tip Tiers
            SupporterTier.entries.forEach { tier ->
                val owned = record.hasPurchased(tier)
                val title = when (tier) {
                    SupporterTier.COFFEE -> S.tipCoffeeTitle.t
                    SupporterTier.MEAL -> S.tipMealTitle.t
                    SupporterTier.FEAST -> S.tipFeastTitle.t
                }
                val desc = when (tier) {
                    SupporterTier.COFFEE -> S.tipCoffeeDesc.t
                    SupporterTier.MEAL -> S.tipMealDesc.t
                    SupporterTier.FEAST -> S.tipFeastDesc.t
                }

                Row(
                    modifier = Modifier
                        .fillMaxWidth()
                        .clip(RoundedCornerShape(14.dp))
                        .background(Color.White.copy(alpha = 0.08f))
                        .border(
                            1.dp,
                            if (owned) BrandBlue.copy(alpha = 0.6f) else Color.White.copy(alpha = 0.14f),
                            RoundedCornerShape(14.dp),
                        )
                        .clickable {
                            if (activity != null) store.purchase(activity, tier)
                        }
                        .padding(14.dp),
                    verticalAlignment = Alignment.CenterVertically,
                ) {
                    Box(
                        modifier = Modifier
                            .size(44.dp)
                            .clip(RoundedCornerShape(11.dp))
                            .background(Color.White.copy(alpha = 0.10f)),
                        contentAlignment = Alignment.Center,
                    ) {
                        Text(tier.icon, fontSize = 22.sp)
                    }
                    Spacer(Modifier.width(12.dp))
                    Column(modifier = Modifier.weight(1f)) {
                        Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(6.dp)) {
                            Text(title, color = Color.White, fontSize = 15.sp, fontWeight = FontWeight.SemiBold)
                            if (owned) {
                                Text(
                                    "✓ ${S.supportOwned.t}",
                                    color = Color(0xFF6EE7B7),
                                    fontSize = 11.sp,
                                    fontWeight = FontWeight.Medium,
                                )
                            }
                        }
                        Spacer(Modifier.height(2.dp))
                        Text(desc, color = Color.White.copy(alpha = 0.7f), fontSize = 12.sp, lineHeight = 16.sp)
                    }
                    Spacer(Modifier.width(8.dp))
                    Box(
                        modifier = Modifier
                            .clip(RoundedCornerShape(9.dp))
                            .background(BrandGradient)
                            .padding(horizontal = 12.dp, vertical = 8.dp),
                        contentAlignment = Alignment.Center,
                    ) {
                        Text(store.displayPrice(tier), color = Color.White, fontSize = 13.sp, fontWeight = FontWeight.SemiBold)
                    }
                }
            }

            feedback?.let { (msg, isErr) ->
                Box(
                    modifier = Modifier
                        .fillMaxWidth()
                        .clip(RoundedCornerShape(10.dp))
                        .background(if (isErr) Color(0x33EF4444) else BrandBlue.copy(alpha = 0.22f))
                        .padding(horizontal = 12.dp, vertical = 10.dp),
                ) {
                    Text(msg, color = Color.White, fontSize = 12.sp, textAlign = TextAlign.Center, modifier = Modifier.fillMaxWidth())
                }
            }

            Column(
                modifier = Modifier.fillMaxWidth(),
                horizontalAlignment = Alignment.CenterHorizontally,
                verticalArrangement = Arrangement.spacedBy(4.dp),
            ) {
                Text(
                    S.supportFootnote.t,
                    color = Color.White.copy(alpha = 0.56f),
                    fontSize = 11.sp,
                    textAlign = TextAlign.Center,
                )
                TextButton(onClick = { store.restore() }) {
                    Text(S.supportRestore.t, color = Color(0xFF9DB8FF), fontSize = 13.sp)
                }
            }

            Spacer(Modifier.height(16.dp))
        }
    }
}
