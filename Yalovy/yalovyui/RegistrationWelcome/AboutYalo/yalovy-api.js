/* V2 transport helpers. The supplied H5 owns the registration protocol and flow. */
(() => {
  'use strict';
  const query = new URLSearchParams(window.location.search);
  const names = ['open', 'userStatus', 'session', 'result', 'decline'];
  const identity = name => query.getAll(name).length === 1 ? query.get(name).trim() : '';
  // The native environment is applied before the delivered module reads and caches
  // face-config. Browser previews retain that file's standalone configuration.
  function faceConfiguration() {
    const fallback = window.__REGISTRATION_FACE_CONFIG__ || {};
    const context = window.__YALOVY_CONTEXT__;
    const channel = window.webkit && window.webkit.messageHandlers && window.webkit.messageHandlers.yalovyRegistration;
    if (!channel || typeof channel.postMessage !== 'function' || !context || typeof context !== 'object' || Array.isArray(context) ||
        !['test', 'normal'].includes(context.registrationEnvironment)) return fallback;
    if (!['appId', 'appVersion', 'deviceId'].every(name =>
      typeof context[name] === 'string' && context[name] && context[name] === identity(name))) return fallback;
    try {
      if (typeof context.baseUrl !== 'string' || /[\s\\]/.test(context.baseUrl)) return fallback;
      const base = new URL(context.baseUrl);
      if (base.protocol !== 'https:' || !base.hostname || base.username || base.password ||
          base.pathname !== '/' || base.search || base.hash) return fallback;
      if (!context.paths || typeof context.paths !== 'object' || Array.isArray(context.paths)) return fallback;
      const paths = {};
      for (const name of names) {
        const path = context.paths[name];
        if (typeof path !== 'string' || !path.startsWith('/client/') || /[\s\\?#]/.test(path)) return fallback;
        const url = new URL(path, base);
        if (url.origin !== base.origin || url.pathname !== path || url.search || url.hash) return fallback;
        paths[name + 'Path'] = path;
      }
      const selected = Object.assign({}, fallback, paths, { baseUrl: base.origin });
      window.__REGISTRATION_FACE_CONFIG__ = selected;
      return selected;
    } catch (_) { return fallback; }
  }
  const supplied = faceConfiguration();
  const config = Object.freeze({
    baseUrl: supplied.baseUrl,
    paths: Object.freeze(Object.fromEntries(names.map(name => [name, supplied[name + 'Path']]))),
    appId: identity('appId'), appVersion: identity('appVersion'),
    deviceId: identity('deviceId'), pushToken: identity('pushToken')
  });
  const encoder = new TextEncoder();
  const cancelled = () => new DOMException('Cancelled', 'AbortError');
  const badResponse = () => new Error('The verification service returned an invalid response. Please try again.');
  function encode(text) {
    if (typeof text !== 'string') throw new TypeError('Expected the original JSON request text.');
    const bytes = encoder.encode(text);
    let binary = '';
    for (let start = 0; start < bytes.length; start += 0x8000) {
      binary += String.fromCharCode.apply(null, bytes.subarray(start, start + 0x8000));
    }
    return btoa(binary);
  }
  function headers() {
    if (!config.appId || !config.appVersion || !config.deviceId) throw new Error('App configuration is incomplete.');
    return { 'Content-Type': 'application/json', appId: config.appId,
      appVersion: config.appVersion, deviceNo: config.deviceId };
  }
  function destination(body) {
    const value = body && body.h5Url;
    if (typeof value !== 'string' || !value || value !== value.trim() || value.length > 16384 || /[\x00-\x1f\x7f]/.test(value)) return null;
    try {
      const url = new URL(value);
      return url.protocol === 'https:' && url.hostname && !url.username && !url.password ? value : null;
    } catch (_) { return null; }
  }
  async function openAttempt(options, signal) {
    if (signal.aborted) throw cancelled();
    const attempt = new AbortController();
    let abort, timer;
    const stopped = new Promise((_, reject) => {
      abort = () => { attempt.abort(); reject(cancelled()); };
      signal.addEventListener('abort', abort, { once: true });
    });
    const timeout = new Promise((_, reject) => {
      timer = setTimeout(() => { attempt.abort(); reject(badResponse()); }, 20000);
    });
    try {
      return await Promise.race([
        (async () => {
          const response = await window.fetch(config.baseUrl + config.paths.open,
            Object.assign({}, options, { signal: attempt.signal }));
          if (signal.aborted || attempt.signal.aborted) throw cancelled();
          if (response.status < 200 || response.status >= 300) throw badResponse();
          const body = await response.json();
          if (signal.aborted || attempt.signal.aborted) throw cancelled();
          if (!body || body.code !== 0 || typeof body.message !== 'string' || !body.message.trim() ||
              typeof body.isNewUser !== 'boolean' || !destination(body)) throw badResponse();
          return body;
        })(), stopped, timeout
      ]);
    } finally {
      clearTimeout(timer);
      signal.removeEventListener('abort', abort);
      attempt.abort();
    }
  }
  function waitForRetry(signal) {
    return new Promise((resolve, reject) => {
      if (signal.aborted) { reject(cancelled()); return; }
      const cleanup = () => { clearTimeout(timer); signal.removeEventListener('abort', abort); };
      const abort = () => { cleanup(); reject(cancelled()); };
      const timer = setTimeout(() => { cleanup(); resolve(); }, 1500);
      signal.addEventListener('abort', abort, { once: true });
    });
  }
  // Startup retains AboutYalo's lifecycle-bound retry. Login and registration
  // continue to use the supplied v2 code without intercepting its retry policy.
  async function requestOpen(options = {}, parentSignal = options.signal) {
    if (parentSignal && parentSignal.aborted) throw cancelled();
    const request = Object.assign({ method: 'POST', headers: headers(),
      body: JSON.stringify(config.pushToken ? { pushToken: config.pushToken } : {}) }, options);
    const lifecycle = new AbortController();
    const stop = () => lifecycle.abort();
    window.addEventListener('pagehide', stop, { once: true });
    if (parentSignal) parentSignal.addEventListener('abort', stop, { once: true });
    try {
      while (!lifecycle.signal.aborted) {
        try { return await openAttempt(request, lifecycle.signal); }
        catch (_) { if (lifecycle.signal.aborted) throw cancelled(); }
        await waitForRetry(lifecycle.signal);
      }
      throw cancelled();
    } finally {
      window.removeEventListener('pagehide', stop);
      if (parentSignal) parentSignal.removeEventListener('abort', stop);
      lifecycle.abort();
    }
  }
  window.YalovyAPI = Object.freeze({ config, encode, headers, destination, requestOpen });
})();
