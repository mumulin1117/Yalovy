/* V2 raw-byte native transport and display identity handoff; no API mapping. */
(() => {
  'use strict';
  const channel = window.webkit && window.webkit.messageHandlers && window.webkit.messageHandlers.yalovyRegistration;
  if (!channel || typeof channel.postMessage !== 'function') return;
  const api = window.YalovyAPI;
  if (!api) throw new Error('Registration API is unavailable.');
  const routes = new Map(Object.entries(api.config.paths).map(([name, path]) => [api.config.baseUrl + path, name]));
  const originalFetch = window.fetch.bind(window);
  let identity = {};
  function rememberIdentity(value) {
    if (typeof value.email === 'string') {
      const email = value.email.trim().toLowerCase();
      if (email !== (identity.email || '')) identity = {};
      if (email) identity.email = email;
      else delete identity.email;
    }
    for (const key of ['nickname', 'birthday']) {
      if (typeof value[key] !== 'string') continue;
      const text = value[key].trim();
      if (text) identity[key] = text;
      else delete identity[key];
    }
  }
  document.addEventListener('input', event => {
    const input = event.target;
    if (!input || typeof input.value !== 'string' || input.type === 'password') return;
    const route = window.location.hash;
    if ((route === '#/register/account' || route === '#/login') && input.type === 'email') rememberIdentity({ email: input.value });
    if (route === '#/register/nickname' && input.tagName === 'INPUT') rememberIdentity({ nickname: input.value });
  }, true);
  window.addEventListener('hashchange', () => {
    if (['#/', ''].includes(window.location.hash)) identity = {};
  });
  const abortError = () => new DOMException('Cancelled', 'AbortError');
  async function nativeFetch(route, options) {
    const id = window.crypto.randomUUID();
    const signal = options.signal;
    if (signal && signal.aborted) throw abortError();
    const body = options.body;
    const headers = new Headers(options.headers);
    const contentType = headers.get('Content-Type');
    const encoded = api.encode(body);
    // Read display fields without altering or rebuilding the original bytes.
    const payload = JSON.parse(body);
    if (payload && typeof payload === 'object' && !Array.isArray(payload)) rememberIdentity(payload);
    const presentation = { ...identity };
    const page = window.location.hash;
    const nickname = typeof payload?.email === 'string' ? payload.email.trim() : '';
    const nicknameOpen = route === 'open' && ['#/register/nickname', '#/register/face'].includes(page);
    const nicknameResult = route === 'result' && page === '#/register/face' && payload?.nickname === nickname;
    if (nickname && !Object.hasOwn(payload, 'password') && (nicknameOpen || nicknameResult)) {
      presentation.registrationNickname = nickname;
      presentation.nickname = nickname;
      delete presentation.email;
    }
    let abort;
    const cancelled = new Promise((_, reject) => {
      abort = () => {
        Promise.resolve(channel.postMessage({ operation: 'cancel', id })).catch(() => {});
        reject(abortError());
      };
      if (signal) signal.addEventListener('abort', abort, { once: true });
    });
    try {
      const response = await Promise.race([
        channel.postMessage({ operation: 'request', protocol: 2, id, route, body: encoded,
          contentType, headers: Object.fromEntries(headers.entries()) }), cancelled
      ]);
      if (signal && signal.aborted) throw abortError();
      const reply = response.body;
      if (response.handoff !== false && response.status >= 200 && response.status < 300 && reply && reply.code === 0 &&
          ['open', 'result'].includes(route) && api.destination(reply)) {
        await channel.postMessage({ operation: 'handoff', id, identity: presentation });
      }
      if (signal && signal.aborted) throw abortError();
      return new Response(JSON.stringify(reply), { status: response.status, headers: { 'Content-Type': 'application/json' } });
    } finally { if (signal) signal.removeEventListener('abort', abort); }
  }
  function traceURL(value) {
    try {
      const url = new URL(value, window.location.href);
      if (url.protocol === 'file:') return 'file:///resource';
      if (url.protocol === 'https:' || url.protocol === 'http:') return url.origin + '/_redacted_';
    } catch (_) {}
    return null;
  }
  function trace(event, id, method, url, extra = {}) {
    const entry = { operation: 'trace', id, event, method, url: url || '[resource]', ...extra };
    console.log('[Yalovy API H5]', entry);
    if (url) {
      try { Promise.resolve(channel.postMessage(entry)).catch(() => {}); } catch (_) {}
    }
  }
  async function observedFetch(input, options, url) {
    const id = window.crypto.randomUUID();
    const requestedMethod = String(options.method || (input && input.method) || 'GET').toUpperCase();
    const method = /^[A-Z]{1,12}$/.test(requestedMethod) ? requestedMethod : 'OTHER';
    const safeURL = traceURL(url);
    trace('request', id, method, safeURL);
    try {
      const response = await originalFetch(input, options);
      const rawLength = response.headers.get('Content-Length');
      const length = rawLength && /^\d+$/.test(rawLength) ? Number(rawLength) : NaN;
      const metadata = { status: response.status };
      if (Number.isSafeInteger(length) && length >= 0) metadata.bytes = length;
      trace('response', id, method, safeURL, metadata);
      return response;
    } catch (error) {
      trace('failure', id, method, safeURL);
      throw error;
    }
  }
  window.fetch = function (input, options = {}) {
    const url = typeof input === 'string' ? input : input && (input.url || input.href);
    const route = routes.get(url);
    if (!route) return observedFetch(input, options, url);
    if ((options.method || 'GET').toUpperCase() !== 'POST') return Promise.reject(new Error('Unsupported method'));
    return nativeFetch(route, options);
  };
})();
