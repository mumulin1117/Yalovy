'use strict';
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const vm = require('node:vm');
const { webcrypto } = require('node:crypto');
const source = fs.readFileSync(path.join(__dirname, '../RegistrationWelcome/AboutYalo/yalovy-api.js'), 'utf8');
const paths = { open: '/open', session: '/session', image: '/image', result: '/result', decline: '/decline' };
let checks = 0;
function expect(value, note) { checks++; assert.ok(value, note); }
function equal(actual, expected, note) { checks++; assert.deepEqual(JSON.parse(JSON.stringify(actual)), expected, note); }
async function rejected(operation, note) {
  checks++;
  await assert.rejects(async () => operation(), undefined, note);
}
function load(native, search = '') {
  const window = {
    location: { search },
    __YALOVY_CONTEXT__: native,
    __REGISTRATION_FACE_CONFIG__: { baseUrl: 'https://fallback.example.com',
      ...Object.fromEntries(Object.entries(paths).map(([name, value]) => [name + 'Path', value])) }
  };
  vm.runInNewContext(source, { window, URLSearchParams, URL, TextEncoder, Uint8Array, Blob, crypto: webcrypto, btoa });
  return window;
}
const json = encoded => JSON.parse(Buffer.from(encoded.body, 'base64').toString('utf8'));
(async () => {
  const window = load({ appId: '39400055', appVersion: '1.0.0', deviceId: 'fixture-device',
    baseUrl: 'https://configured.example.com', paths, pushToken: 'fixture-current-push' }, '?appId=ignored');
  const api = window.YalovyAPI;
  expect(api.config.baseUrl === 'https://configured.example.com', 'Native environment has priority');
  expect(api.config.appId === '39400055' && api.config.deviceId === 'fixture-device', 'One native identity');
  expect(window.__REGISTRATION_FACE_CONFIG__.imagePath === '/image', 'Compiled H5 receives migrated route config');
  const fallback = load(undefined, '?appId=39400055&appVersion=1.0.0&deviceId=fixture-query&pushToken=fixture-query-push');
  expect(fallback.YalovyAPI.config.deviceId === 'fixture-query', 'Standalone identity query');
  expect(fallback.YalovyAPI.config.baseUrl === 'https://fallback.example.com', 'Standalone environment config');
  expect(load(undefined, '?appId=first&appId=second').YalovyAPI.config.appId === '', 'Duplicate identity query rejected');
  const opened = await api.encode('open', { email: 'fixture@example.com', password: 'never-send-on-open' });
  equal(json(opened), { treatWalkOwner: 'fixture@example.com', cornerBuddyTraining: 'fixture-current-push' }, 'Open aliases and drops password');
  expect(opened.contentType === 'application/json', 'JSON content type');
  equal(json(await api.encode('open', { pushToken: 'fixture-request-push' })), { cornerBuddyTraining: 'fixture-request-push' }, 'Only current request push override');
  equal(json(await api.encode('open', { pushToken: '' })), {}, 'Explicit omitted current push is not replaced');
  equal(json(await api.encode('session', { consent: true })), { petOwnerMeetup: true, cornerBuddyTraining: 'fixture-current-push' }, 'Explicit consent alias');
  for (const consent of [false, 1, 'true', null, undefined]) await rejected(() => api.encode('session', { consent }), 'Consent must be Boolean true');
  const result = json(await api.encode('result', { verificationId: 'fixture-verification', referenceImageId: 'fixture-image',
    email: 'fixture@example.com', password: 'fixture-password', nickname: 'Fixture', birthday: '2000-01-01' }));
  equal(result, { circleCornerFurry: 'fixture-verification', circleCuriousPlayful: 'fixture-image',
    treatWalkOwner: 'fixture@example.com', cuddleDiscoverPlayful: 'fixture-password', charmTinyMoment: 'Fixture',
    companionsCharmFeed: '2000-01-01', cornerBuddyTraining: 'fixture-current-push' }, 'Registration aliases');
  await rejected(() => api.encode('result', { password: 'fixture-password' }), 'Result verification ID required');
  await rejected(() => api.encode('result', { verificationId: 'fixture', password: 'é'.repeat(37) }), 'Password UTF8 byte bound');
  await rejected(() => api.encode('result', { verificationId: 'fixture', nickname: '🦊'.repeat(65) }), 'Nickname UTF16 bound');
  await rejected(() => api.encode('open', { email: 'x'.repeat(255) }), 'Email character bound');
  await rejected(() => api.encode('result', { verificationId: 'fixture', email: 'not-an-email' }), 'Result email syntax');
  for (const birthday of ['0999-01-01', '2026-02-30', '9999-01-01', '2000-1-1']) {
    await rejected(() => api.encode('result', { verificationId: 'fixture', birthday }), 'Birthday calendar and date bound');
  }
  for (const reason of ['PRIVACY_CONCERN', 'CAMERA_UNAVAILABLE', 'USER_CANCELLED']) {
    expect(json(await api.encode('decline', { reason })).fetchMeetupMemory === reason, 'Decline reason preserved');
  }
  await rejected(() => api.encode('decline', { reason: 'OTHER' }), 'Unknown decline reason rejected');
  await rejected(() => api.encode('unknown', {}), 'Unknown endpoint rejected');
  const photo = new Blob([new Uint8Array([0, 1, 255, 128])], { type: 'image/jpeg' });
  const image = await api.encode('image', {}, { files: [photo], reportID: 'fixture-report' });
  const imageBytes = Buffer.from(image.body, 'base64');
  const multipart = imageBytes.toString('latin1');
  const boundary = image.contentType.split('boundary=')[1];
  expect(/^[A-Za-z0-9_-]{1,80}$/.test(boundary), 'Multipart safe boundary');
  expect(multipart.startsWith('--' + boundary + '\r\n') && multipart.endsWith('--' + boundary + '--\r\n'), 'Multipart delimiters');
  expect(multipart.includes('name="cornerTreatTreat"\r\n\r\n39400055\r\n'), 'Multipart project alias');
  expect(multipart.includes('name="snuggleFetchSharing"\r\n\r\n1.0.0\r\n'), 'Multipart version alias');
  expect(multipart.includes('name="cuddleRoutineDiscover"; filename="face"'), 'Multipart file alias');
  expect(imageBytes.includes(Buffer.from([0, 1, 255, 128])), 'Binary photo bytes preserved');
  expect(image.reportID === 'fixture-report', 'Report identity stays outside body');
  await rejected(() => api.encode('image', {}, { files: [photo] }), 'Image report required');
  await rejected(() => api.encode('image', {}, { files: [photo], reportID: 'fixture\r\nInjected: true' }), 'Report header newline rejected');
  await rejected(() => api.encode('image', {}, { files: [], reportID: 'fixture' }), 'At least one image');
  await rejected(() => api.encode('image', {}, { files: Array(101).fill(photo), reportID: 'fixture' }), 'At most 100 images');
  await rejected(() => api.encode('image', {}, { files: [new Blob([new Uint8Array(200 * 1024 + 1)], { type: 'image/jpeg' })], reportID: 'fixture' }), '200KiB image bound');
  await rejected(() => api.encode('image', {}, { files: [new Blob(['fixture'], { type: 'text/html' })], reportID: 'fixture' }), 'Image content type bound');
  const token = { keyName: 'fixture-key', nonce: 'fixture-nonce', capability: '{"fixture":["subscribe"]}',
    inner: { smileFurryMemory: 'third-party-key-stays-unchanged' } };
  const decoded = api.decode({ momentMemoryNotes: 0, moodGallerySnuggle: 'ok', buddyPlaytimeTraining: false,
    smileFurryMemory: 'https://example.com/welcome', sweetCompanionsMood: token,
    friendshipCollarGentle: [{ playtimeCompanionsSeasonal: 'fixture-image', naptimeTailMood: 'PENDING' }] });
  expect(decoded.longtoken === token && decoded.longtoken.inner.smileFurryMemory === 'third-party-key-stays-unchanged', 'Third-party credentials are opaque');
  equal(decoded.images, [{ imageId: 'fixture-image', status: 'PENDING' }], 'Image response aliases');
  expect(!('status' in decoded) && !('accessMode' in decoded), 'Device route is not invented verification');
  expect(api.destination(decoded) === 'https://example.com/welcome', 'Canonical HTTPS destination');
  equal(api.decode({ momentMemoryNotes: 429, moodGallerySnuggle: 'rate limited' }), { code: 429, message: 'rate limited' }, 'Error envelope needs no H5 URL');
  for (const code of [true, '0', 0.5, Infinity]) await rejected(() => api.decode({ momentMemoryNotes: code, moodGallerySnuggle: 'ok' }), 'Strict integer code');
  await rejected(() => api.decode({ code: 0, message: 'ok' }), 'Alias envelope required');
  await rejected(() => api.decode({ momentMemoryNotes: 0 }), 'Message required');
  await rejected(() => api.decode({ momentMemoryNotes: 0, moodGallerySnuggle: 'ok', sweetCompanionsMood: 'token-string' }), 'Credential must be object or null');
  await rejected(() => api.decode({ momentMemoryNotes: 0, moodGallerySnuggle: 'ok', buddyPlaytimeTraining: 0 }), 'Strict new-device boolean');
  await rejected(() => api.decode({ momentMemoryNotes: 0, moodGallerySnuggle: 'ok', trainingTrainingPlaytime: -1 }), 'Strict numeric session lifetime');
  await rejected(() => api.decode({ momentMemoryNotes: 0, moodGallerySnuggle: 'ok', friendshipCollarGentle: [{}] }), 'Strict image items');
  for (const h5Url of ['http://example.com', 'javascript:alert(1)', 'file:///tmp/a', 'https://user:secret@example.com', ' https://example.com', 'https://example.com/a\nb']) {
    expect(api.destination({ h5Url }) === null, 'Unsafe destination rejected');
    await rejected(() => api.decode({ momentMemoryNotes: 0, moodGallerySnuggle: 'ok', smileFurryMemory: h5Url }), 'Unsafe wire destination rejected');
  }
  expect(api.decode({ momentMemoryNotes: 0, moodGallerySnuggle: 'ok', sweetCompanionsMood: null }).longtoken === null, 'Null credential preserved');
  console.log(`PASS: ${checks} H5 API protocol assertions; no requests or biometric sessions sent.`);
})().catch(error => { console.error(error.stack); process.exitCode = 1; });
