/* The server chooses the startup page for this persisted device. */
(() => {
  'use strict';
  const loading = window.YalovyLoading;
  const retry = document.getElementById('retry');
  const lifetime = new AbortController();
  window.addEventListener('pagehide', () => lifetime.abort(), { once: true });
  let active = false;
  async function start() {
    if (active) return;
    active = true;
    loading.start();
    try {
      const api = window.YalovyAPI;
      const body = await api.requestOpen({ method: 'POST', body: '{}' }, lifetime.signal);
      const url = api.destination(body);
      if (!url) throw new Error('Startup unavailable');
      const channel = window.webkit && window.webkit.messageHandlers && window.webkit.messageHandlers.openUrl;
      if (!channel || typeof channel.postMessage !== 'function') throw new Error('App transport unavailable');
      channel.postMessage(url);
    } catch (_) {
      if (lifetime.signal.aborted) return;
      loading.fail('Unable to connect. Please try again.');
    } finally { active = false; }
  }
  retry.addEventListener('click', start);
  start();
})();
