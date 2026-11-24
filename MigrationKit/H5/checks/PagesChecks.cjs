const assert = require('node:assert/strict');
const path = require('node:path');
const { pathToFileURL } = require('node:url');
const { webkit } = require(process.env.PLAYWRIGHT_MODULE || 'playwright');

(async () => {
  const fixture = process.argv[2];
  const expectedTitle = process.argv[3] || 'NewBrand';
  assert(fixture, 'Pass generated RegistrationWelcome directory.');
  const browser = await webkit.launch({ headless: true });
  let checks = 0;
  try {
    for (const viewport of [{ width: 320, height: 568 }, { width: 375, height: 667 }, { width: 390, height: 844 }, { width: 667, height: 375 }]) {
      for (const name of ['welcome', 'community-rules']) {
        const page = await browser.newPage({ viewport });
        await page.addInitScript(() => {
          window.__messages = [];
          window.webkit = { messageHandlers: {
            yalovyWelcome: { postMessage: payload => window.__messages.push({ name: 'yalovyWelcome', payload }) },
            yalovyCommunityRules: { postMessage: payload => window.__messages.push({ name: 'yalovyCommunityRules', payload }) }
          } };
        });
        await page.goto(pathToFileURL(path.join(fixture, 'AboutYalo', name + '.html')).href);
        await page.waitForFunction(() => document.getElementById('page-title').textContent);
        const metrics = await page.evaluate(() => {
          const button = document.getElementById('continue').getBoundingClientRect();
          return { top: button.top, bottom: button.bottom, height: innerHeight, outerScroll: document.documentElement.scrollHeight > innerHeight, title: document.title };
        });
        assert(metrics.top >= 0 && metrics.bottom <= metrics.height + 1, `${name} button outside viewport`); checks++;
        assert.equal(metrics.outerScroll, false); checks++;
        assert.equal(metrics.title, expectedTitle); checks++;
        const blocked = await page.evaluate(() => ['dblclick', 'contextmenu', 'copy', 'gesturestart'].every(type => {
          const event = new Event(type, { bubbles: true, cancelable: true });
          document.dispatchEvent(event); return event.defaultPrevented;
        }));
        assert(blocked); checks++;
        await page.locator('#continue').click();
        await page.evaluate(() => document.getElementById('continue').click());
        const messages = await page.evaluate(() => window.__messages);
        assert.equal(messages.length, 1); checks++;
        assert.deepEqual(messages[0], name === 'welcome'
          ? { name: 'yalovyWelcome', payload: { action: 'continue', source: 'yalovy-welcome', version: 1 } }
          : { name: 'yalovyCommunityRules', payload: { action: 'acknowledge', source: 'yalovy-community-rules', version: 1 } }); checks++;
        await page.close();
      }
    }
    const page = await browser.newPage({ viewport: { width: 320, height: 568 } });
    await page.goto(pathToFileURL(path.join(fixture, 'AboutYalo/community-rules.html')).href);
    await page.evaluate(() => {
      const list = document.getElementById('rule-list');
      for (let i = 0; i < 30; i++) list.append(list.firstElementChild.cloneNode(true));
    });
    assert(await page.locator('.content').evaluate(node => node.scrollHeight > node.clientHeight)); checks++;
    assert(await page.locator('.content').evaluate(node => { node.scrollTop = 100; return node.scrollTop > 0; })); checks++;
    await page.close();
    process.stdout.write(`H5 template WebKit: ${checks} checks passed.\n`);
  } finally {
    await browser.close();
  }
})().catch(error => { process.stderr.write(error.stack + '\n'); process.exitCode = 1; });
