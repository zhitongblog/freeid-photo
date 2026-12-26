#!/usr/bin/env node
// Creates/updates the 3 optional voluntary Supporter Badge IAPs on Google Play
// for com.freeidphoto.app (once the app record exists in Play Console).
//
//   node scripts/play/setup-iap.mjs

import crypto from 'node:crypto';
import fs from 'node:fs';

const PACKAGE_NAME = 'com.freeidphoto.app';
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

const PRODUCTS = [
  {
    sku: 'com.freeidphoto.tip.coffee',
    priceMicros: '990000',
    listings: {
      'en-US': { title: 'Buy a Coffee (Tip)', description: 'Optional tip. App is free; unlocks Supporter badge only.' },
      'zh-CN': { title: '请喝杯咖啡（自愿赞助）', description: '免费应用，自愿赞助不解锁功能，仅点亮支持者徽章。' },
      'zh-TW': { title: '請喝杯咖啡（自願贊助）', description: '免費應用，自願贊助不影響功能，僅點亮支持者徽章。' },
    },
  },
  {
    sku: 'com.freeidphoto.tip.meal',
    priceMicros: '2990000',
    listings: {
      'en-US': { title: 'Buy a Lunch (Tip)', description: 'Optional tip. App is free; unlocks Supporter badge only.' },
      'zh-CN': { title: '请吃工作餐（自愿赞助）', description: '免费应用，自愿赞助不解锁功能，仅点亮支持者徽章。' },
      'zh-TW': { title: '請吃工作餐（自願贊助）', description: '免費應用，自願贊助不影響功能，僅點亮支持者徽章。' },
    },
  },
  {
    sku: 'com.freeidphoto.tip.feast',
    priceMicros: '9990000',
    listings: {
      'en-US': { title: 'Generous Support (Tip)', description: 'Optional tip. App is free; unlocks Supporter badge only.' },
      'zh-CN': { title: '强力支持（自愿赞助）', description: '免费应用，自愿赞助不解锁功能，仅点亮支持者徽章。' },
      'zh-TW': { title: '強力支持（自願贊助）', description: '免費應用，自願贊助不影響功能，僅點亮支持者徽章。' },
    },
  },
];

for (const p of PRODUCTS) {
  const url = `https://androidpublisher.googleapis.com/androidpublisher/v3/applications/${PACKAGE_NAME}/inappproducts/${p.sku}?autoConvertMissingPrices=true`;
  const res = await fetch(url, {
    method: 'PUT',
    headers: { Authorization: `Bearer ${token}`, 'Content-Type': 'application/json' },
    body: JSON.stringify({
      packageName: PACKAGE_NAME,
      sku: p.sku,
      status: 'active',
      purchaseType: 'managedUser',
      defaultPrice: { priceMicros: p.priceMicros, currency: 'USD' },
      defaultLanguage: 'en-US',
      listings: p.listings,
    }),
  });
  const text = await res.text();
  if (!res.ok) throw new Error(`Play IAP ${p.sku} -> ${res.status}: ${text}`);
  console.log(`• Synced Play IAP ${p.sku}`);
}
console.log('✅ All 3 Google Play voluntary tip IAPs configured.');
