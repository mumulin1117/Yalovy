(() => {
  'use strict';
  const brand = window.YalovyBrand || {};
  const page = document.body.dataset.page;
  const rules = page === 'community-rules';
  const pages = brand.pages || {};
  document.title = brand.name || '';
  document.querySelectorAll('[data-brand-name]').forEach(node => { node.textContent = brand.name || ''; });
  const title = document.getElementById('page-title');
  title.textContent = rules ? (pages.communityTitle || 'A little kindness goes a long way.') : (pages.welcomeTitle || 'Make room for meaningful moments.');
  document.getElementById('page-description').textContent = rules
    ? (pages.communitySubtitle || 'Help make this a thoughtful space for everyone.')
    : (pages.welcomeSubtitle || 'Discover, share, and enjoy what matters to you.');
  const image = document.getElementById('brand-art');
  const imageURL = rules ? brand.logoURL : (brand.heroURL || brand.logoURL);
  if (image && imageURL) { image.src = imageURL; image.hidden = false; }
  if (rules) {
    const list = document.getElementById('rule-list');
    (pages.communityRules || []).forEach((rule, index) => {
      const item = document.createElement('li');
      const number = document.createElement('span'); number.className = 'rule-number'; number.textContent = String(index + 1).padStart(2, '0');
      const copy = document.createElement('div');
      const heading = document.createElement('h2'); heading.textContent = rule.title;
      const text = document.createElement('p'); text.textContent = rule.body;
      copy.append(heading, text); item.append(number, copy); list.append(item);
    });
  }
  const button = document.getElementById('continue');
  button.textContent = rules ? (pages.acknowledgeLabel || 'I know') : (pages.continueLabel || 'Continue');
  let sent = false;
  button.addEventListener('click', () => {
    if (sent) return;
    const name = rules ? 'yalovyCommunityRules' : 'yalovyWelcome';
    const handler = window.webkit?.messageHandlers?.[name];
    if (!handler || typeof handler.postMessage !== 'function') {
      window.dispatchEvent(new CustomEvent('projectPageContinue', { detail: { page } }));
      return;
    }
    sent = true;
    handler.postMessage(rules
      ? { action: 'acknowledge', source: 'yalovy-community-rules', version: 1 }
      : { action: 'continue', source: 'yalovy-welcome', version: 1 });
    button.disabled = true;
  });
  const stop = event => event.preventDefault();
  ['contextmenu', 'selectstart', 'copy', 'cut', 'dragstart', 'dblclick', 'gesturestart', 'gesturechange', 'gestureend'].forEach(name => document.addEventListener(name, stop, { passive: false }));
  document.addEventListener('touchstart', event => { if (event.touches.length > 1) event.preventDefault(); }, { passive: false });
  if (!rules) {
    document.addEventListener('touchmove', stop, { passive: false });
    document.addEventListener('wheel', stop, { passive: false });
  }
})();
