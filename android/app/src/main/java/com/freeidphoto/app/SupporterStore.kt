package com.freeidphoto.app

import android.app.Activity
import android.content.Context
import com.android.billingclient.api.AcknowledgePurchaseParams
import com.android.billingclient.api.BillingClient
import com.android.billingclient.api.BillingClientStateListener
import com.android.billingclient.api.BillingFlowParams
import com.android.billingclient.api.BillingResult
import com.android.billingclient.api.PendingPurchasesParams
import com.android.billingclient.api.ProductDetails
import com.android.billingclient.api.Purchase
import com.android.billingclient.api.PurchasesUpdatedListener
import com.android.billingclient.api.QueryProductDetailsParams
import com.android.billingclient.api.QueryPurchasesParams
import com.freeidphoto.app.core.SupporterRecord
import com.freeidphoto.app.core.SupporterTier
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow

/**
 * Manages optional one-time Google Play Billing tips and the permanent `✨ Supporter` badge.
 * All features in FreeID Photo stay free forever regardless of purchase state.
 */
class SupporterStore(context: Context) : PurchasesUpdatedListener {
    private val appContext = context.applicationContext
    private val prefs = appContext.getSharedPreferences(SupporterRecord.PREFS_NAME, Context.MODE_PRIVATE)

    private val _record = MutableStateFlow(loadFromPrefs())
    val record: StateFlow<SupporterRecord> = _record.asStateFlow()

    private val _products = MutableStateFlow<Map<String, ProductDetails>>(emptyMap())
    val products: StateFlow<Map<String, ProductDetails>> = _products.asStateFlow()

    private val _feedback = MutableStateFlow<Pair<String, Boolean>?>(null)
    val feedback: StateFlow<Pair<String, Boolean>?> = _feedback.asStateFlow()

    private var billingClient: BillingClient = BillingClient.newBuilder(appContext)
        .setListener(this)
        .enablePendingPurchases(
            PendingPurchasesParams.newBuilder()
                .enableOneTimeProducts()
                .build(),
        )
        .build()

    init {
        connectAndQuery()
    }

    fun clearFeedback() {
        _feedback.value = null
    }

    fun displayPrice(tier: SupporterTier): String {
        val offer = _products.value[tier.productId]?.oneTimePurchaseOfferDetails?.formattedPrice
        if (!offer.isNullOrBlank()) return offer
        val isZh = BrandLang.current == BrandLang.ZH || BrandLang.current == BrandLang.ZH_TW
        return if (isZh) tier.defaultPriceZh else tier.defaultPriceEn
    }

    fun connectAndQuery() {
        if (billingClient.isReady) {
            queryProducts()
            queryExistingPurchases()
            return
        }
        billingClient.startConnection(object : BillingClientStateListener {
            override fun onBillingSetupFinished(result: BillingResult) {
                if (result.responseCode == BillingClient.BillingResponseCode.OK) {
                    queryProducts()
                    queryExistingPurchases()
                }
            }

            override fun onBillingServiceDisconnected() {
                // Will reconnect lazily on next purchase / restore call.
            }
        })
    }

    fun purchase(activity: Activity, tier: SupporterTier) {
        _feedback.value = null
        val details = _products.value[tier.productId]
        if (!billingClient.isReady || details == null) {
            connectAndQuery()
            _feedback.value = S.supportUnavailable.t to true
            return
        }
        val params = BillingFlowParams.newBuilder()
            .setProductDetailsParamsList(
                listOf(
                    BillingFlowParams.ProductDetailsParams.newBuilder()
                        .setProductDetails(details)
                        .build(),
                ),
            )
            .build()
        billingClient.launchBillingFlow(activity, params)
    }

    fun restore() {
        _feedback.value = null
        if (!billingClient.isReady) {
            connectAndQuery()
            _feedback.value = S.supportUnavailable.t to true
            return
        }
        queryExistingPurchases(notifyIfEmpty = true)
    }

