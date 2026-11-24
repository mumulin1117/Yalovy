/* Shared native-container status UI. This page has no API or camera bridge. */
(() => {
  'use strict';
  const state = new URLSearchParams(window.location.search).get('state');
  if (state === 'transition') {
    window.YalovyLoading.present();
    return;
  }
  if (state === 'error') window.YalovyLoading.fail('Unable to open this page. Please try again.');
  else window.YalovyLoading.start();
  for (const [id, action] of [['retry', 'retry'], ['back', 'back']]) {
    document.getElementById(id).addEventListener('click', () => {
      const channel = window.webkit && window.webkit.messageHandlers && window.webkit.messageHandlers.yalovyPage;
      if (channel && typeof channel.postMessage === 'function') channel.postMessage({ action });
    });
  }
})();
