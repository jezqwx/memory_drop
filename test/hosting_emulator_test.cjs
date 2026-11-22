const assert = require('node:assert/strict');
const fs = require('node:fs');
const test = require('node:test');

const base = `http://${process.env.FIREBASE_HOSTING_EMULATOR_HOST || '127.0.0.1:5000'}`;
const token = 'A'.repeat(32);

test('gift path serves a private fallback page without redirecting', async () => {
  const response = await fetch(`${base}/gift/claim/${token}`, {
    redirect: 'manual',
  });
  assert.equal(response.status, 200);
  assert.match(response.headers.get('content-type') || '', /text\/html/);
  // This CLI's Hosting emulator omits configured headers. The HTML meta
  // policy and firebase.json are checked separately; live headers remain
  // an explicit post-deploy verification step.
  assert.equal(response.headers.get('location'), null);
  const html = await response.text();
  assert.match(html, /Someone sent you a memory/);
  assert.match(html, /Вам отправили воспоминание/);
  assert.match(html, /prefers-color-scheme: dark/);
  assert.match(html, /name="referrer" content="no-referrer"/);
  assert.match(html, /navigator\.clipboard\.writeText\(token\)/);
  assert.doesNotMatch(html, /google-analytics|googletagmanager|firebase-dynamic-links/i);
  assert.doesNotMatch(html, new RegExp(token));
});

test('assetlinks is static JSON at the well-known path without redirect', async () => {
  const response = await fetch(`${base}/.well-known/assetlinks.json`, {
    redirect: 'manual',
  });
  assert.equal(response.status, 200);
  assert.equal(response.headers.get('location'), null);
  assert.match(response.headers.get('content-type') || '', /application\/json/);
  const statement = (await response.json())[0];
  assert.deepEqual(statement.relation, [
    'delegate_permission/common.handle_all_urls',
  ]);
  assert.equal(statement.target.namespace, 'android_app');
  assert.equal(statement.target.package_name, 'com.gulsezim.memorydrop');
  assert.equal(statement.target.sha256_cert_fingerprints.length, 2);
  for (const fingerprint of statement.target.sha256_cert_fingerprints) {
    assert.match(fingerprint, /^(?:[A-F0-9]{2}:){31}[A-F0-9]{2}$/);
  }
});

test('Hosting config preserves FlutterFire and declares private headers', () => {
  const config = JSON.parse(fs.readFileSync('firebase.json', 'utf8'));
  assert.equal(config.flutter.platforms.android.default.projectId,
    'memorydrop-abc69');
  assert.equal(config.hosting.public, 'hosting');
  assert.equal(config.hosting.site, 'memorydrop-abc69');
  assert.deepEqual(config.hosting.rewrites, [
    { source: '/gift/claim/**', destination: '/gift_claim.html' },
  ]);
  const claim = config.hosting.headers.find(
    (entry) => entry.source === '/gift/claim/**',
  );
  assert.ok(claim);
  assert.ok(claim.headers.some((header) =>
    header.key === 'Referrer-Policy' && header.value === 'no-referrer'));
  assert.ok(claim.headers.some((header) =>
    header.key === 'Cache-Control' && header.value === 'no-store'));
  assert.ok(!config.hosting.ignore.includes('**/.*'));
});

test('Android App Links filter is scoped to the confirmed claim path', () => {
  const manifest = fs.readFileSync('android/app/src/main/AndroidManifest.xml', 'utf8');
  const filter = manifest.match(/<intent-filter android:autoVerify="true">([\s\S]*?)<\/intent-filter>/)?.[1];
  assert.ok(filter);
  assert.match(filter, /android\.intent\.action\.VIEW/);
  assert.match(filter, /android\.intent\.category\.DEFAULT/);
  assert.match(filter, /android\.intent\.category\.BROWSABLE/);
  assert.match(filter, /android:scheme="https"/);
  assert.match(filter, /android:host="memorydrop-abc69\.web\.app"/);
  assert.match(filter, /android:pathPrefix="\/gift\/claim\/"/);
  assert.doesNotMatch(filter, /http:|pathPattern|pathPrefix="\/"/);
});