    override fun onPurchasesUpdated(result: BillingResult, purchases: MutableList<Purchase>?) {
        when (result.responseCode) {
            BillingClient.BillingResponseCode.OK -> {
                val purchased = purchases.orEmpty()
                if (purchased.isNotEmpty()) {
                    handlePurchases(purchased, showThanks = true)
                }
            }
            BillingClient.BillingResponseCode.USER_CANCELED -> Unit
            else -> {
                _feedback.value = (result.debugMessage.ifBlank { S.supportUnavailable.t }) to true
            }
        }
    }

    private fun queryProducts() {
        val list = SupporterTier.entries.map { tier ->
            QueryProductDetailsParams.Product.newBuilder()
                .setProductId(tier.productId)
                .setProductType(BillingClient.ProductType.INAPP)
                .build()
        }
        val params = QueryProductDetailsParams.newBuilder().setProductList(list).build()
        billingClient.queryProductDetailsAsync(params) { result, queryResult ->
            if (result.responseCode == BillingClient.BillingResponseCode.OK) {
                _products.value = queryResult.productDetailsList.associateBy { it.productId }
            }
        }
    }

    private fun queryExistingPurchases(notifyIfEmpty: Boolean = false) {
        val params = QueryPurchasesParams.newBuilder()
            .setProductType(BillingClient.ProductType.INAPP)
            .build()
        billingClient.queryPurchasesAsync(params) { result, purchases ->
            if (result.responseCode == BillingClient.BillingResponseCode.OK) {
                val valid = purchases.filter { it.purchaseState == Purchase.PurchaseState.PURCHASED }
                if (valid.isNotEmpty()) {
                    handlePurchases(valid, showThanks = notifyIfEmpty)
                } else if (notifyIfEmpty && !_record.value.isSupporter) {
                    val isZh = BrandLang.current == BrandLang.ZH || BrandLang.current == BrandLang.ZH_TW
                    _feedback.value = (if (isZh) "未查询到历史赞助记录。" else "No previous supporter purchases found.") to true
                }
            }
        }
    }

    private fun handlePurchases(purchases: List<Purchase>, showThanks: Boolean) {
        val ids = mutableListOf<String>()
        for (p in purchases) {
            if (p.purchaseState != Purchase.PurchaseState.PURCHASED) continue
            ids.addAll(p.products)
            if (!p.isAcknowledged) {
                val ack = AcknowledgePurchaseParams.newBuilder()
                    .setPurchaseToken(p.purchaseToken)
                    .build()
                billingClient.acknowledgePurchase(ack) { }
            }
        }
        val next = _record.value.merging(ids)
        if (next != _record.value) {
            _record.value = next
            saveToPrefs(next)
        }
        if (showThanks && next.isSupporter) {
            _feedback.value = S.supportThanks.t to false
        }
    }

    private fun loadFromPrefs(): SupporterRecord {
        val ids = prefs.getStringSet(SupporterRecord.KEY_IDS, emptySet())?.toList().orEmpty()
        val active = prefs.getBoolean(SupporterRecord.KEY_ACTIVE, false)
        val ts = if (prefs.contains(SupporterRecord.KEY_UPDATED_AT)) {
            prefs.getLong(SupporterRecord.KEY_UPDATED_AT, 0L)
        } else null
        return SupporterRecord(active = active, purchasedIds = ids, updatedAtMillis = ts)
    }

    private fun saveToPrefs(record: SupporterRecord) {
        prefs.edit()
            .putStringSet(SupporterRecord.KEY_IDS, record.normalizedPurchasedIds.toSet())
            .putBoolean(SupporterRecord.KEY_ACTIVE, record.active)
            .apply {
                if (record.updatedAtMillis != null) putLong(SupporterRecord.KEY_UPDATED_AT, record.updatedAtMillis)
            }
            .apply()
    }
}
