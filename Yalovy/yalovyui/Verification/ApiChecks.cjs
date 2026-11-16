'use strict';
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const vm = require('node:vm');
const folder = path.join(__dirname, '../RegistrationWelcome/AboutYalo');
const source = fs.readFileSync(path.join(folder, 'yalovy-api.js'), 'utf8');
let checks = 0;
function expect(value, note) { checks++; assert.ok(value, note); }
function fixture(search = '?appId=39400055&appVersion=1.0.0&deviceId=fixture-device&pushToken=fixture-push', options = {}) {
  const supplied = { baseUrl: 'https://yalovymuse.online', openPath: '/client/face-verification/open',
    userStatusPath: '/client/face-verification/user-status', sessionPath: '/client/face-verification/session',
    resultPath: '/client/face-verification/result', declinePath: '/client/face-verification/decline' };
  const window = new EventTarget();
  Object.assign(window, { location: { search }, __REGISTRATION_FACE_CONFIG__: supplied,
    __YALOVY_CONTEXT__: Object.hasOwn(options, 'context') ? options.context
      : { baseUrl: 'https://wrong.invalid', appId: 'wrong', paths: { open: '/wrong-alias' } } });
  if (options.native) window.webkit = { messageHandlers: { yalovyRegistration: options.channel || { postMessage() {} } } };
  vm.runInNewContext(source, { window, URLSearchParams, URL, TextEncoder, Uint8Array, btoa,
    DOMException, AbortController, setTimeout, clearTimeout });
  return { api: window.YalovyAPI, supplied, window };
}
const canonicalPaths = { open: '/client/face-verification/open', userStatus: '/client/face-verification/user-status',
  session: '/client/face-verification/session', result: '/client/face-verification/result', decline: '/client/face-verification/decline' };
