'use strict';
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const vm = require('node:vm');
const folder = path.join(__dirname, '../RegistrationWelcome/AboutYalo');
const read = name => fs.readFileSync(path.join(folder, name), 'utf8');
let checks = 0;
function expect(value, label) { checks++; assert.ok(value, label); }
const drain = async () => { for (let i = 0; i < 12; i++) await Promise.resolve(); };
function fixture({ offline = false, search = '', reducedMotion = false, pet = true, bridge = true, throwing = false } = {}) {
  const window = new EventTarget(), document = new EventTarget(), elements = {}, timers = new Map(), frames = new Map(), listeners = new Map(), classes = new Set(), messages = [];
  let now = 0, nextID = 1, drawing = 0;
  for (const id of ['spinner', 'message', 'retry', 'back', 'pet-mover', 'pet-lean', 'pet-shade', 'pet-runner', 'pet-tow']) elements[id] = {
    hidden: true, textContent: '', style: {}, listeners: {}, width: 0, height: 0,
    addEventListener(type, fn) { this.listeners[type] = fn; },
    getBoundingClientRect() { return { left: (window.innerWidth - 176) / 2, top: window.innerHeight - 186, width: 176, height: 110 }; },
    getContext() { return new Proxy({}, { get(target, name) { return name in target ? target[name] : () => { drawing++; }; } }); }
  };
  const add = window.addEventListener.bind(window), remove = window.removeEventListener.bind(window);
  window.addEventListener = (type, fn, options) => {
    if (!listeners.has(type)) listeners.set(type, new Set());
    listeners.get(type).add(fn); add(type, fn, options);
  };
  window.removeEventListener = (type, fn, options) => { listeners.get(type)?.delete(fn); remove(type, fn, options); };
  const motion = new EventTarget(); motion.matches = reducedMotion;
  window.matchMedia = () => motion;
  window.navigator = { onLine: !offline }; window.location = { search };
  window.innerWidth = 375; window.innerHeight = 667; window.devicePixelRatio = 2;
  window.requestAnimationFrame = callback => { const id = nextID++; frames.set(id, callback); return id; };
  window.cancelAnimationFrame = id => frames.delete(id);
  if (bridge) window.webkit = { messageHandlers: { yalovyPage: { postMessage(value) {
    if (throwing) throw new Error('fixture bridge unavailable');
    messages.push({ ...JSON.parse(JSON.stringify(value)), at: now });
  } } } };
  document.hidden = false;
  document.documentElement = { classList: { toggle(name, force) { if (force) classes.add(name); else classes.delete(name); } } };
  document.getElementById = id => pet || !id.startsWith('pet-') ? elements[id] : null;
  const context = vm.createContext({ window, document, URLSearchParams, AbortController,
    requestAnimationFrame: window.requestAnimationFrame, cancelAnimationFrame: window.cancelAnimationFrame,
    setTimeout(fn, delay) { const id = nextID++; timers.set(id, { fn, at: now + delay }); return id; },
    clearTimeout(id) { timers.delete(id); }
  });
  if (pet) vm.runInContext(read('pet-runner.js'), context);
  vm.runInContext(read('loading.js'), context);
  function tick(ms) {
    const end = now + ms;
    while (true) {
      const timer = [...timers].filter(([, item]) => item.at <= end).sort((a, b) => a[1].at - b[1].at)[0];
      if (!timer) break;
      now = timer[1].at; timers.delete(timer[0]); timer[1].fn();
    }
    now = end;
  }
  const f = { window, document, elements, timers, listeners, context, tick, frames, classes, messages,
    get drawing() { return drawing; }, get now() { return now; },
    async frame(ms = 16) { tick(ms); const current = [...frames]; frames.clear(); for (const [, callback] of current) callback(now); await drain(); },
    async advance(ms) { for (let left = ms; left > 0; left -= Math.min(16, left)) await f.frame(Math.min(16, left)); },
    async present(options) { const p = window.YalovyLoading.present(options); await f.frame(); await f.frame(); return p; },
    run: name => vm.runInContext(read(name), context),
    online(value) { window.navigator.onLine = value; window.dispatchEvent(new Event(value ? 'online' : 'offline')); },
    motion(value) { motion.matches = value; motion.dispatchEvent(new Event('change')); },
    visible(value) { document.hidden = !value; document.dispatchEvent(new Event('visibilitychange')); },
    resize() { window.innerWidth = 320; window.dispatchEvent(new Event('resize')); },
    dispose() { window.YalovyLoading.dispose(); }
  };
  return f;
}
(async () => {
  {
    const f = fixture(); f.run('status.js');
    expect(f.elements.spinner.hidden && f.frames.size === 0, 'Runner stays absent and has no continuous work on the first frame');
    f.tick(249); expect(f.elements.spinner.hidden, 'No brief loading flash before 250 ms');
    f.tick(1); expect(!f.elements.spinner.hidden && f.frames.size === 1, 'The same bottom runner starts at 250 ms');
    f.tick(4749); expect(f.elements.message.textContent === 'Loading…', 'Normal loading pairs the pet with Loading and no premature slow feedback');
    f.tick(1); expect(f.elements.message.textContent === 'Working hard to load…', 'Slow loading has clear feedback after 5 s');
    expect(f.elements.retry.hidden && f.elements.back.hidden, 'Slow state does not expose failure navigation');
    await f.advance(1000); expect(f.messages.length === 0 && f.drawing > 100, 'Idle galloping draws the approved pet without native messages');
    f.tick(60000); expect(!f.elements.spinner.hidden && f.elements.retry.hidden, 'Long loading never becomes a false failure');
    f.window.dispatchEvent(new Event('pagehide'));
    expect(f.timers.size === 0 && f.frames.size === 0, 'Page departure clears loading timers and every pet RAF');
    expect(['online', 'offline', 'resize', 'pagehide'].every(type => f.listeners.get(type).size === 0), 'Page departure removes presentation listeners');
    expect(await f.window.YalovyLoading.present() === false, 'A disposed loader cannot restart');
  }
  {
    const f = fixture({ offline: true }); f.run('status.js');
    expect(/offline/.test(f.elements.message.textContent), 'Initial offline state has immediate feedback');
    f.online(true); expect(f.elements.message.hidden, 'A quick reconnect clears offline text');
    f.tick(5000); f.online(false); expect(/offline/.test(f.elements.message.textContent), 'Going offline replaces slow feedback');
    f.online(true); expect(f.elements.message.textContent === 'Working hard to load…', 'Reconnecting during a long wait retains honest slow feedback');
    expect(f.elements.retry.hidden && f.messages.length === 0, 'Network events do not add API or manual retry flows'); f.dispose();
  }
  {
    const f = fixture({ search: '?state=error' }); f.run('status.js');
    expect(f.elements.spinner.hidden && !f.elements.retry.hidden && !f.elements.back.hidden, 'Native error state retains retry/back');
    expect(f.timers.size === 0 && f.frames.size === 0, 'An error schedules no animation or loading work');
    f.elements.retry.listeners.click(); f.elements.back.listeners.click();
    expect(f.messages.map(value => value.action).join(',') === 'retry,back', 'Recovery buttons retain exactly the existing messages');
    f.online(false); f.online(true); expect(/Unable to open/.test(f.elements.message.textContent), 'Reconnection cannot hide a page error');
    f.window.YalovyLoading.start(); f.tick(100); f.window.YalovyLoading.start(); f.tick(150);
    expect(f.elements.spinner.hidden, 'A fresh load restarts the short flash guard');
    f.tick(100); expect(!f.elements.spinner.hidden, 'Restarted runner still appears normally');
    f.window.YalovyLoading.fail('Connection unavailable.'); f.tick(60000);
    expect(f.elements.spinner.hidden && f.elements.message.textContent === 'Connection unavailable.' && f.frames.size === 0, 'Error cancels all prior animation and feedback work'); f.dispose();
  }
  {
    const f = fixture(), opened = [], requests = []; let complete;
    f.window.YalovyAPI = { requestOpen(options, signal) { requests.push({ options, signal }); return new Promise(resolve => { complete = resolve; }); }, destination(body) { return body.h5Url; } };
    f.window.webkit.messageHandlers.openUrl = { postMessage: url => opened.push(url) };
    f.run('bootstrap.js');
    expect(requests.length === 1 && Object.keys(requests[0].options).length === 0, 'Bootstrap retains one Open helper call with standard Query identity and push-token defaults');
    f.tick(5100); f.online(false); f.online(true);
    expect(requests.length === 1 && f.messages.length === 0, 'Loading timers and network events do not alter startup transport');
    complete({ h5Url: 'https://fixture.example.com/welcome', isNewUser: true }); await drain();
    expect(opened.length === 1 && opened[0] === 'https://fixture.example.com/welcome', 'Server destination is forwarded through openUrl unchanged');
    expect(!f.elements.spinner.hidden && f.elements.retry.hidden, 'Bootstrap remains while native prepares the target');
    await f.advance(130); const phase = f.window.YalovyLoading.suspend();
    expect(typeof phase === 'number' && phase >= 0 && phase < 1 && phase > 0, 'Cold startup hands off its actual current gait phase');
    expect(f.elements.spinner.hidden && f.elements.message.hidden && f.frames.size === 0 && f.timers.size === 0, 'Suspend synchronously hides local feedback and stops runner/timers');
    expect(!f.classes.has('transition'), 'Startup suspend preserves its existing artwork mode');
    f.window.dispatchEvent(new Event('pagehide')); await drain();
    expect(requests[0].signal.aborted, 'Startup request lifetime still aborts on departure');
    const target = fixture(); await target.present({ phase, startup: true });
    expect(target.classes.has('startup-handoff') && target.elements['pet-shade'].hidden, 'Startup overlay keeps original launch artwork bright');
    const continued = target.window.YalovyLoading.suspend();
    expect(Math.abs(continued - phase) < .03, 'Transferred gait phase is continuous across containers'); target.dispose();
  }
  {
    const f = fixture({ bridge: false });
    f.window.YalovyAPI = { requestOpen: async () => ({ h5Url: 'https://fixture.example.com/welcome' }), destination: body => body.h5Url };
    f.run('bootstrap.js'); await drain();
    expect(f.elements.spinner.hidden && !f.elements.retry.hidden && /Unable to connect/.test(f.elements.message.textContent), 'Missing app transport retains startup recovery'); f.dispose();
  }
  {
    const f = fixture({ search: '?state=transition' }); f.run('status.js');
    expect(f.classes.has('transition'), 'Status script establishes transparent transition styling synchronously');
    expect(!f.elements.spinner.hidden && f.elements.message.textContent === 'Loading…', 'User-triggered transition immediately shows its bottom runner');
    expect(!f.elements['pet-shade'].hidden, 'Normal transitions dim only the retained outgoing page');
    expect(f.elements.retry.hidden && f.elements.back.hidden && !f.elements.retry.listeners.click, 'Transition mode has no retry/back navigation handlers');
    await f.frame(); await f.frame(); f.tick(5000);
    expect(/Still loading/.test(f.elements.message.textContent), 'A slow transition retains clear feedback');
    f.online(false); expect(/offline/.test(f.elements.message.textContent), 'Transition also presents offline feedback'); f.online(true);
    let presented = false;
    const p = f.window.YalovyLoading.present().then(value => { presented = value; });
    expect(f.elements.message.textContent === 'Loading…' && f.timers.size === 1, 'Reusing overlay replaces old timer and feedback');
    await drain(); expect(!presented, 'Present remains pending before paint');
    await f.frame(); expect(!presented, 'One frame does not release heavy native work');
    await f.frame(); await p; expect(presented, 'Two paint opportunities release native work');
    f.tick(4967); expect(f.elements.message.textContent === 'Loading…', 'Reuse starts a fresh full slow-feedback delay');
    f.tick(1); expect(/Still loading/.test(f.elements.message.textContent), 'Reuse slow feedback occurs after its own five seconds');
    f.dispose(); expect(f.timers.size === 0 && f.frames.size === 0, 'Dispose clears reused overlay work');
  }
  {
    const f = fixture(); await f.present();
    const p = f.window.YalovyLoading.depart('fixture-pull');
    expect(f.timers.size === 0 && f.elements.message.hidden, 'A ready target stops waiting timers and announcements as departure begins');
    f.online(false); f.online(true);
    expect(f.elements.message.hidden, 'Network events cannot announce waiting feedback while pulling a ready page');
    await f.frame(); expect(f.messages.length === 0, 'Departure waits for paint before emitting progress');
    await f.frame(); expect(f.messages.length === 0, 'Departure uses a second paint before moving the real page');
    await f.advance(1000);
    expect(f.messages.some(value => value.progress > 0 && value.progress < 1), 'Pull phase publishes intermediate real-page progress');
    expect(parseFloat(f.elements['pet-shade'].style.width) < 375, 'Scrim shrinks to the old-page region as the next page enters');
    expect(/translate3d\(-/.test(f.elements['pet-mover'].style.transform), 'The forward-facing pet steps backwards while pulling');
    await f.advance(800); expect(await p === true, 'Approved approach/grip/tension/pull/settle sequence completes');
    expect(f.messages[0].progress === 0 && f.messages.at(-1).progress === 1, 'Real page starts fully offscreen and finishes exactly in place');
    expect(f.messages.every((value, i, all) => value.id === 'fixture-pull' && value.action === 'transition' && typeof value.progress === 'number' && Number.isFinite(value.progress) && value.progress >= 0 && value.progress <= 1 && (!i || value.progress >= all[i - 1].progress)), 'Every progress value has the right identity and is numeric, finite, bounded, and monotonic');
    expect(new Set(f.messages.map(value => value.at)).size === f.messages.length, 'At most one transition bridge message is sent each frame');
    expect(f.elements.spinner.hidden && f.elements['pet-shade'].hidden && f.frames.size === 0 && f.timers.size === 0, 'Completion removes pet/tow/scrim and stops all work');
    const count = f.messages.length; await f.advance(1000); expect(f.messages.length === count, 'Completed animation emits no late progress');
    await f.present(); const again = f.window.YalovyLoading.depart('second-pull'); await f.advance(1800);
    expect(await again && f.messages.at(-1).id === 'second-pull', 'The same overlay can pull a second real page without stale state'); f.dispose();
  }
  for (const operation of ['start', 'present', 'fail', 'suspend', 'dispose', 'resize']) {
    const f = fixture(); await f.present();
    const p = f.window.YalovyLoading.depart('cancel-' + operation); await f.advance(400);
    let replacement;
    if (operation === 'resize') f.resize();
    else if (operation === 'present') replacement = f.window.YalovyLoading.present();
    else f.window.YalovyLoading[operation]();
    expect(await p === false, operation + ' cancels active departure with false');
    const count = f.messages.length;
    await f.advance(1800); if (replacement) await replacement;
    expect(f.messages.length === count, operation + ' prevents stale progress after cancellation'); f.dispose();
  }
  {
    const f = fixture(); await f.present();
    const old = f.window.YalovyLoading.depart('old'); await f.frame();
    const next = f.window.YalovyLoading.depart('new');
    expect(await old === false, 'A duplicate depart cancels the pending older request');
    await f.advance(1800); expect(await next && f.messages.every(value => value.id === 'new'), 'Only the newest departure can move the page'); f.dispose();
  }
  {
    const f = fixture(); await f.present();
    const p = f.window.YalovyLoading.depart('visibility'); await f.advance(800);
    const before = f.messages.at(-1).progress, count = f.messages.length;
    f.visible(false); await f.frame(); f.tick(90000);
    expect(f.messages.length === count && f.frames.size === 0, 'Hidden page pauses pet and departure without background frame work');
    f.visible(true); await f.frame();
    expect(f.messages.at(-1).progress === before, 'Returning from background does not jump the page position');
    await f.advance(1100); expect(await p, 'Visible animation continues and completes normally'); f.dispose();
  }
  for (const options of [{ bridge: false }, { throwing: true }, { pet: false }]) {
    const f = fixture(options); await f.present(); const p = f.window.YalovyLoading.depart('unavailable');
    await f.advance(1800);
    expect(await p === false, 'Missing renderer or broken bridge returns false for a native safe reveal'); f.dispose();
  }
  {
    const f = fixture({ reducedMotion: true }); await f.present();
    expect(f.frames.size === 0, 'Reduced-motion runner is fully static');
    expect(await f.window.YalovyLoading.depart('reduced') === true && f.messages.length === 1 && f.messages[0].progress === 1, 'Reduced motion reveals the real page immediately with a single final progress');
    expect(f.elements.spinner.hidden && f.frames.size === 0, 'Reduced-motion completion leaves no running animation'); f.dispose();
    const g = fixture(); await g.present(); const p = g.window.YalovyLoading.depart('changed'); await g.advance(800); g.motion(true);
    expect(await p && g.messages.at(-1).progress === 1 && g.frames.size === 0, 'Enabling reduced motion mid-pull safely completes immediately'); g.dispose();
  }
  {
    const f = fixture(); f.window.YalovyLoading.start();
    expect(await f.window.YalovyLoading.depart('not-transition') === false && f.messages.length === 0, 'Bootstrap/status cannot trigger the native transition protocol');
    await f.present();
    for (const id of ['', null, 12, true, 'x'.repeat(129)]) expect(await f.window.YalovyLoading.depart(id) === false, 'Invalid transition identity is rejected');
    const p = f.window.YalovyLoading.present(); f.resize(); expect(await p === false, 'Resize cancels a pending pre-paint operation');
    await f.present({ phase: NaN }); const phase = f.window.YalovyLoading.suspend();
    expect(Number.isFinite(phase) && phase >= 0 && phase < 1, 'Malformed phase options cannot poison the gait'); f.dispose();
  }
  for (const name of ['bootstrap.html', 'status.html']) {
    const html = read(name);
    expect(html.includes('viewport-fit=cover'), name + ' preserves full-screen safe-area viewport');
    expect(html.indexOf('./pet-runner.js') < html.indexOf('./loading.js') && html.indexOf('./loading.js') < html.indexOf('./' + name.replace('.html', '.js')), name + ' loads the same shared runner before page logic');
    expect(/aria-live="polite"/.test(html) && html.includes('id="pet-runner"'), name + ' retains accessible feedback and the identical pet canvas');
  }
  expect(!read('status.html').includes('class="startup"'), 'In-app loading does not replay launch branding');
  expect(fs.readFileSync(path.join(folder, 'launch-background.png')).equals(fs.readFileSync(path.join(__dirname, '../../Assets.xcassets/LaunchImage.imageset/LaunchImage.png'))), 'Bootstrap still reuses exact original launch artwork');
  expect(/\.status\{[^}]*align-items:flex-end/.test(read('status.css')) && !/\.transition \.status\{[^}]*align-items:center/.test(read('status.css')), 'Startup and every in-app loading mode use the same bottom placement');
  expect(/prefers-reduced-motion:reduce[^}]+animation:none/.test(read('status.css')), 'Reduced-motion CSS has no entrance animation');
  expect(/html\.transition,html\.transition body\{background:transparent\}/.test(read('status.css')), 'Real native page remains visible through the transition WebView');
  expect(!/\bfetch\b|XMLHttpRequest|https?:\/\//.test(read('loading.js') + read('pet-runner.js')), 'Shared animation contains no networking or remote assets');
  expect(!/openai|widgetState|nextpage|completeButton|motionButton/.test(read('loading.js') + read('pet-runner.js')), 'The preview control panel and sample destination are not shipped');
  console.log(`PASS: ${checks} loading/pet transition checks; unified bottom runner, original startup/retry transport, paint ordering, phase handoff, bounded monotonic progress, real-page clipping, cancellation/reuse, visibility and reduced motion. No live APIs used.`);
})().catch(error => { console.error(error); process.exitCode = 1; });
