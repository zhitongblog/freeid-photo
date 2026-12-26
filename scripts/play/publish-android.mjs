#!/usr/bin/env node
// Automated Google Play Store publisher for FreeID Photo (com.freeidphoto.app).
// Authenticates via ~/.config/google-play/play-publisher.json or ~/.keystores/google-play-service-account.json.
//
// Usage:
//   node scripts/play/publish-android.mjs
//   PLAY_TRACK=production node scripts/play/publish-android.mjs
//
// Note: Google Play requires creating a brand-new app record ONCE in Play Console web UI
// before this API script can upload subsequent AAB releases, listings, and IAP products.

import crypto from 'node:crypto';
import fs from 'node:fs';
import path from 'node:path';
import * as M from '../asc/metadata.mjs';

const PACKAGE_NAME = 'com.freeidphoto.app';
const TRACK = process.env.PLAY_TRACK || 'internal';
const AAB_PATH = path.resolve(process.env.PLAY_AAB_PATH || 'android/app/build/outputs/bundle/release/app-release.aab');
const SA_CANDIDATES = [
  process.env.GOOGLE_PLAY_SA_PATH,
  `${process.env.HOME}/.config/google-play/play-publisher.json`,
  `${process.env.HOME}/.keystores/google-play-service-account.json`,
].filter(Boolean);
const SA_PATH = SA_CANDIDATES.find((p) => fs.existsSync(p));

if (!SA_PATH) throw new Error(`Google Play service account JSON not found. Checked: ${SA_CANDIDATES.join(', ')}`);
if (!fs.existsSync(AAB_PATH)) throw new Error(`AAB not found at ${AAB_PATH}. Build it with: cd android && ./gradlew bundleRelease`);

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

async function playApi(method, subPath, body, contentType = 'application/json', isUpload = false) {
  const base = isUpload
    ? `https://androidpublisher.googleapis.com/upload/androidpublisher/v3/applications/${PACKAGE_NAME}`
    : `https://androidpublisher.googleapis.com/androidpublisher/v3/applications/${PACKAGE_NAME}`;
  const res = await fetch(`${base}${subPath}`, {
    method,
    headers: { Authorization: `Bearer ${token}`, 'Content-Type': contentType },
    body: body === undefined ? undefined : (contentType === 'application/json' ? JSON.stringify(body) : body),
  });
  const text = await res.text();
  if (!res.ok) throw new Error(`Play API ${method} ${subPath} -> ${res.status}: ${text}`);
  return text ? JSON.parse(text) : {};
}

const ASC_TO_PLAY_LOCALE = {
  'en-US': 'en-US',
  'zh-Hans': 'zh-CN',
  'zh-Hant': 'zh-TW',
  'ja': 'ja-JP',
  'ko': 'ko-KR',
  'fr-FR': 'fr-FR',
  'de-DE': 'de-DE',
  'it': 'it-IT',
  'es-MX': 'es-419',
  'es-ES': 'es-ES',
  'nl-NL': 'nl-NL',
  'pt-BR': 'pt-BR',
};

const edit = await playApi('POST', '/edits', {});
const editId = edit.id;
console.log(`• Created edit ${editId}`);

// 1. Upload AAB
const aabBuf = fs.readFileSync(AAB_PATH);
const bundle = await playApi('POST', `/edits/${editId}/bundles?uploadType=media`, aabBuf, 'application/octet-stream', true);
console.log(`• Uploaded AAB versionCode=${bundle.versionCode}`);

// 2. Sync 12-locale listings
for (const [ascLoc, playLoc] of Object.entries(ASC_TO_PLAY_LOCALE)) {
  const a = M.appInfoLocalizations[ascLoc];
  const v = M.versionLocalizations[ascLoc];
  if (!a || !v) continue;
  await playApi('PUT', `/edits/${editId}/listings/${playLoc}`, {
    language: playLoc,
    title: a.name.slice(0, 30),
    shortDescription: v.promotionalText.slice(0, 80),
    fullDescription: v.description.slice(0, 4000),
  });
  console.log(`• Listing updated: ${playLoc}`);
}

// 3. Assign tracks (internal + alpha closed testing with the shared tester Google Group)
const TESTER_GROUPS = (process.env.PLAY_TESTER_GROUPS || 'solomd-android-testers@googlegroups.com')
  .split(',')
  .map((s) => s.trim())
  .filter(Boolean);
const TRACKS = Array.from(new Set([TRACK, 'alpha']));
const releaseNotes = Object.entries(ASC_TO_PLAY_LOCALE).map(([ascLoc, playLoc]) => ({
  language: playLoc,
  text: (M.versionLocalizations[ascLoc]?.whatsNew || '').slice(0, 500),
}));

const RELEASE_STATUS = process.env.PLAY_RELEASE_STATUS || 'draft';

for (const track of TRACKS) {
  await playApi('PUT', `/edits/${editId}/tracks/${track}`, {
    track,
    releases: [{
      name: '1.3.0',
      versionCodes: [String(bundle.versionCode)],
      status: RELEASE_STATUS,
      releaseNotes,
    }],
  });
  console.log(`• Assigned release to track=${track} (status=${RELEASE_STATUS})`);
}

if (TESTER_GROUPS.length) {
  await playApi('PUT', `/edits/${editId}/testers/alpha`, {
    googleGroups: TESTER_GROUPS,
  });
  console.log(`• Attached tester group(s) to alpha: ${TESTER_GROUPS.join(', ')}`);
}

await playApi('POST', `/edits/${editId}:commit`, {});
console.log(`✅ Committed release to Google Play tracks=${TRACKS.join(',')} (versionCode=${bundle.versionCode})`);
