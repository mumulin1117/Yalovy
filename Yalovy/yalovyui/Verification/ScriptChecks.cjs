const fs = require('node:fs');
const vm = require('node:vm');
const assert = require('node:assert/strict');
const crypto = require('node:crypto').webcrypto;
const path = require('node:path');
const folder = path.join(__dirname, '../RegistrationWelcome/AboutYalo');
const root = path.join(__dirname, '../../..');
const calls = [], inputListeners = {}, windowListeners = {}, traceLogs = [];
let forwarded = new Response('forwarded', { headers: { 'Content-Length': '9' } });
let forwardFailure = null;
let responder = value => Promise.resolve(value.operation === 'request' ? {
  status: 200, body: { momentMemoryNotes: 0, moodGallerySnuggle: 'fixture' }
} : null);
const window = {
  crypto, __YALOVY_CONTEXT__: { appId: '39400055', appVersion: '1.0.0', deviceId: 'fixture-device' },
  location: { hash: '#/login', href: 'file:///private/app/RegistrationWelcome/index.html', search: '' },
  addEventListener(name, listener) { windowListeners[name] = listener; },
  fetch: async () => { if (forwardFailure) throw forwardFailure; return forwarded; },
  webkit: { messageHandlers: { yalovyRegistration: { postMessage(value) { calls.push(value); return responder(value); } } } }
};
vm.runInNewContext(fs.readFileSync(path.join(folder, '../config/face-config.js'), 'utf8'), { window });
vm.runInNewContext(fs.readFileSync(path.join(folder, 'yalovy-api.js'), 'utf8'), {
  window, crypto, URLSearchParams, TextEncoder, Blob, Uint8Array, btoa, URL
});
const nativeSource = fs.readFileSync(path.join(folder, 'yalovy-native.js'), 'utf8');
vm.runInNewContext(nativeSource, {
  window, document: { documentElement: {}, addEventListener(name, listener) { inputListeners[name] = listener; } },
  MutationObserver: class { observe() {} }, Headers, Response, FormData, Blob, DOMException, Uint8Array, btoa, URL,
  console: { log(...args) { traceLogs.push(args); } }
});
const originalCore = fs.readFileSync(path.join(root, 'yalovy-content/yalovycheukids/yalovy-pet-journal-core.js'), 'utf8');
function originalAction(name) {
  const marker = name + '(){';
  const start = originalCore.indexOf(marker);
  assert.ok(start >= 0, 'Original store action exists: ' + name);
  const bodyStart = start + marker.length - 1;
  let depth = 0, quote = '';
  for (let index = bodyStart; index < originalCore.length; index++) {
    const character = originalCore[index];
    if (quote) {
      if (character === '\\') index++;
      else if (character === quote) quote = '';
    } else if (['"', "'", '`'].includes(character)) quote = character;
    else if (character === '{') depth++;
    else if (character === '}' && --depth === 0) {
      return new Function('Sh', 'd', 'u', 'return function()' + originalCore.slice(bodyStart, index + 1))(
        value => String(value).trim().toLowerCase(), Object.assign, Object.assign
      );
    }
  }
  throw new Error('Unable to extract original store action: ' + name);
}
function originalSplashMounted() {
  const marker = 'return gs(()=>{var e;if(n.prepare_app_data()';
  const start = originalCore.indexOf(marker);
  const end = originalCore.indexOf('}),(e,t)=>', start);
  assert.ok(start >= 0 && end > start, 'Use the original A splash mounted callback.');
  return new Function('n', 'a', 's', 'setTimeout', originalCore.slice(start + 'return gs(()=>{'.length, end));
}
const accountStorage = new Map();
function makeStore() {
  const amy = {
    account_id: 'account_demo_amy', email: 'amy@pet.com', password: 'legacy-fixture-password', user_id: 'user_amy',
    user_profile: { user_id: 'user_amy', display_name: 'Fixture Owner', token_total: 760 }
  };
  const businessKeys = ['pet_post_list', 'pet_profile_list', 'transaction_list', 'pet_post_like_list', 'pet_post_save_list', 'user_follow_list', 'block_list', 'report_list', 'conversation_room_list', 'conversation_message_list'];
  const store = {
    auth_account_list: [amy], user_list: [structuredClone(amy.user_profile)], deleted_account_email_list: [],
    auth_state: { is_logged_in: false }, launch_state: { has_completed_first_splash: false },
    current_user: {}, login_form: {}, signup_form: {},
    save_state() {}, sign_in() { throw new Error('Legacy password login must not run.'); },
    $onAction(callback) { this.observer = callback; }
  };
  for (const name of ['complete_first_splash', 'get_startup_entry_url']) store[name] = originalAction(name);
  store.set_auth_page = page => { store.auth_state.auth_page = page; store.save_state(); };
  store.prepare_app_data = () => true;
  for (const key of businessKeys) store[key] = [{ fixture: key }];
  for (const name of ['sign_out', 'delete_current_account']) {
    const action = originalAction(name);
    store[name] = function() {
      let after;
      this.observer({ name, after(callback) { after = callback; } });
      const result = action.call(this);
      after(result);
      return result;
    };
  }
  return { store, businessKeys };
}
function attach(store, storage = accountStorage, presentation, failRoute = false, options = {}) {
  const events = [], listeners = {}, guards = [];
  const journalWindow = {
    crypto, location: { hash: '#/pages/login/index' },
    addEventListener(name, listener) { listeners[name] = listener; },
    localStorage: { getItem(key) { return storage.get(key) || null; }, setItem(key, value) { storage.set(key, value); }, removeItem(key) { storage.delete(key); } },
    webkit: { messageHandlers: { yalovyJournalSession: { postMessage(value) { events.push(value.event); } } } }
  };
  if (options.requestAnimationFrame) journalWindow.requestAnimationFrame = options.requestAnimationFrame;
  if (presentation !== undefined) journalWindow.__YALOVY_PRESENTATION__ = presentation;
  const navigation = [];
  const router = {
    beforeEach(guard) { guards.push(guard); },
    async replace(route) {
      navigation.push(route);
      if (failRoute) throw new Error('fixture route failed');
      if (options.navigationReady) await options.navigationReady;
      for (const guard of guards) if (guard({ path: route }) === false) return;
      journalWindow.location.hash = '#' + route;
      if (this.currentRoute && !options.staleRoute) this.currentRoute.value.path = route;
    }
  };
  if (options.routerReady) router.isReady = () => options.routerReady;
  if (options.currentRoute) router.currentRoute = { value: { path: options.currentRoute } };
  const app = { config: { globalProperties: {
    $pinia: { _s: new Map([['common-template', store]]) }, $router: router
  } } };
  vm.runInNewContext(fs.readFileSync(path.join(folder, 'yalovy-journal-session.js'), 'utf8'), {
    window: journalWindow, document: { getElementById(id) { return id === 'app' ? { __vue_app__: app } : null; } },
    setTimeout, requestAnimationFrame: options.requestAnimationFrame
  });
  return { session: journalWindow.__YalovyPetJournalSession, events, journalWindow, listeners, guards, navigation, router };
}
(async () => {
  const suppliedIndex = fs.readFileSync(path.join(root, 'dist 2/index.html'), 'utf8');
  const bundledIndex = fs.readFileSync(path.join(folder, '../index.html'), 'utf8');
  const originalLoginBranch = 'if(t.isNewUser){Cl.newUserPrompt=!0;return}';
  assert.equal(suppliedIndex.split(originalLoginBranch).length, 2);
  assert.equal(bundledIndex.includes(originalLoginBranch), false, 'Login follows the returned H5 instead of branching on isNewUser.');
  const openRetryBranch = 'if(e===Pc().openPath)return window.YalovyAPI.requestOpen(t,n);';
  assert.equal(bundledIndex.split(openRetryBranch).length, 2, 'Compiled Open delegates before its old total timeout.');
  const restoredIndex = bundledIndex.replace(openRetryBranch, '').replace('    <script src="./AboutYalo/yalovy-api.js"></script>\n', '').replace('    <script src="./AboutYalo/yalovy-native.js"></script>\n', '').replace('Ol={h5Url:t.h5Url}', originalLoginBranch + 'Ol={h5Url:t.h5Url}');
  assert.equal(restoredIndex, suppliedIndex, 'Supplied markup/styles/elements remain unchanged; only transport scripts, Open retry delegation and login branch differ.');
  assert.doesNotMatch(nativeSource, /chooseSample|addSampleHint|yalovy-sample-note|\bdemo\b/);
  const config = window.YalovyAPI.config;
  const apiURL = name => config.baseUrl + config.paths[name];
  const wire = (body = {}) => ({ momentMemoryNotes: 0, moodGallerySnuggle: 'fixture', ...body });
  const requestOnly = () => calls.filter(value => value.operation === 'request').at(-1);
  const handoffOnly = () => calls.filter(value => value.operation === 'handoff').at(-1);
  const jsonBody = value => JSON.parse(Buffer.from(value.body, 'base64').toString());
  const response = await window.fetch(apiURL('open'), { method: 'POST', body: JSON.stringify({ email: 'fixture@example.com' }) });
  assert.equal((await response.json()).code, 0);
  assert.equal(requestOnly().route, 'open');
  assert.deepEqual(jsonBody(requestOnly()), { treatWalkOwner: 'fixture@example.com' });
  assert.equal('payload' in requestOnly(), false, 'Native transport no longer builds protocol payloads.');
  assert.equal('identity' in requestOnly(), false, 'Intermediate API requests do not send presentation identity.');
  assert.equal('demo' in requestOnly(), false);
  responder = value => Promise.resolve(value.operation === 'request' ? {
    status: 200, body: wire({ smileFurryMemory: 'https://fixture.example.com/rules' })
  } : null);
  await window.fetch(apiURL('open'), { method: 'POST', body: JSON.stringify({ email: ' AMY@PET.COM ', password: 'fixture-only' }) });
  assert.equal(requestOnly().route, 'open', 'Amy uses the same actual API transport.');
  assert.equal('password' in jsonBody(requestOnly()), false, 'Open does not send a password.');
  assert.equal(handoffOnly().id, requestOnly().id, 'Handoff belongs to the completed request.');
  assert.deepEqual(Object.keys(handoffOnly().identity), ['email']);
  assert.equal(handoffOnly().identity.email, 'amy@pet.com');
  window.location.hash = '#/register/account';
  inputListeners.input({ target: { type: 'email', tagName: 'INPUT', value: 'register-fixture@example.com' } });
  window.location.hash = '#/register/nickname';
  inputListeners.input({ target: { type: 'text', tagName: 'INPUT', value: 'Fixture Pet Keeper' } });
  inputListeners.input({ target: { type: 'password', tagName: 'INPUT', value: 'must-not-be-retained' } });
  responder = value => Promise.resolve(value.operation === 'request' ? {
    status: 200, body: value.route === 'session'
      ? wire({ circleCornerFurry: 'fixture-id', naptimeTailMood: 'ACTION_REQUIRED' })
      : wire({ smileFurryMemory: 'https://fixture.example.com/rules' })
  } : null);
  await window.fetch(apiURL('session'), { method: 'POST', body: JSON.stringify({ consent: true }) });
  await window.fetch(apiURL('decline'), { method: 'POST', body: JSON.stringify({ reason: 'PRIVACY_CONCERN' }) });
  assert.equal(jsonBody(requestOnly()).circleCornerFurry, 'fixture-id', 'H5 carries the consent session into Decline.');
  assert.equal(handoffOnly().identity.email, 'register-fixture@example.com');
  assert.equal(handoffOnly().identity.nickname, 'Fixture Pet Keeper');
  assert.equal(JSON.stringify(handoffOnly().identity).includes('must-not-be-retained'), false);
  await window.fetch(apiURL('open'), { method: 'POST', body: JSON.stringify({ email: 'next-fixture@example.com' }) });
  assert.deepEqual(Object.keys(handoffOnly().identity), ['email'], 'Changing account clears the previous nickname.');
  window.location.hash = '#/';
  windowListeners.hashchange();
  await window.fetch(apiURL('open'), { method: 'POST', body: '{}' });
  assert.deepEqual(Object.keys(handoffOnly().identity), [], 'Returning to the registration home clears display identity.');
  const form = new FormData();
  form.append('files', new Blob(['fixture-image'], { type: 'image/jpeg' }), 'fixture.jpg');
  await window.fetch(apiURL('image'), { method: 'POST', headers: { reportId: 'fixture-id' }, body: form });
  assert.equal(requestOnly().reportID, 'fixture-id');
  assert.match(requestOnly().contentType, /^multipart\/form-data; boundary=Yalovy-/);
  const multipart = Buffer.from(requestOnly().body, 'base64').toString();
  assert.match(multipart, /name="cuddleRoutineDiscover"/);
  assert.match(multipart, /image\/jpeg/);
  assert.match(multipart, /fixture-image/);
  assert.equal('files' in requestOnly(), false, 'H5 sends complete multipart bytes.');
  responder = value => Promise.resolve(value.operation === 'request' ? {
    status: 503, body: { momentMemoryNotes: 503, moodGallerySnuggle: 'Retry' }
  } : null);
  const handoffsBeforeFailure = calls.filter(value => value.operation === 'handoff').length;
  const unavailable = await window.fetch(apiURL('open'), { method: 'POST', body: '{}' });
  assert.equal(unavailable.status, 503);
  assert.equal((await unavailable.json()).code, 503);
  assert.equal(calls.filter(value => value.operation === 'handoff').length, handoffsBeforeFailure);
  const before = calls.length;
  const privateURL = 'https://fixture-key:fixture-secret@models.example.com/private-session/sensitive-path?access_token=private-query';
  const uninspectedBody = { method: 'POST', headers: { Authorization: 'private-header' }, get body() { throw new Error('SDK request body must not be read.'); } };
  forwarded.clone = () => { throw new Error('SDK response must not be cloned.'); };
  const returned = await window.fetch(privateURL, uninspectedBody);
  assert.equal(returned, forwarded, 'SDK response object and readable body are preserved.');
  assert.equal(await returned.text(), 'forwarded');
  const traces = calls.slice(before);
  assert.deepEqual(traces.map(value => value.event), ['request', 'response']);
  assert.equal(traces[0].url, 'https://models.example.com/_redacted_');
  assert.equal(traces[1].status, 200);
  assert.equal(traces[1].bytes, 9);
  assert.equal(JSON.stringify(traceLogs).includes('private-'), false);
  assert.equal(JSON.stringify(traceLogs).includes('fixture-secret'), false);
  forwarded = new Response('local');
  await window.fetch('./assets/model.wasm');
  assert.equal(calls.at(-1).url, 'file:///resource');
  forwardFailure = new Error('private-error-payload');
  await assert.rejects(window.fetch(privateURL), forwardFailure);
  assert.equal(calls.at(-1).event, 'failure');
  assert.equal(JSON.stringify(traceLogs).includes('private-error-payload'), false);
  forwardFailure = null;
  const afterTrace = calls.length;
  const aborted = new AbortController(); aborted.abort();
  await assert.rejects(window.fetch(apiURL('result'), { method: 'POST', signal: aborted.signal }), { name: 'AbortError' });
  assert.equal(calls.length, afterTrace);
  await assert.rejects(window.fetch(apiURL('open'), { method: 'GET' }));
  responder = value => value.operation === 'cancel' ? Promise.resolve(null) : new Promise(() => {});
  const active = new AbortController();
  const waiting = window.fetch(apiURL('open'), { method: 'POST', signal: active.signal, body: '{}' });
  await new Promise(resolve => setImmediate(resolve));
  assert.equal(calls.at(-1).operation, 'request');
  active.abort();
  await assert.rejects(waiting, { name: 'AbortError' });
  assert.equal(calls.at(-1).operation, 'cancel');

  // Startup runs Open once, forwards the server URL and never branches on new-user state.
  const bootstrap = fs.readFileSync(path.join(folder, 'bootstrap.js'), 'utf8');
  const statusSource = fs.readFileSync(path.join(folder, 'status.js'), 'utf8');
  assert.doesNotMatch(bootstrap, /isNewUser/);
  function elements(ids) {
    return Object.fromEntries(ids.map(id => [id, { hidden: false, listeners: {}, addEventListener(name, listener) { this.listeners[name] = listener; } }]));
  }
  const loadingSource = fs.readFileSync(path.join(folder, 'loading.js'), 'utf8');
  function loadingContext(pageWindow, pageElements) {
    let clock = 0, nextID = 1;
    const timers = new Map();
    pageWindow.addEventListener = () => {};
    pageWindow.removeEventListener = () => {};
    const context = vm.createContext({ window: pageWindow, URLSearchParams, AbortController,
      document: { documentElement: { classList: { toggle() {} } }, getElementById(id) { return pageElements[id]; } },
      setTimeout(fn, delay) { const id = nextID++; timers.set(id, { fn, at: clock + delay }); return id; },
      clearTimeout(id) { timers.delete(id); }
    });
    vm.runInContext(loadingSource, context);
    return { context, tick(milliseconds) {
      clock += milliseconds;
      for (const [id, timer] of [...timers]) if (timer.at <= clock) { timers.delete(id); timer.fn(); }
    } };
  }
  const bootstrapElements = elements(['spinner', 'message', 'retry']);
  const startupCalls = [], openedURLs = [];
  let startupFails = false;
  const startupLoading = loadingContext({ YalovyAPI: { ...window.YalovyAPI, async requestOpen(options, signal) {
      assert.equal(signal.aborted, false);
      startupCalls.push({ url: apiURL('open'), options });
      if (startupFails) throw new Error('fixture');
      return { code: 0, message: 'ok', isNewUser: true, h5Url: 'https://fixture.example.com/start' };
    } }, webkit: { messageHandlers: { openUrl: { postMessage(url) { openedURLs.push(url); } } } } }, bootstrapElements);
  vm.runInContext(bootstrap, startupLoading.context);
  await new Promise(resolve => setImmediate(resolve));
  assert.equal(startupCalls.length, 1);
  assert.equal(startupCalls[0].url, apiURL('open'));
  assert.equal(startupCalls[0].options.body, '{}');
  assert.deepEqual(openedURLs, ['https://fixture.example.com/start']);
  startupFails = true;
  await bootstrapElements.retry.listeners.click();
  assert.equal(bootstrapElements.spinner.hidden, true);
  assert.equal(bootstrapElements.retry.hidden, false);
  startupFails = false;
  await bootstrapElements.retry.listeners.click();
  assert.equal(startupCalls.length, 3);
  assert.equal(bootstrapElements.retry.hidden, true);
  const statusElements = elements(['spinner', 'message', 'retry', 'back']);
  const pageActions = [];
  const errorLoading = loadingContext({ location: { search: '?state=error' },
    webkit: { messageHandlers: { yalovyPage: { postMessage(value) { pageActions.push(value.action); } } } } }, statusElements);
  vm.runInContext(statusSource, errorLoading.context);
  assert.equal(statusElements.spinner.hidden, true);
  assert.equal(statusElements.retry.hidden, false);
  statusElements.retry.listeners.click(); statusElements.back.listeners.click();
  assert.deepEqual(pageActions, ['retry', 'back']);
  assert.doesNotMatch(fs.readFileSync(path.join(folder, 'status.html'), 'utf8'), /yalovy-api|yalovy-native/);

  const loadingElements = elements(['spinner', 'message', 'retry', 'back']);
  const statusLoading = loadingContext({ location: { search: '?state=loading' } }, loadingElements);
  vm.runInContext(statusSource, statusLoading.context);
  assert.equal(loadingElements.spinner.hidden, true, 'Fast transitions do not flash a loading indicator.');
  statusLoading.tick(250);
  assert.equal(loadingElements.spinner.hidden, false);
  assert.equal(loadingElements.message.hidden, false);
  assert.equal(loadingElements.message.textContent, 'Loading…');
  for (const id of ['retry', 'back']) assert.equal(loadingElements[id].hidden, true);

  // One-shot injected identity enters A entirely inside H5, without a native enter callback.
  const autoFixture = makeStore();
  const autoBefore = JSON.stringify(Object.fromEntries(autoFixture.businessKeys.map(key => [key, autoFixture.store[key]])));
  const autoProfile = JSON.stringify(autoFixture.store.auth_account_list[0].user_profile);
  const automatic = attach(autoFixture.store, new Map(), { email: 'amy@pet.com' });
  assert.equal('__YALOVY_PRESENTATION__' in automatic.journalWindow, false);
  await new Promise(resolve => setImmediate(resolve));
  assert.deepEqual(automatic.events, ['entered']);
  assert.equal(automatic.journalWindow.location.hash, '#/pages/home/index');
  assert.equal(autoFixture.store.auth_account_list.length, 1, 'Automatic Amy handoff does not recreate her account.');
  assert.equal(JSON.stringify(autoFixture.store.auth_account_list[0].user_profile), autoProfile);
  assert.equal(JSON.stringify(Object.fromEntries(autoFixture.businessKeys.map(key => [key, autoFixture.store[key]]))), autoBefore);
  assert.equal(autoFixture.store.current_user.token_total, 760);
  autoFixture.store.sign_out();
  assert.deepEqual(automatic.events, ['entered', 'logout']);
  const autoFailure = attach(makeStore().store, new Map(), { email: 'amy@pet.com' }, true);
  await new Promise(resolve => setImmediate(resolve));
  assert.deepEqual(autoFailure.events, ['failed']);
  assert.equal('__YALOVY_PRESENTATION__' in autoFailure.journalWindow, false);

  // A first-install splash can already have queued its original 900 ms redirect
  // before the server-selected rules acknowledgement hands the user into A.
  const splashFixture = makeStore();
  const splashBefore = JSON.stringify(Object.fromEntries(splashFixture.businessKeys.map(key => [key, splashFixture.store[key]])));
  const splashProfile = JSON.stringify(splashFixture.store.auth_account_list[0].user_profile);
  const splashTimers = [];
  let splashSession;
  originalSplashMounted()(splashFixture.store, { value: true },
    (route = splashFixture.store.get_startup_entry_url()) => splashSession.router.replace(route),
    (callback, delay) => splashTimers.push({ callback, delay }));
  assert.deepEqual(splashTimers.map(timer => timer.delay), [900], 'Exercise the actual original first-splash timer.');
  splashSession = attach(splashFixture.store, new Map(), { email: 'amy@pet.com' }, false,
    { currentRoute: '/pages/splash/index' });
  await new Promise(resolve => setImmediate(resolve));
  assert.deepEqual(splashSession.events, ['entered']);
  for (const timer of splashTimers) timer.callback();
  await new Promise(resolve => setImmediate(resolve));
  assert.deepEqual(splashSession.events, ['entered'], 'A stale splash redirect is not a user logout.');
  assert.equal(splashSession.journalWindow.location.hash, '#/pages/home/index');
  assert.equal(splashSession.router.currentRoute.value.path, '/pages/home/index');
  assert.equal(splashFixture.store.auth_state.is_logged_in, true);
  assert.equal(splashFixture.store.current_user.user_id, 'user_amy');
  assert.equal(splashFixture.store.current_user.token_total, 760);
  assert.equal(JSON.stringify(splashFixture.store.auth_account_list[0].user_profile), splashProfile);
  assert.equal(JSON.stringify(Object.fromEntries(splashFixture.businessKeys.map(key => [key, splashFixture.store[key]]))), splashBefore);
  splashFixture.store.sign_out();
  splashFixture.store.sign_out();
  assert.deepEqual(splashSession.events, ['entered', 'logout'], 'An explicit original sign-out still exits exactly once.');

  // Do not reveal the original view while its initial router or home navigation
  // is still pending, even if the account state has already been prepared.
  let finishRouter;
  const routerReady = new Promise(resolve => { finishRouter = resolve; });
  const pendingRouter = attach(makeStore().store, new Map(), { email: 'amy@pet.com' }, false,
    { routerReady, currentRoute: '/pages/splash/index' });
  await new Promise(resolve => setImmediate(resolve));
  assert.deepEqual(pendingRouter.events, [], 'router.isReady must resolve before entered.');
  assert.deepEqual(pendingRouter.navigation, [], 'Do not race the original initial navigation.');
  finishRouter();
  await new Promise(resolve => setImmediate(resolve));
  assert.deepEqual(pendingRouter.events, ['entered']);
  assert.equal(pendingRouter.router.currentRoute.value.path, '/pages/home/index');

  let finishHome;
  const navigationReady = new Promise(resolve => { finishHome = resolve; });
  const pendingHome = attach(makeStore().store, new Map(), { email: 'amy@pet.com' }, false,
    { navigationReady, currentRoute: '/pages/splash/index' });
  await new Promise(resolve => setImmediate(resolve));
  assert.deepEqual(pendingHome.events, [], 'A pending home replace must not send entered.');
  assert.equal(pendingHome.guards[0]({ path: '/pages/login/index' }), false,
    'Block stale auth navigation while the handoff is still being committed.');
  finishHome();
  await new Promise(resolve => setImmediate(resolve));
  assert.deepEqual(pendingHome.events, ['entered']);
  assert.equal(pendingHome.router.currentRoute.value.path, '/pages/home/index');

  const staleHome = attach(makeStore().store, new Map(), { email: 'amy@pet.com' }, false,
    { currentRoute: '/pages/splash/index', staleRoute: true });
  await new Promise(resolve => setImmediate(resolve));
  assert.equal(staleHome.events.includes('entered'), false, 'A resolved replace without the real home route is not entry.');
  assert.deepEqual(staleHome.events, ['failed']);

  const renderFrames = [];
  const pendingRender = attach(makeStore().store, new Map(), { email: 'amy@pet.com' }, false,
    { currentRoute: '/pages/splash/index', requestAnimationFrame: callback => renderFrames.push(callback) });
  await new Promise(resolve => setImmediate(resolve));
  assert.deepEqual(pendingRender.events, [], 'Keep the cover until home has had a chance to render.');
  assert.equal(renderFrames.length, 1);
  renderFrames.shift()();
  await new Promise(resolve => setImmediate(resolve));
  assert.deepEqual(pendingRender.events, [], 'One animation frame does not complete the handoff.');
  assert.equal(renderFrames.length, 1);
  renderFrames.shift()();
  await new Promise(resolve => setImmediate(resolve));
  assert.deepEqual(pendingRender.events, ['entered']);

  // Hide the retired auth routes before navigation can render a frame.
  const guardedFixture = makeStore();
  const guarded = attach(guardedFixture.store, new Map());
  assert.equal(guarded.guards.length, 1);
  assert.equal(guarded.guards[0]({ path: '/pages/login/index' }), true, 'Guard permits startup navigation before handoff.');
  assert.equal(await guarded.session.enter({ email: 'amy@pet.com' }), true);
  assert.equal(guarded.journalWindow.location.hash, '#/pages/home/index', 'Entering home is not blocked.');
  assert.equal(guarded.guards[0]({ path: '/pages/profile/index' }), true);
  assert.equal(guarded.guards[0]({ path: '/pages/edit-profile/index' }), true);
  assert.deepEqual(guarded.events, ['ready']);
  for (const route of ['login', 'signup', 'forgot', 'forgot-password', 'splash']) {
    assert.equal(guarded.guards[0]({ path: '/pages/' + route + '/index' }), false);
  }
  assert.deepEqual(guarded.events, ['ready'], 'Retired startup routes cannot impersonate explicit sign-out.');
  guarded.journalWindow.location.hash = '#/pages/login/index';
  guarded.listeners.hashchange();
  await new Promise(resolve => setImmediate(resolve));
  assert.equal(guarded.journalWindow.location.hash, '#/pages/home/index', 'Hash fallback restores home.');
  assert.deepEqual(guarded.events, ['ready'], 'Hash fallback does not sign out the current account.');

  // Rules can arrive from an already-verified device before any local identity exists.
  const neutralFixture = makeStore();
  const neutralOriginalProfile = JSON.stringify(neutralFixture.store.auth_account_list[0].user_profile);
  const neutralStorage = new Map();
  const neutral = attach(neutralFixture.store, neutralStorage);
  assert.equal(await neutral.session.enter(null), true);
  assert.equal(neutralFixture.store.current_user.display_name, 'Pet Keeper');
  assert.equal(neutralFixture.store.current_user.token_total, 0);
  assert.notEqual(neutralFixture.store.current_user.user_id, 'user_amy');
  const neutralAccount = neutralFixture.store.auth_account_list.at(-1);
  assert.equal(neutralAccount.email, '');
  assert.equal('password' in neutralAccount, false);
  assert.equal(JSON.stringify(neutralFixture.store.auth_account_list[0].user_profile), neutralOriginalProfile);
  assert.equal(neutralFixture.store.delete_current_account(), true, 'Original account deletion supports a neutral display profile.');
  assert.deepEqual(neutral.events, ['ready', 'logout']);
  assert.equal(neutralStorage.size, 0);

  const { store, businessKeys } = makeStore();
  const originalBusiness = JSON.stringify(Object.fromEntries(businessKeys.map(key => [key, store[key]])));
  const originalProfile = JSON.stringify(store.auth_account_list[0].user_profile);
  const originalUsers = JSON.stringify(store.user_list);
  const originalAccountCount = store.auth_account_list.length;
  const first = attach(store);
  assert.deepEqual(first.events, ['ready']);
  assert.equal(await first.session.enter({ email: ' AMY@PET.COM ', nickname: 'Must not replace Amy' }), true);
  assert.equal(first.journalWindow.location.hash, '#/pages/home/index');
  assert.equal(store.current_user.token_total, 760);
  assert.equal(JSON.stringify(store.auth_account_list[0].user_profile), originalProfile);
  assert.equal(JSON.stringify(store.user_list), originalUsers);
  assert.equal(store.auth_account_list.length, originalAccountCount);
  assert.equal(JSON.stringify(Object.fromEntries(businessKeys.map(key => [key, store[key]]))), originalBusiness);
  assert.equal(store.login_form.password, '');
  assert.deepEqual(Object.keys(JSON.parse([...accountStorage.values()][0])), ['accountID']);
  // A new WebView can restore an acknowledged server session using the local display identity.
  store.auth_state.is_logged_in = false; store.current_user = {};
  const restored = attach(store);
  assert.equal(await restored.session.enter({}), true);
  const deletionAttempt = originalAction('delete_current_account').call({ ...store, auth_state: { is_logged_in: false } });
  assert.equal(deletionAttempt, false);
  store.observer({ name: 'delete_current_account', after(callback) { callback(false); } });
  assert.deepEqual(restored.events, ['ready'], 'Failed account deletion does not log out.');
  store.sign_out();
  assert.deepEqual(restored.events, ['ready', 'logout']);
  assert.equal(accountStorage.size, 0);
  const postLogout = attach(store);
  assert.equal(await postLogout.session.enter({}), true);
  assert.notEqual(store.current_user.user_id, 'user_amy', 'Logout must not restore Amy without identity.');
  const neutralID = store.current_user.user_id;
  assert.equal(store.current_user.display_name, 'Pet Keeper');
  assert.equal(store.delete_current_account(), true);
  store.user_list = store.user_list.filter(value => value.user_id !== neutralID);
  assert.equal(JSON.stringify(Object.fromEntries(businessKeys.map(key => [key, store[key]]))), originalBusiness);
  assert.equal(await attach(store).session.enter({ email: 'new-fixture@example.com', nickname: 'New Keeper', birthday: '2000-01-01' }), true);
  const added = store.auth_account_list.find(value => value.email === 'new-fixture@example.com');
  assert.equal(added.user_profile.display_name, 'New Keeper');
  assert.equal(added.user_profile.token_total, 120);
  assert.equal('password' in added, false, 'The local display record never stores an H5 password.');
  assert.equal(store.auth_account_list.length, originalAccountCount + 1);
  assert.equal(store.user_list.length, JSON.parse(originalUsers).length + 1);
  assert.equal(JSON.stringify(Object.fromEntries(businessKeys.map(key => [key, store[key]]))), originalBusiness);
  const deletedSession = attach(store);
  assert.equal(await deletedSession.session.enter({}), true);
  assert.equal(store.delete_current_account(), true, 'Original deletion action remains available for the current profile.');
  assert.deepEqual(deletedSession.events, ['ready', 'logout']);
  assert.equal(accountStorage.size, 0);
  assert.equal(await attach(store).session.enter({ email: 'new-fixture@example.com' }), true, 'An acknowledged rules page can enter with a neutral display profile.');
  assert.equal(store.auth_account_list.some(value => value.email === 'new-fixture@example.com'), false, 'Deleted profiles cannot silently be recreated.');
  assert.equal(store.current_user.display_name, 'Pet Keeper');
  assert.notEqual(store.current_user.user_id, added.user_id);
  assert.equal(JSON.stringify(store.auth_account_list[0].user_profile), originalProfile);
  assert.equal(JSON.stringify(Object.fromEntries(businessKeys.map(key => [key, store[key]]))), originalBusiness);
  console.log('PASS: unchanged welcome markup/styles, startup Open/retry, shared H5 status actions, H5 protocol bytes/raw decode, request-bound identity handoff/account reset, SDK metadata-only logs, multipart/cancellation, original splash timer/router readiness/home render handoff, automatic A entry/failure/logout, unchanged Amy/business data, original deletion actions and retired-auth route guard. No live APIs used.');
})().catch(error => { console.error(error.stack); process.exitCode = 1; });
