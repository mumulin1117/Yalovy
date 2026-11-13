/* Injected only by the native test environment; the supplied pages stay unchanged. */
(() => {
  'use strict';
  if (window.ReactNativeWebView != null) return;
  const handlers = window.webkit && window.webkit.messageHandlers;
  const welcome = handlers && handlers.yalovyWelcome;
  const rules = handlers && handlers.yalovyCommunityRules;
  if (!welcome || typeof welcome.postMessage !== 'function' || !rules || typeof rules.postMessage !== 'function') return;
  let active = true;
  let sent = false;
  window.addEventListener('pagehide', () => { active = false; }, { once: true });
  window.ReactNativeWebView = {
    postMessage(message) {
      if (!active || sent || message !== 'enter') return;
      const starts = document.querySelectorAll('#get-started');
      const agreements = document.querySelectorAll('#agree');
      let handler, payload;
      if (starts.length === 1 && agreements.length === 0 && starts[0].tagName === 'BUTTON') {
        handler = welcome;
        payload = { action: 'continue', source: 'yalovy-welcome', version: 1 };
      } else if (agreements.length === 1 && starts.length === 0 && agreements[0].tagName === 'BUTTON') {
        handler = rules;
        payload = { action: 'acknowledge', source: 'yalovy-community-rules', version: 1 };
      } else { return; }
      sent = true;
      try { handler.postMessage(payload); }
      catch (_) { sent = false; }
    }
  };
})();
