'use strict';
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const vm = require('node:vm');
const source = fs.readFileSync(path.join(__dirname, '../RegistrationWelcome/AboutYalo/yalovy-api.js'), 'utf8');
const compiled = fs.readFileSync(path.join(__dirname, '../RegistrationWelcome/index.html'), 'utf8');
const requestStart = compiled.indexOf('async function Fc(');
const requestEnd = compiled.indexOf('function Ic', requestStart);
assert.ok(requestStart >= 0 && requestEnd > requestStart, 'The real compiled request function is available');
const compiledRequest = compiled.slice(requestStart, requestEnd);
let checks = 0;
function expect(value, note) { checks++; assert.ok(value, note); }
const success = () => ({ code: 0, message: 'ok', isNewUser: false, h5Url: 'https://example.com/community' });
const rawSuccess = () => ({ momentMemoryNotes: 0, moodGallerySnuggle: 'ok',
  buddyPlaytimeTraining: false, smileFurryMemory: 'https://example.com/community' });
const response = (body = success(), status = 200) => ({ status, json: async () => body });
const drain = async () => { for (let n = 0; n < 40; n++) await Promise.resolve(); };
function watch(promise) {
  const result = { state: 'pending' };
  promise.then(value => Object.assign(result, { state: 'resolved', value }),
    error => Object.assign(result, { state: 'rejected', error }));
  return result;
}
function fixture(outcomes) {
  let now = 0, nextID = 1;
  const timers = new Map(), calls = [], pageListeners = new Set();
  const window = new EventTarget();
  const add = window.addEventListener.bind(window), remove = window.removeEventListener.bind(window);
  window.addEventListener = (type, fn, options) => { if (type === 'pagehide') pageListeners.add(fn); add(type, fn, options); };
  window.removeEventListener = (type, fn, options) => { if (type === 'pagehide') pageListeners.delete(fn); remove(type, fn, options); };
  window.location = { search: '' };
  window.__YALOVY_CONTEXT__ = { baseUrl: 'https://api.example.com', appId: '39400055', appVersion: '1.0.0',
    deviceId: 'fixture-device', paths: { open: '/open', session: '/session', image: '/image', result: '/result', decline: '/decline' } };
  window.fetch = (url, options) => {
    calls.push({ url, options, at: now });
    const outcome = outcomes[calls.length - 1];
    if (typeof outcome === 'function') return outcome(options);
    if (outcome instanceof Error) return Promise.reject(outcome);
    return Promise.resolve(outcome || response());
  };
  const context = vm.createContext({ window, URLSearchParams, URL, TextEncoder, Uint8Array, Blob, btoa,
    DOMException, AbortController,
    setTimeout: (fn, delay) => { const id = nextID++; timers.set(id, { at: now + delay, fn }); return id; },
    clearTimeout: id => timers.delete(id) });
  vm.runInContext(source, context);
  function realRequest() {
    context.Pc = () => window.__REGISTRATION_FACE_CONFIG__;
    vm.runInContext(compiledRequest, context);
    return vm.runInContext('Fc', context);
  }
  async function tick(milliseconds) {
    await drain();
    const end = now + milliseconds;
    while (true) {
      const next = [...timers.entries()].filter(([, timer]) => timer.at <= end)
        .sort((a, b) => a[1].at - b[1].at || a[0] - b[0])[0];
      if (!next) break;
      now = next[1].at;
      timers.delete(next[0]);
      next[1].fn();
      await drain();
    }
    now = end;
    await drain();
  }
  return { api: window.YalovyAPI, calls, timers, pageListeners, tick, window, realRequest };
}
function parent() {
  const controller = new AbortController(), listeners = new Set();
  const signal = controller.signal;
  const add = signal.addEventListener.bind(signal), remove = signal.removeEventListener.bind(signal);
  signal.addEventListener = (type, fn, options) => { if (type === 'abort') listeners.add(fn); add(type, fn, options); };
  signal.removeEventListener = (type, fn, options) => { if (type === 'abort') listeners.delete(fn); remove(type, fn, options); };
  return { controller, signal, listeners };
}
function clean(f, p, note) {
  expect(f.timers.size === 0 && f.pageListeners.size === 0 && (!p || p.listeners.size === 0), note);
}
(async () => {
  {
    const f = fixture([response({}, 503), response({}, 503), response(rawSuccess())]);
    const p = parent(), headers = Object.freeze({ 'Content-Type': 'application/json', fixture: 'retained' });
    const body = JSON.stringify({ email: 'fixture@example.com' });
    const options = Object.freeze({ method: 'POST', headers, body, signal: p.signal, credentials: 'omit' });
    const result = watch(f.api.requestOpen(options, p.signal));
    await f.tick(0);
    expect(f.calls.length === 1, 'Open starts immediately');
    await f.tick(1499);
    expect(f.calls.length === 1 && result.state === 'pending', 'No retry before 1500 milliseconds');
    await f.tick(1);
    expect(f.calls.length === 2 && f.calls[1].at === 1500, 'Retry starts exactly after 1500 milliseconds');
    await f.tick(1499);
    expect(f.calls.length === 2, 'Every failure receives the full delay');
    await f.tick(1);
    expect(result.state === 'resolved' && result.value.code === 0 && result.value.isNewUser === false,
      'Raw alias Open response is normalized');
    expect(f.calls.every(call => call.url === 'https://api.example.com/open'), 'Only Open is requested');
    expect(f.calls.every(call => call.options.headers === headers && call.options.body === body &&
      call.options.method === 'POST' && call.options.credentials === 'omit'), 'Every retry preserves request options');
    expect(f.calls.every(call => call.options.signal !== p.signal) && options.signal === p.signal,
      'Attempt signals do not mutate caller options');
    expect(f.calls[0].options.signal !== f.calls[1].options.signal, 'Each attempt has an independent signal');
    clean(f, p, 'Success removes timers and lifecycle listeners');
    await f.tick(60000);
    expect(f.calls.length === 3, 'Success permanently stops retrying');
  }
  {
    const malformedJSON = { status: 200, json: async () => { throw new SyntaxError('fixture invalid JSON'); } };
    const failures = [response({}, 500), response({}, 429), response({ ...success(), code: 503 }), malformedJSON,
      response({ ...success(), h5Url: undefined }), response({ ...success(), h5Url: 'http://example.com' }),
      response({ ...success(), isNewUser: undefined }), response({ ...success(), message: '  ' }),
      response({ ...success(), message: undefined }), new TypeError('fixture offline'),
      response({ ...success(), code: '0' }), response({ ...success(), code: true }),
      response({ ...success(), isNewUser: 1 }), response({ momentMemoryNotes: 0, moodGallerySnuggle: 'ok' }),
      response({ ...rawSuccess(), buddyPlaytimeTraining: 1 }), response({}, 401), response({}, 404)];
    const f = fixture([...failures, response()]);
    const result = watch(f.api.requestOpen({ method: 'POST', body: '{}' }));
    await f.tick(0);
    for (let index = 0; index < failures.length; index++) {
      expect(result.state === 'pending' && f.calls.length === index + 1, 'HTTP, network, schema and business failures keep retrying');
      await f.tick(1500);
    }
    expect(result.state === 'resolved' && f.calls.length === failures.length + 1 && f.calls.at(-1).at > 20000,
      'Retries continue beyond the former total timeout and normalize native JSON');
    clean(f, undefined, 'Long retry sequence cleans up after success');
  }
  {
    let finish;
    const f = fixture([() => new Promise(resolve => { finish = resolve; }), response()]);
    const result = watch(f.api.requestOpen({ method: 'POST' }));
    await f.tick(19999);
    expect(f.calls.length === 1 && result.state === 'pending', 'Attempt timeout is 20 seconds');
    await f.tick(1);
    expect(f.calls[0].options.signal.aborted && result.state === 'pending', 'Timeout aborts the attempt without cancelling retries');
    finish(response());
    await f.tick(1499);
    expect(f.calls.length === 1 && result.state === 'pending', 'Late success from timed out fetch cannot complete Open');
    await f.tick(1);
    expect(f.calls.length === 2 && f.calls[1].at === 21500 && result.state === 'resolved', 'Timeout retries after the required delay');
    clean(f, undefined, 'Timeout sequence cleans all timers');
  }
  {
    const f = fixture([{ status: 200, json: () => new Promise(() => {}) }, response()]);
    const result = watch(f.api.requestOpen({ method: 'POST' }));
    await f.tick(21500);
    expect(result.state === 'resolved' && f.calls.length === 2, 'The per-attempt timeout includes response JSON decoding');
    clean(f, undefined, 'JSON timeout cleans all timers');
  }
  {
    const f = fixture([]), p = parent();
    p.controller.abort();
    const result = watch(f.api.requestOpen({ method: 'POST' }, p.signal));
    await f.tick(60000);
    expect(result.state === 'rejected' && result.error.name === 'AbortError' && f.calls.length === 0,
      'An already cancelled caller never sends a request');
    clean(f, p, 'Pre-cancelled call installs no listeners');
  }
  for (const event of ['parent', 'pagehide']) {
    for (const phase of ['fetch', 'delay', 'json']) {
      let finish;
      const inflight = () => new Promise(resolve => { finish = resolve; });
      const f = fixture([phase === 'delay' ? response({}, 503) : phase === 'json' ?
        { status: 200, json: inflight } : inflight]);
      const p = parent();
      const result = watch(f.api.requestOpen({ method: 'POST', signal: p.signal }));
      await f.tick(500);
      if (event === 'parent') p.controller.abort();
      else f.window.dispatchEvent(new Event('pagehide'));
      await f.tick(0);
      expect(result.state === 'rejected' && result.error.name === 'AbortError', `${event} cancels immediately during ${phase}`);
      expect(f.calls[0].options.signal.aborted, `${event} aborts the current attempt`);
      clean(f, p, `${event} cleans timers and listeners during ${phase}`);
      if (finish) finish(phase === 'json' ? success() : response());
      await f.tick(60000);
      expect(f.calls.length === 1 && result.state === 'rejected', `${event} ignores late success and starts no more requests`);
    }
  }
  {
    const failures = Array.from({ length: 18 }, () => response({}, 503));
    const f = fixture([...failures, response()]), p = parent();
    const Fc = f.realRequest();
    const options = { method: 'POST', headers: { fixture: 'compiled-preserved' }, body: '{}' };
    const result = watch(Fc(f.api.config.paths.open, options, p.signal));
    await f.tick(20000);
    expect(result.state === 'pending' && f.calls.length === 14,
      'Real compiled Fc delegates Open before its former 20-second total timeout');
    await f.tick(7000);
    expect(result.state === 'resolved' && result.value.h5Url === success().h5Url && f.calls.length === 19,
      'Real compiled Fc accepts success after more than 20 seconds of Open failures');
    expect(f.calls.every((call, index) => call.at === index * 1500),
      'The compiled Open path retries exclusively at 1500-millisecond intervals');
    expect(f.calls.every(call => call.url === 'https://api.example.com/open' &&
      call.options.headers === options.headers && call.options.body === options.body),
      'The real compiled function preserves the Open endpoint and caller payload');
    clean(f, p, 'Compiled Open success cleans every timer and listener');
  }
  for (const phase of ['fetch', 'delay']) {
    let finish;
    const f = fixture([phase === 'delay' ? response({}, 503) : () => new Promise(resolve => { finish = resolve; })]);
    const p = parent(), Fc = f.realRequest();
    const result = watch(Fc(f.api.config.paths.open, { method: 'POST', body: '{}' }, p.signal));
    await f.tick(500);
    p.controller.abort();
    await f.tick(0);
    expect(result.state === 'rejected' && result.error.name === 'AbortError',
      `Real compiled Fc immediately cancels Open during ${phase}`);
    clean(f, p, `Compiled cancellation cleans timers and listeners during ${phase}`);
    if (finish) finish(response());
    await f.tick(60000);
    expect(result.state === 'rejected' && f.calls.length === 1,
      `Cancelled compiled Open ignores late success and cannot retry during ${phase}`);
  }
  console.log(`PASS: ${checks} Open retry assertions; virtual time only, no requests sent.`);
})().catch(error => { console.error(error.stack); process.exitCode = 1; });