function environmentContext() {
  return { registrationEnvironment: 'normal', baseUrl: 'https://yalovymuse.online',
    appId: '39400055', appVersion: '1.0.0', deviceId: 'fixture-device', paths: { ...canonicalPaths } };
}
function environmentQuery(context) {
  return `?appId=${context.appId}&appVersion=${context.appVersion}&deviceId=${context.deviceId}`;
}
(async () => {
  const { api, supplied, window } = fixture();
  expect(window.__REGISTRATION_FACE_CONFIG__ === supplied, 'The delivered face configuration is never rewritten');
  expect(api.config.baseUrl === supplied.baseUrl, 'Use the configured domain, not a native override');
  expect(api.config.paths.open === supplied.openPath, 'Use the delivered original Open path');
  expect(api.config.paths.userStatus === supplied.userStatusPath, 'Include the new user-status route');
  expect(!('image' in api.config.paths), 'No obsolete photo-upload endpoint');
  expect(Object.keys(api.config.paths).length === 5, 'V2 has exactly the five supplied endpoints');
  expect(Object.isFrozen(api.config) && Object.isFrozen(api.config.paths), 'Transport configuration is immutable');
  expect(api.config.appId === '39400055' && api.config.deviceId === 'fixture-device', 'Identity is read from entry Query');
  assert.deepEqual(JSON.parse(JSON.stringify(api.headers())), { 'Content-Type': 'application/json', appId: '39400055', appVersion: '1.0.0', deviceNo: 'fixture-device' }); checks++;
  const raw = '  { "email": "keeper@example.invalid", "password": "密碼🌿", "unknown": [1, true, null] }\n';
  expect(Buffer.from(api.encode(raw), 'base64').toString('utf8') === raw, 'Native encoding preserves whitespace, UTF-8, fields and values byte for byte');
  assert.throws(() => api.encode({ email: 'not raw text' })); checks++;
  expect(api.destination({ h5Url: 'https://example.invalid/exact?key=opaque#fragment' }) === 'https://example.invalid/exact?key=opaque#fragment', 'Destination is kept exactly');
  for (const h5Url of ['', ' https://example.invalid', 'http://example.invalid', 'file:///tmp/a', 'javascript:alert(1)', 'https://user:secret@example.invalid', 'https://example.invalid/a\nb']) {
    expect(api.destination({ h5Url }) === null, 'Reject an unsafe native destination');
  }
  expect(api.destination({ smileFurryMemory: 'https://example.invalid' }) === null, 'No alias response translation');
  for (const search of ['', '?appId=39400055&appId=other&appVersion=1.0.0&deviceId=device', '?appId=39400055&appVersion=1.0.0']) {
    assert.throws(() => fixture(search).api.headers()); checks++;
  }
  const calls = [];
  window.fetch = async (url, options) => {
    calls.push({ url, options });
    return new Response(JSON.stringify({ code: 0, message: 'OK', isNewUser: true, h5Url: 'https://example.invalid/welcome' }));
  };
  const body = await api.requestOpen();
  expect(body.isNewUser === true && body.h5Url === 'https://example.invalid/welcome', 'Startup returns the original envelope');
  expect(calls.length === 1 && calls[0].url === supplied.baseUrl + supplied.openPath, 'Startup uses only the original Open endpoint');
  assert.deepEqual(JSON.parse(calls[0].options.body), { pushToken: 'fixture-push' }); checks++;
  expect(calls[0].options.headers.deviceNo === 'fixture-device', 'Startup carries the same persisted device identity');
  for (const environment of ['normal']) {
    const context = environmentContext(environment);
    const f = fixture(environmentQuery(context), { context, native: true });
    expect(f.window.__REGISTRATION_FACE_CONFIG__ !== f.supplied, `${environment}: native environment is applied before the delivered module runs`);
    expect(f.supplied.baseUrl === 'https://yalovymuse.online', `${environment}: the browser fallback object stays unchanged`);
    expect(f.api.config.baseUrl === context.baseUrl && f.window.__REGISTRATION_FACE_CONFIG__.baseUrl === context.baseUrl,
      `${environment}: startup transport and delivered module share the native service origin`);
    expect(f.api.config.appId === context.appId && f.api.headers().appId === context.appId,
      `${environment}: native-selected identity remains the entry Query identity`);
    for (const [name, path] of Object.entries(context.paths)) {
      expect(f.api.config.paths[name] === path && f.window.__REGISTRATION_FACE_CONFIG__[name + 'Path'] === path,
        `${environment}: ${name} remains canonical in both H5 consumers`);
      expect(new URL(path, f.api.config.baseUrl).origin === context.baseUrl, `${environment}: ${name} remains on the selected origin`);
    }
    expect(Buffer.from(f.api.encode(raw), 'base64').toString('utf8') === raw, `${environment}: environment selection preserves original request bytes`);
    const requests = [];
    f.window.fetch = async (url, options) => {
      requests.push({ url, options });
      return new Response(JSON.stringify({ code: 0, message: 'OK', isNewUser: false, h5Url: 'https://example.invalid/community' }));
    };
    await f.api.requestOpen();
    expect(requests.length === 1 && requests[0].url === context.baseUrl + context.paths.open,
      `${environment}: startup requests the selected host and canonical Open path`);
  }
  const production = environmentContext();
  const badContexts = [
    null, {}, { ...production, registrationEnvironment: 'unsupported' }, { ...production, registrationEnvironment: true },
    { ...production, registrationEnvironment: undefined }, { ...production, appId: 'other' }, { ...production, appVersion: '2.0' },
    { ...production, deviceId: 'other-device' }, { ...production, deviceId: undefined },
    { ...production, baseUrl: 'http://example.invalid' }, { ...production, baseUrl: 'https://user:secret@example.invalid' },
    { ...production, baseUrl: 'https://example.invalid/prefix' }, { ...production, baseUrl: 'https://example.invalid?mode=test' },
    { ...production, baseUrl: 'https://example.invalid#test' }, { ...production, baseUrl: 'https://exam\nple.invalid' },
    { ...production, baseUrl: 'https://example.invalid\\evil' }, { ...production, paths: null }, { ...production, paths: [] },
    ...[undefined, '//other.invalid/open', 'https://other.invalid/open', '/simple3/test', '/client/../open',
      '/client/open?value=1', '/client/open#test', '/client/open\n', '/client/\\other.invalid/open']
      .map(open => ({ ...production, paths: { ...production.paths, open } }))
  ];
  for (const context of badContexts) {
    const f = fixture(environmentQuery(production), { context, native: true });
    expect(f.window.__REGISTRATION_FACE_CONFIG__ === f.supplied && f.api.config.baseUrl === f.supplied.baseUrl,
      'Incomplete, unsafe or mismatched native context never replaces the delivered browser configuration');
  }
  for (const options of [{ context: production }, { context: production, native: true, channel: { postMessage: true } },
    { context: { baseUrl: 'https://wrong.invalid', appId: 'wrong', paths: { open: '/wrong-alias' } }, native: true }]) {
    const f = fixture(environmentQuery(production), options);
    expect(f.window.__REGISTRATION_FACE_CONFIG__ === f.supplied && f.api.config.baseUrl === f.supplied.baseUrl,
      'Browser preview, invalid bridge and unmarked legacy context retain the delivered configuration');
  }
  const duplicate = fixture(environmentQuery(production) + '&appId=' + production.appId, { context: production, native: true });
  expect(duplicate.window.__REGISTRATION_FACE_CONFIG__ === duplicate.supplied, 'Duplicate Query identity cannot select a native environment');
  console.log(`PASS: ${checks} v2 API transport assertions; no live requests or biometric sessions.`);
})().catch(error => { console.error(error.stack); process.exitCode = 1; });
