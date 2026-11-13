'use strict';
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const vm = require('node:vm');
const source = fs.readFileSync(path.join(__dirname, '../RegistrationWelcome/AboutYalo/yalovy-test-entry.js'), 'utf8');
let checks = 0;
function expect(value, note) { checks++; assert.ok(value, note); }
function fixture(options = {}) {
  const calls = [];
  const window = new EventTarget();
  let nodes = [];
  const document = { querySelectorAll(selector) { return nodes.filter(node => '#' + node.id === selector); } };
  const handlers = {
    yalovyWelcome: { postMessage(payload) { calls.push({ handler: 'yalovyWelcome', payload }); } },
    yalovyCommunityRules: { postMessage(payload) { calls.push({ handler: 'yalovyCommunityRules', payload }); } }
  };
  if (options.handlers !== null) window.webkit = { messageHandlers: options.handlers || handlers };
  if (Object.hasOwn(options, 'existing')) window.ReactNativeWebView = options.existing;
  const context = vm.createContext({ window, document });
  function inject() { vm.runInContext(source, context); }
  function node(id, tagName = 'BUTTON') {
    const callbacks = [];
    const button = { id, tagName,
      addEventListener(event, callback) { expect(event === 'click', 'The supplied page binds its original click event'); callbacks.push(callback); },
      click() { for (const callback of callbacks) callback.call(button); }
    };
    return button;
  }
  document.getElementById = id => nodes.find(node => node.id === id) || null;
  inject();
  return { window, calls, handlers, inject, context, node,
    setNodes(value) { nodes = value; },
    send(message = 'enter') { window.ReactNativeWebView.postMessage(message); },
    hide() { window.dispatchEvent(new Event('pagehide')); }
  };
}
const expected = {
  welcome: { handler: 'yalovyWelcome', payload: { action: 'continue', source: 'yalovy-welcome', version: 1 } },
  guide: { handler: 'yalovyCommunityRules', payload: { action: 'acknowledge', source: 'yalovy-community-rules', version: 1 } }
};
// The default fixtures are the exact inline scripts from the supplied HTML files.
// Pass those files as arguments to exercise their current bytes without bundling them.
const suppliedScripts = {
  welcome: `document.getElementById('get-started').addEventListener('click', function () {
      if (window.ReactNativeWebView) {
        window.ReactNativeWebView.postMessage('enter');
      }
    });`,
  guide: `document.getElementById('agree').addEventListener('click', function () {
      if (window.ReactNativeWebView) {
        window.ReactNativeWebView.postMessage('enter');
      }
    });`
};
function suppliedPage(kind, file) {
  if (!file) return { id: kind === 'welcome' ? 'get-started' : 'agree', script: suppliedScripts[kind] };
  const html = fs.readFileSync(file, 'utf8');
  const id = kind === 'welcome' ? 'get-started' : 'agree';
  expect(new RegExp('<button\\b[^>]*\\bid=["\\\']' + id + '["\\\']', 'i').test(html), 'The actual supplied HTML contains its expected button');
  const scripts = [...html.matchAll(/<script\b([^>]*)>([\s\S]*?)<\/script\s*>/gi)]
    .filter(match => !/\bsrc\s*=/i.test(match[1])).map(match => match[2]);
  const selected = scripts.filter(script => script.includes(`getElementById('${id}')`) && script.includes("postMessage('enter')"));
  expect(selected.length === 1, 'Extract exactly one actual supplied button script');
  return { id, script: selected[0] };
}
for (const [index, kind] of ['welcome', 'guide'].entries()) {
  const page = suppliedPage(kind, process.argv[index + 2]);
  const f = fixture();
  expect(f.calls.length === 0 && typeof f.window.ReactNativeWebView.postMessage === 'function', 'documentStart installs the bridge before DOM exists');
  const button = f.node(page.id);
  f.setNodes([button]);
  vm.runInContext(page.script, f.context);
  button.click();
  assert.deepEqual(JSON.parse(JSON.stringify(f.calls)), [expected[kind]]); checks++;
  button.click(); f.send();
  expect(f.calls.length === 1, 'The document forwards only its first successful entry');
}
for (const ids of [[], ['get-started', 'agree'], ['get-started', 'get-started'], ['agree', 'agree']]) {
  const f = fixture(); f.setNodes(ids.map(id => f.node(id))); f.send();
  expect(f.calls.length === 0, 'Missing, double-page and duplicate button IDs never navigate');
}
for (const id of ['get-started', 'agree']) {
  const f = fixture(); f.setNodes([f.node(id, 'DIV')]); f.send();
  expect(f.calls.length === 0, 'A non-button marker cannot select an entry action');
}
for (const message of ['', 'ENTER', ' enter', 'enter ', '{"action":"enter"}', null, 1, true, {}, new String('enter')]) {
  const f = fixture(); f.setNodes([f.node('get-started')]); f.send(message);
  expect(f.calls.length === 0, 'Only the exact primitive enter string is forwarded');
}
const originalCalls = [];
const original = { postMessage(message) { originalCalls.push(message); } };
for (const existing of [original, {}, false, 0, '', () => {}]) {
  const f = fixture({ existing });
  expect(f.window.ReactNativeWebView === existing, 'Any existing non-null ReactNativeWebView value stays identical');
}
const preserved = fixture({ existing: original }); preserved.send('untouched');
expect(originalCalls.length === 1 && originalCalls[0] === 'untouched' && preserved.calls.length === 0, 'The existing postMessage implementation is neither wrapped nor intercepted');
for (const handlers of [null, {}, { yalovyWelcome: { postMessage() {} } },
  { yalovyWelcome: { postMessage() {} }, yalovyCommunityRules: { postMessage: true } }]) {
  const f = fixture({ handlers });
  expect(f.window.ReactNativeWebView === undefined, 'Both native entry handlers must be usable before installing a shim');
}
const repeat = fixture(); const shim = repeat.window.ReactNativeWebView; repeat.inject();
expect(repeat.window.ReactNativeWebView === shim, 'Repeated documentStart injection reuses the same bridge');
repeat.setNodes([repeat.node('agree')]); repeat.send();
expect(repeat.calls.length === 1 && repeat.calls[0].handler === 'yalovyCommunityRules', 'Repeated injection does not duplicate delivery');
const hidden = fixture(); hidden.setNodes([hidden.node('agree')]); hidden.hide(); hidden.send();
expect(hidden.calls.length === 0 && hidden.window.ReactNativeWebView != null, 'pagehide disables delivery without removing the bridge');
const dynamic = fixture(); dynamic.send(); dynamic.setNodes([dynamic.node('agree')]); dynamic.send();
expect(dynamic.calls.length === 1 && dynamic.calls[0].handler === 'yalovyCommunityRules', 'Button identity is resolved when enter arrives, after late DOM insertion');
const recover = fixture(); const saved = recover.handlers.yalovyWelcome.postMessage;
recover.setNodes([recover.node('get-started')]); recover.handlers.yalovyWelcome.postMessage = () => { throw new Error('retired handler'); };
assert.doesNotThrow(() => recover.send()); checks++;
expect(recover.window.ReactNativeWebView != null && recover.calls.length === 0, 'A thrown handler leaves the page bridge intact');
recover.handlers.yalovyWelcome.postMessage = saved; recover.send();
expect(recover.calls.length === 1, 'A failed delivery does not consume the one successful entry');
const reentrant = fixture(); reentrant.setNodes([reentrant.node('get-started')]);
reentrant.handlers.yalovyWelcome.postMessage = payload => { reentrant.send(); reentrant.calls.push(payload); };
reentrant.send(); expect(reentrant.calls.length === 1, 'Synchronous reentry cannot forward a second entry');
console.log(`PASS: ${checks} test-page bridge assertions; no network or device operations.`);
