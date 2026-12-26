// Creates & configures the 3 optional voluntary Supporter Badge IAPs for FreeID Photo
// via the App Store Connect API (idempotent).
//
//   node scripts/asc/setup-iap.mjs

import { api, CONFIG } from './asc.mjs';

const APP = CONFIG.appId;
const log = (...a) => console.log('•', ...a);

const TIERS = [
  {
    productId: 'com.freeidphoto.tip.coffee',
    name: 'Tip Jar - Coffee',
    targetUSD: '0.99',
    reviewNote: 'Optional one-time voluntary tip (no features are locked; every feature in FreeID Photo is free). Unlocks the cosmetic "Supporter" badge in About and the top bar.',
    localizations: {
      'en-US':   { name: 'Buy a Coffee (Tip)',   description: 'Optional tip. App is free; badge only.' },
      'zh-Hans': { name: '请喝杯咖啡（自愿赞助）', description: '免费应用，自愿赞助不解锁功能，仅点亮支持者徽章。' },
      'zh-Hant': { name: '請喝杯咖啡（自願贊助）', description: '免費應用，自願贊助不影響功能，僅點亮支持者徽章。' },
      'ja':      { name: 'コーヒーを1杯（任意応援）', description: '無料アプリです。機能制限はなくバッジのみ点灯します。' },
      'ko':      { name: '커피 한 잔 (자발적 후원)', description: '무료 앱이며 기능 제한 없이 서포터 배지만 켜집니다.' },
      'fr-FR':   { name: 'Offrir un café (Option)', description: 'App gratuite. Don optionnel (badge seul).' },
      'de-DE':   { name: 'Kaffee spendieren',       description: 'Gratis-App. Optionales Trinkgeld (Abzeichen)' },
      'it':      { name: 'Offri un caffè (Opz.)',   description: 'Gratuita. Supporto opzionale per il badge.' },
    },
  },
  {
    productId: 'com.freeidphoto.tip.meal',
    name: 'Tip Jar - Lunch',
    targetUSD: '2.99',
    reviewNote: 'Optional one-time voluntary tip (no features are locked; every feature in FreeID Photo is free). Unlocks the cosmetic "Supporter" badge in About and the top bar.',
    localizations: {
      'en-US':   { name: 'Buy a Lunch (Tip)',    description: 'Optional tip. App is free; badge only.' },
      'zh-Hans': { name: '请吃工作餐（自愿赞助）', description: '免费应用，自愿赞助不解锁功能，仅点亮支持者徽章。' },
      'zh-Hant': { name: '請吃工作餐（自願贊助）', description: '免費應用，自願贊助不影響功能，僅點亮支持者徽章。' },
      'ja':      { name: 'ランチを1食（任意応援）', description: '無料アプリです。機能制限はなくバッジのみ点灯します。' },
      'ko':      { name: '점심 한 끼 (자발적 후원)', description: '무료 앱이며 기능 제한 없이 서포터 배지만 켜집니다.' },
      'fr-FR':   { name: 'Un déjeuner (Option)',    description: 'App gratuite. Don optionnel (badge seul).' },
      'de-DE':   { name: 'Mittagessen spendieren',  description: 'Gratis-App. Optionales Trinkgeld (Abzeichen)' },
      'it':      { name: 'Offri un pranzo (Opz.)',  description: 'Gratuita. Supporto opzionale per il badge.' },
    },
  },
  {
    productId: 'com.freeidphoto.tip.feast',
    name: 'Tip Jar - Generous',
    targetUSD: '9.99',
    reviewNote: 'Optional one-time voluntary tip (no features are locked; every feature in FreeID Photo is free). Unlocks the cosmetic "Supporter" badge in About and the top bar.',
    localizations: {
      'en-US':   { name: 'Generous Support (Tip)', description: 'Optional tip. App is free; badge only.' },
      'zh-Hans': { name: '强力支持（自愿赞助）',   description: '免费应用，自愿赞助不解锁功能，仅点亮支持者徽章。' },
      'zh-Hant': { name: '強力支持（自願贊助）',   description: '免費應用，自願贊助不影響功能，僅點亮支持者徽章。' },
      'ja':      { name: 'しっかり応援（任意）',   description: '無料アプリです。機能制限はなくバッジのみ点灯します。' },
      'ko':      { name: '든든한 후원 (자발적)',   description: '무료 앱이며 기능 제한 없이 서포터 배지만 켜집니다.' },
      'fr-FR':   { name: 'Soutien généreux',       description: 'App gratuite. Don optionnel (badge seul).' },
      'de-DE':   { name: 'Großzügige Hilfe',       description: 'Gratis-App. Optionales Trinkgeld (Abzeichen)' },
      'it':      { name: 'Supporto generoso',      description: 'Gratuita. Supporto opzionale per il badge.' },
    },
  },
];

