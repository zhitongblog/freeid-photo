package com.freeidphoto.app.core

/**
 * Pure definition of optional one-time voluntary tip tiers, matching iOS & SoloMD.
 * Every feature in FreeID Photo is free forever; sponsoring is 100% optional and all
 * three tiers unlock the exact same `✨ Supporter` badge.
 */
enum class SupporterTier(
    val productId: String,
    val icon: String,
    val defaultPriceZh: String,
    val defaultPriceEn: String,
) {
    COFFEE("com.freeidphoto.tip.coffee", "☕", "¥8", "$0.99"),
    MEAL("com.freeidphoto.tip.meal", "🍜", "¥28", "$2.99"),
    FEAST("com.freeidphoto.tip.feast", "🚀", "¥68", "$9.99");

    companion object {
        val productIds: Set<String> = entries.map { it.productId }.toSet()

        fun fromProductId(productId: String): SupporterTier? =
            entries.firstOrNull { it.productId == productId }
    }
}

data class SupporterRecord(
    val active: Boolean,
    val purchasedIds: List<String>,
    val updatedAtMillis: Long? = null,
) {
    val normalizedPurchasedIds: List<String> =
        purchasedIds.filter { it in SupporterTier.productIds }.distinct().sorted()

    val isSupporter: Boolean
        get() = active || normalizedPurchasedIds.isNotEmpty()

    fun hasPurchased(tier: SupporterTier): Boolean =
        tier.productId in normalizedPurchasedIds

    fun merging(incomingIds: Iterable<String>, nowMillis: Long = System.currentTimeMillis()): SupporterRecord {
        val valid = incomingIds.filter { it in SupporterTier.productIds }.toSet()
        if (valid.isEmpty()) return this
        val merged = (normalizedPurchasedIds + valid).distinct().sorted()
        return SupporterRecord(active = true, purchasedIds = merged, updatedAtMillis = nowMillis)
    }

    companion object {
        const val PREFS_NAME = "freeidphoto.supporter.v1"
        const val KEY_IDS = "purchased_ids"
        const val KEY_ACTIVE = "active"
        const val KEY_UPDATED_AT = "updated_at"

        val EMPTY = SupporterRecord(active = false, purchasedIds = emptyList(), updatedAtMillis = null)
    }
}
