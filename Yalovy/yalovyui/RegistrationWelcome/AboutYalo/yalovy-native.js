/* Transport and display-identity handoff for the supplied registration H5. */
(() => {
  'use strict';
  const channel = window.webkit && window.webkit.messageHandlers && window.webkit.messageHandlers.yalovyRegistration;
  if (!channel || typeof channel.postMessage !== 'function') return;
  const api = window.YalovyAPI;
  if (!api) throw new Error('Registration API is unavailable.');
  const config = api.config;
  const routes = new Map(Object.entries(config.paths).map(([name, path]) => [config.baseUrl + path, name]));
  const originalFetch = window.fetch.bind(window);
  // Only display identity lives in this flow. Passwords never enter this object.
  let identity = {}, verificationID;
  function rememberIdentity(value) {
    if (typeof value.email === 'string') {
      const email = value.email.trim().toLowerCase();
      if (email !== (identity.email || '')) { identity = {}; verificationID = undefined; }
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
    if (['#/', ''].includes(window.location.hash)) { identity = {}; verificationID = undefined; }
  });
  const abortError = () => new DOMException('Cancelled', 'AbortError');
  async function nativeFetch(route, options) {
    const id = window.crypto.randomUUID();
    const signal = options.signal;
    if (signal && signal.aborted) throw abortError();
    let payload = {}, files = [], reportID;
    if (options.body instanceof FormData) {
      for (const [name, value] of options.body.entries()) {
        if (name === 'files' && value instanceof Blob) files.push(value);
      }
      reportID = new Headers(options.headers).get('reportId');
    } else if (options.body) payload = JSON.parse(options.body);
    rememberIdentity(payload);
    if (route === 'decline' && !payload.verificationId && verificationID) payload.verificationId = verificationID;
    const encoded = await api.encode(route, payload, { files, reportID });
    if (signal && signal.aborted) throw abortError();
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
        channel.postMessage({ operation: 'request', id, route, ...encoded }), cancelled
      ]);
      if (signal && signal.aborted) throw abortError();
      const body = api.decode(response.body);
      if (response.status >= 200 && response.status < 300 && body.code === 0) {
        if (route === 'session' && body.status === 'ACTION_REQUIRED') verificationID = body.verificationId;
        if (api.destination(body)) {
          // Bind presentation identity to this exact completed API request before
          // the compiled H5 forwards its server-provided URL to openUrl.
          await channel.postMessage({ operation: 'handoff', id, identity: { ...identity } });
          verificationID = undefined;
        }
        if (route === 'decline') verificationID = undefined;
      }
      if (signal && signal.aborted) throw abortError();
      return new Response(JSON.stringify(body), { status: response.status, headers: { 'Content-Type': 'application/json' } });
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
    // SDK calls may carry images or signed credentials. Observe metadata only;
    // never inspect request bodies or clone readable SDK response streams.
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
  function addDeclineOption() {
    if (window.location.hash !== '#/register/photo' || document.getElementById('yalovy-decline-verification')) return;
    const footer = document.querySelector('.footer-actions');
    if (!footer) return;
    const button = document.createElement('button');
    button.type = 'button';
    button.id = 'yalovy-decline-verification';
    button.textContent = 'Not now';
    button.style.cssText = 'border:0;background:none;color:#a6afa0;font:13px/1.5 -apple-system,sans-serif;padding:12px;cursor:pointer;';
    button.addEventListener('click', async () => {
      if (button.disabled) return;
      button.disabled = true;
      try {
        const response = await window.fetch(config.baseUrl + config.paths.decline, {
          method: 'POST', body: JSON.stringify({ reason: 'PRIVACY_CONCERN' })
        });
        const body = await response.json();
        const url = api.destination(body);
        if (!response.ok || body.code !== 0 || !url) throw new Error('Decline unavailable');
        window.webkit.messageHandlers.openUrl.postMessage(url);
      } catch (_) {
        button.textContent = 'Unable to continue. Tap to try again.';
      } finally { button.disabled = false; }
    });
    footer.append(button);
  }
  let scheduled = false;
  new MutationObserver(() => {
    if (scheduled) return;
    scheduled = true;
    requestAnimationFrame(() => { scheduled = false; addDeclineOption(); });
  }).observe(document.documentElement, { childList: true, subtree: true });
  window.addEventListener('DOMContentLoaded', addDeclineOption);
})();
