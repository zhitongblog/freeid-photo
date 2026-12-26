#!/usr/bin/env node
// Creates/updates & activates the 3 optional voluntary Supporter Badge one-time products
// on Google Play for com.freeidphoto.app using the new monetization.onetimeproducts API.
//
//   node scripts/play/setup-iap.mjs

import crypto from 'node:crypto';
import fs from 'node:fs';

const PKG = 'com.freeidphoto.app';
const SA_CANDIDATES = [
  process.env.GOOGLE_PLAY_SA_PATH,
  `${process.env.HOME}/.config/google-play/play-publisher.json`,
  `${process.env.HOME}/.keystores/google-play-service-account.json`,
].filter(Boolean);
const SA_PATH = SA_CANDIDATES.find((p) => fs.existsSync(p));
if (!SA_PATH) throw new Error('Google Play service account JSON not found');

const b64u = (b) => Buffer.from(b).toString('base64').replace(/=/g, '').replace(/\+/g, '-').replace(/\//g, '_');

async function getAccessToken() {
  const sa = JSON.parse(fs.readFileSync(SA_PATH, 'utf8'));
  const now = Math.floor(Date.now() / 1000);
  const hdr = b64u(JSON.stringify({ alg: 'RS256', typ: 'JWT' }));
  const clm = b64u(JSON.stringify({
    iss: sa.client_email,
    scope: 'https://www.googleapis.com/auth/androidpublisher',
    aud: sa.token_uri,
    iat: now,
    exp: now + 3600,
  }));
  const sig = crypto.sign('RSA-SHA256', Buffer.from(`${hdr}.${clm}`), sa.private_key);
  const res = await fetch(sa.token_uri, {
    method: 'POST',
    headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
    body: `grant_type=urn%3Aietf%3Aparams%3Aoauth%3Agrant-type%3Ajwt-bearer&assertion=${hdr}.${clm}.${b64u(sig)}`,
  });
  const json = await res.json();
  if (!json.access_token) throw new Error(`Failed to obtain Play OAuth token: ${JSON.stringify(json)}`);
  return json.access_token;
}

const token = await getAccessToken();
const base = `https://androidpublisher.googleapis.com/androidpublisher/v3/applications/${PKG}`;

async function play(method, path, body) {
  const r = await fetch(base + path, {
    method,
    headers: { Authorization: `Bearer ${token}`, 'Content-Type': 'application/json' },
    body: body ? JSON.stringify(body) : undefined,
  });
  const text = await r.text();
  let parsed = null;
  try { parsed = text ? JSON.parse(text) : null; } catch { parsed = { raw: text.slice(0, 300) }; }
  return { status: r.status, body: parsed };
}

const PRODUCTS = [
  {
    productId: 'com.freeidphoto.tip.coffee',
    usd: 0.99,
    listings: [
      { languageCode: 'en-US', title: 'Buy a Coffee (Optional Tip)', description: 'Free app. In-app tips are optional, not required, and unlock only the Supporter badge.' },
      { languageCode: 'zh-CN', title: '请喝杯咖啡（自愿赞助）', description: '免费应用，内购属于自愿赞助，不是必须的，不影响任何功能，仅点亮支持者徽章。' },
      { languageCode: 'zh-TW', title: '請喝杯咖啡（自願贊助）', description: '免費應用，內購屬於自願贊助，不是必須的，不影響任何功能，僅點亮支持者徽章。' },
    ],
  },
  {
    productId: 'com.freeidphoto.tip.meal',
    usd: 2.99,
    listings: [
      { languageCode: 'en-US', title: 'Buy a Lunch (Optional Tip)', description: 'Free app. In-app tips are optional, not required, and unlock only the Supporter badge.' },
      { languageCode: 'zh-CN', title: '请吃工作餐（自愿赞助）', description: '免费应用，内购属于自愿赞助，不是必须的，不影响任何功能，仅点亮支持者徽章。' },
      { languageCode: 'zh-TW', title: '請吃工作餐（自願贊助）', description: '免費應用，內購屬於自願贊助，不是必須的，不影響任何功能，僅點亮支持者徽章。' },
    ],
  },
  {
    productId: 'com.freeidphoto.tip.feast',
    usd: 9.99,
    listings: [
      { languageCode: 'en-US', title: 'Generous Support (Optional Tip)', description: 'Free app. In-app tips are optional, not required, and unlock only the Supporter badge.' },
      { languageCode: 'zh-CN', title: '强力支持（自愿赞助）', description: '免费应用，内购属于自愿赞助，不是必须的，不影响任何功能，仅点亮支持者徽章。' },
      { languageCode: 'zh-TW', title: '強力支持（自願贊助）', description: '免費應用，內購屬於自願贊助，不是必須的，不影響任何功能，僅點亮支持者徽章。' },
    ],
  },
];

for (const p of PRODUCTS) {
  const conv = await play('POST', '/pricing:convertRegionPrices', {
    price: {
      currencyCode: 'USD',
      units: String(Math.floor(p.usd)),
      nanos: Math.round((p.usd % 1) * 1e9),
    },
  });
  if (conv.status >= 300) {
    throw new Error(`convertRegionPrices failed for ${p.productId}: ${JSON.stringify(conv.body)}`);
  }
  const regions = Object.values(conv.body.convertedRegionPrices).map((r) => ({
    regionCode: r.regionCode,
    price: r.price,
    availability: 'AVAILABLE',
  }));
  const ver = conv.body.regionVersion?.version || '2022/02';
  const body = {
    packageName: PKG,
    productId: p.productId,
    listings: p.listings,
    purchaseOptions: [{
      purchaseOptionId: 'tip',
      buyOption: { legacyCompatible: true, multiQuantityEnabled: false },
      regionalPricingAndAvailabilityConfigs: regions,
    }],
  };
  const r = await play(
    'PATCH',
    `/onetimeproducts/${p.productId}?allowMissing=true&updateMask=listings,purchaseOptions&regionsVersion.version=${encodeURIComponent(ver)}`,
    body,
  );
  console.log(p.productId, 'patch', r.status, r.status >= 300 ? JSON.stringify(r.body).slice(0, 400) : `ok regions=${regions.length}`);
  if (r.status < 300) {
    const a = await play('POST', `/oneTimeProducts/${p.productId}/purchaseOptions:batchUpdateStates`, {
      requests: [{ activatePurchaseOptionRequest: { packageName: PKG, productId: p.productId, purchaseOptionId: 'tip' } }],
    });
    console.log('  activate', a.status, a.status >= 300 ? JSON.stringify(a.body).slice(0, 300) : 'ok');
  }
}

const list = await play('GET', '/oneTimeProducts');
console.log('Final Google Play IAPs:', (list.body?.oneTimeProducts || []).map((x) => `${x.productId}|${(x.purchaseOptions || []).map((o) => o.state).join(',')}`));