// Validate ASC IAP limits: name ≤ 30 chars, description ≤ 45 chars.
for (const t of TIERS) {
  for (const [loc, l] of Object.entries(t.localizations)) {
    if (l.name.length > 30) throw new Error(`${t.productId} ${loc} name too long: ${l.name.length}`);
    if (l.description.length > 45) throw new Error(`${t.productId} ${loc} desc too long: ${l.description.length}`);
  }
}

const existing = (await api('GET', `/v1/apps/${APP}/inAppPurchasesV2?limit=50`)).data;

for (const tier of TIERS) {
  let iap = existing.find((x) => x.attributes.productId === tier.productId);
  if (!iap) {
    iap = (await api('POST', '/v2/inAppPurchases', {
      data: {
        type: 'inAppPurchases',
        attributes: {
          name: tier.name,
          productId: tier.productId,
          inAppPurchaseType: 'NON_CONSUMABLE',
          reviewNote: tier.reviewNote,
          familySharable: false,
        },
        relationships: {
          app: { data: { type: 'apps', id: APP } },
        },
      },
    })).data;
    log('created IAP', tier.productId, iap.id);
  } else {
    log('exists IAP', tier.productId, iap.id, `state=${iap.attributes.state}`);
  }

  // Localizations
  const locs = (await api('GET', `/v2/inAppPurchases/${iap.id}/inAppPurchaseLocalizations?limit=50`)).data;
  for (const [locale, attrs] of Object.entries(tier.localizations)) {
    const exLoc = locs.find((l) => l.attributes.locale === locale);
    if (exLoc) {
      await api('PATCH', `/v1/inAppPurchaseLocalizations/${exLoc.id}`, {
        data: { type: 'inAppPurchaseLocalizations', id: exLoc.id, attributes: attrs },
      });
    } else {
      await api('POST', '/v1/inAppPurchaseLocalizations', {
        data: {
          type: 'inAppPurchaseLocalizations',
          attributes: { locale, ...attrs },
          relationships: {
            inAppPurchaseV2: { data: { type: 'inAppPurchases', id: iap.id } },
          },
        },
      });
    }
  }
  log(`  localizations set (${Object.keys(tier.localizations).length} locales)`);

  // Price schedule (USA base price; Apple auto-converts across all territories)
  const points = (await api(
    'GET',
    `/v2/inAppPurchases/${iap.id}/pricePoints?filter[territory]=USA&limit=200`
  )).data;
  const targetPoint = points.find((p) => Number(p.attributes.customerPrice).toFixed(2) === tier.targetUSD);
  if (!targetPoint) {
    throw new Error(`Could not find $${tier.targetUSD} price point for ${tier.productId}`);
  }

  await api('POST', '/v1/inAppPurchasePriceSchedules', {
    data: {
      type: 'inAppPurchasePriceSchedules',
      relationships: {
        inAppPurchase: { data: { type: 'inAppPurchases', id: iap.id } },
        baseTerritory: { data: { type: 'territories', id: 'USA' } },
        manualPrices: { data: [{ type: 'inAppPurchasePrices', id: '${price1}' }] },
      },
    },
    included: [
      {
        type: 'inAppPurchasePrices',
        id: '${price1}',
        attributes: { startDate: null },
        relationships: {
          inAppPurchaseV2: { data: { type: 'inAppPurchases', id: iap.id } },
          inAppPurchasePricePoint: { data: { type: 'inAppPurchasePricePoints', id: targetPoint.id } },
        },
      },
    ],
  });
  log(`  price set to USD $${tier.targetUSD} (point ${targetPoint.id})`);
}

const after = (await api('GET', `/v1/apps/${APP}/inAppPurchasesV2?limit=50`)).data;
console.log('\nDone! Current IAPs:');
for (const x of after) {
  console.log(`  - ${x.attributes.productId} | ${x.attributes.inAppPurchaseType} | state=${x.attributes.state}`);
}
