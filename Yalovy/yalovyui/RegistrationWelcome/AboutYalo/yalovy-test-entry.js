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
      // #warning 【新项目接入】测试欢迎/准则页：核对 enter 消息及 #get-started/#agree 的唯一按钮标记；下方继续复用正式 v1 桥，不能仅收到 enter 就进入主页。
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
