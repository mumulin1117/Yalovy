/* Shared presentation only. Existing page owners still manage requests and destinations. */
(() => {
  'use strict';
  const spinner = document.getElementById('spinner');
  const message = document.getElementById('message');
  const retry = document.getElementById('retry');
  const back = document.getElementById('back');
  const dog = document.getElementById('pet-runner');
  const mover = document.getElementById('pet-mover');
  const leaner = document.getElementById('pet-lean');
  const tow = document.getElementById('pet-tow');
  const shade = document.getElementById('pet-shade');
  const root = document.documentElement;
  const reduced = window.matchMedia ? window.matchMedia('(prefers-reduced-motion: reduce)') : { matches: true };
  const pen = tow && tow.getContext('2d', { alpha: true });
  let dogPhase = 0;
  const runner = dog && window.makePetRunner ? window.makePetRunner(dog, {
    paused: true, accent: '#c7f53d', onFrame(frame) { dogPhase = frame.phase; }
  }) : null;
  let state = 'idle', slow = false, disposed = false, startup = false, departing = false;
  let indicatorTimer, slowTimer, failureMessage = '', revision = 0, departure = null, layout;
  const paints = new Set();
  const offline = () => window.navigator && window.navigator.onLine === false;
  const clamp = value => Math.max(0, Math.min(1, value));
  const smooth = value => { value = clamp(value); return value * value * (3 - 2 * value); };
  function clearTimers() { clearTimeout(indicatorTimer); clearTimeout(slowTimer); }
  function clearTow() {
    if (!pen || !tow) return;
    pen.setTransform(1, 0, 0, 1, 0, 0);
    pen.clearRect(0, 0, tow.width, tow.height);
  }
  function resetVisual() {
    root.classList.toggle('pulling', false);
    if (mover) mover.style.transform = 'translate3d(0,0,0)';
    if (leaner) leaner.style.transform = 'rotate(0deg)';
    if (shade) { shade.style.width = '100%'; shade.hidden = state !== 'transition' || startup; }
    clearTow();
    if (runner) { runner.setDirection(1); runner.setSpeed(1); }
  }
  function cancelWork() {
    revision++; departing = false;
    for (const paint of [...paints]) paint.cancel();
    if (departure) {
      const old = departure; departure = null;
      window.cancelAnimationFrame(old.request);
      old.resolve(false);
    }
    resetVisual();
  }
  function paintTwice(token) {
    return new Promise(resolve => {
      let request = 0, count = 0;
      const wait = { cancel() { window.cancelAnimationFrame(request); paints.delete(wait); resolve(false); } };
      paints.add(wait);
      function frame() {
        if (disposed || revision !== token) { wait.cancel(); return; }
        if (++count === 2) { paints.delete(wait); resolve(true); }
        else request = window.requestAnimationFrame(frame);
      }
      request = window.requestAnimationFrame(frame);
    });
  }
  function renderMessage() {
    const text = offline() ? 'You’re offline. Check your connection.' :
      state === 'error' ? failureMessage : slow ?
        (state === 'transition' ? 'Still loading… Thanks for your patience.' : 'Still connecting… Thanks for your patience.') :
        state === 'transition' || (state === 'loading' && !spinner.hidden) ? 'Loading…' : '';
    message.textContent = text;
    message.hidden = !text || departing || state === 'suspended' || state === 'done';
  }
  function showDog(visible) {
    spinner.hidden = !visible;
    if (runner) runner.setPaused(!visible);
  }
  function begin(transition, options = {}) {
    if (disposed) return;
    cancelWork(); clearTimers();
    state = transition ? 'transition' : 'loading'; slow = false;
    startup = transition && options.startup === true;
    root.classList.toggle('transition', transition);
    root.classList.toggle('startup-handoff', startup);
    if (runner && typeof options.phase === 'number' && Number.isFinite(options.phase)) runner.setPhase(options.phase);
    resetVisual(); showDog(transition);
    retry.hidden = true; if (back) back.hidden = true;
    renderMessage();
    if (!transition) indicatorTimer = setTimeout(() => {
      if (!disposed && state === 'loading') { showDog(true); renderMessage(); }
    }, 250);
    slowTimer = setTimeout(() => {
      if (disposed || (state !== 'loading' && state !== 'transition')) return;
      slow = true; renderMessage();
    }, 5000);
  }
  function start() { begin(false); }
  async function present(options = {}) {
    if (disposed) return false;
    begin(true, options || {});
    return paintTwice(revision);
  }
  function suspend() {
    if (disposed) return dogPhase;
    cancelWork(); clearTimers(); state = 'suspended'; showDog(false);
    message.hidden = true; retry.hidden = true; if (back) back.hidden = true;
    if (shade) shade.hidden = true;
    return dogPhase;
  }
  function measure() {
    const rect = dog.getBoundingClientRect();
    const width = window.innerWidth, height = window.innerHeight;
    const dpr = Math.min(window.devicePixelRatio || 1, 3);
    layout = { width, height, left: rect.left, top: rect.top, dogWidth: rect.width, dogHeight: rect.height, dpr };
    tow.width = Math.max(1, Math.round(width * dpr)); tow.height = Math.max(1, Math.round(height * dpr));
    layout.handleY = mouth(0).y;
  }
  // Same mouth anchor as the approved artwork, including head bounce and rotation.
  function mouth(lean) {
    const a = dogPhase * Math.PI * 2, flight = Math.pow(Math.max(0, Math.sin(a - .2)), 1.4);
    const bob = -6.8 * flight + 1.5 * Math.sin(2 * a + .4), theta = Math.sin(a - .65) * .045;
    const x = 157 + 46 * Math.cos(theta) - 9.1 * Math.sin(theta);
    const y = 75 + bob + 46 * Math.sin(theta) + 9.1 * Math.cos(theta);
    const scale = Math.min(layout.dogWidth / 240, layout.dogHeight / 150);
    const dx = (layout.dogWidth - 240 * scale) / 2 + x * scale - layout.dogWidth / 2;
    const dy = (layout.dogHeight - 150 * scale) / 2 + y * scale - layout.dogHeight;
    const angle = lean * Math.PI / 180;
    return { x: layout.left + layout.dogWidth / 2 + dx * Math.cos(angle) - dy * Math.sin(angle),
      y: layout.top + layout.dogHeight + dx * Math.sin(angle) + dy * Math.cos(angle) };
  }
  function putFrame(progress, travel, lean, alpha, sag) {
    const nextX = (layout.width + 18) * (1 - progress);
    mover.style.transform = 'translate3d(' + travel + 'px,0,0)';
    leaner.style.transform = 'rotate(' + lean + 'deg)';
    if (shade) shade.style.width = Math.min(layout.width, Math.max(0, nextX)) + 'px';
    pen.setTransform(layout.dpr, 0, 0, layout.dpr, 0, 0);
    pen.clearRect(0, 0, layout.width, layout.height);
    if (alpha <= 0) return;
    const m = mouth(lean), mx = m.x + travel, ex = nextX - 9, ey = layout.handleY;
    pen.globalAlpha = alpha; pen.strokeStyle = '#c7f53d'; pen.lineWidth = 2.1; pen.lineCap = 'round';
    pen.beginPath(); pen.moveTo(mx, m.y); pen.quadraticCurveTo((mx + ex) / 2, (m.y + ey) / 2 + sag, ex, ey); pen.stroke();
    pen.fillStyle = '#d6fa78'; pen.beginPath(); pen.arc(mx, m.y, 1.6, 0, Math.PI * 2); pen.fill();
    // A small fabric loop and a fine edge attach to the real native target page.
    pen.strokeStyle = '#c7f53d'; pen.lineWidth = 2;
    pen.beginPath(); pen.moveTo(nextX + 1, ey - 12); pen.lineTo(nextX - 7, ey - 12);
    pen.quadraticCurveTo(nextX - 15, ey - 12, nextX - 15, ey - 4); pen.lineTo(nextX - 15, ey + 4);
    pen.quadraticCurveTo(nextX - 15, ey + 12, nextX - 7, ey + 12); pen.lineTo(nextX + 1, ey + 12); pen.stroke();
    pen.globalAlpha = alpha * .2; pen.lineWidth = 1; pen.beginPath(); pen.moveTo(nextX, 0); pen.lineTo(nextX, layout.height); pen.stroke();
    pen.globalAlpha = 1;
  }
  function bridge() {
    const channel = window.webkit && window.webkit.messageHandlers && window.webkit.messageHandlers.yalovyPage;
    return channel && typeof channel.postMessage === 'function' ? channel : null;
  }
  function send(channel, id, progress) {
    if (typeof progress !== 'number' || !Number.isFinite(progress)) return false;
    try { channel.postMessage({ action: 'transition', id, progress: clamp(progress) }); return true; }
    catch (_) { return false; }
  }
  function finishDeparture(active, result) {
    if (departure !== active) return;
    departure = null; departing = false; window.cancelAnimationFrame(active.request);
    if (result) {
      state = 'done'; clearTimers(); showDog(false); message.hidden = true;
      if (shade) shade.hidden = true;
      clearTow();
    } else { resetVisual(); if (runner) runner.setPaused(false); }
    active.resolve(result);
  }
  async function depart(id) {
    if (disposed || state !== 'transition' || typeof id !== 'string' || !id || id.length > 128) return false;
    cancelWork();
    const channel = bridge();
    if (!channel || !runner || !pen || !mover || !leaner) return false;
    departing = true; clearTimers(); message.hidden = true;
    const token = revision;
    if (reduced.matches) {
      const result = send(channel, id, 1);
      if (result) { state = 'done'; clearTimers(); showDog(false); message.hidden = true; if (shade) shade.hidden = true; }
      return result;
    }
    if (!await paintTwice(token) || disposed || revision !== token) return false;
    if (reduced.matches) {
      const result = send(channel, id, 1);
      if (result) { state = 'done'; clearTimers(); showDog(false); message.hidden = true; if (shade) shade.hidden = true; }
      return result;
    }
    try { measure(); } catch (_) { return false; }
    root.classList.toggle('pulling', true);
    return new Promise(resolve => {
      const active = { resolve, id, channel, request: 0, previous: null, elapsed: 0, stage: '' };
      departure = active;
      function stage(value) {
        if (active.stage === value) return;
        active.stage = value;
        runner.setDirection(['tension', 'pull', 'settle'].includes(value) ? -1 : 1);
        runner.setSpeed({ approach: 1.2, grip: .35, tension: .75, pull: 1.1, settle: .7 }[value]);
      }
      active.frame = function frame(now) {
        active.request = 0;
        if (disposed || departure !== active || revision !== token) return;
        if (document.hidden) { active.previous = null; return; }
        try {
          if (active.previous !== null) active.elapsed += Math.min(Math.max(0, now - active.previous), 48);
          active.previous = now;
          const elapsed = active.elapsed;
          let progress = 0, travel = 0, lean = 0, alpha = 0, sag = 0;
          if (elapsed < 360) {
            stage('approach'); const q = smooth(elapsed / 360); travel = (layout.width - 20 - mouth(0).x) * q;
            alpha = smooth((q - .55) / .45);
          } else if (elapsed < 520) {
            stage('grip'); const q = (elapsed - 360) / 160; lean = -2 * smooth(q);
            travel = layout.width - 20 - mouth(lean).x; alpha = smooth(q); sag = 8 * (1 - q) + 1.5;
          } else if (elapsed < 650) {
            stage('tension'); const q = smooth((elapsed - 520) / 130); lean = -2 - 1.5 * q;
            travel = layout.width - 20 - 8 * q - mouth(lean).x; alpha = 1; sag = 1.5 - q;
          } else if (elapsed < 1500) {
            stage('pull'); const q = (elapsed - 650) / 850; progress = smooth(q);
            lean = -3.5 * (1 - q) - .5 * Math.sin(q * Math.PI * 4);
            travel = (layout.width + 18) * (1 - progress) - 46 - mouth(lean).x;
            alpha = 1; sag = 1 + Math.sin(q * Math.PI * 4) * .5;
          } else if (elapsed < 1680) {
            stage('settle'); const q = (elapsed - 1500) / 180; progress = 1;
            travel = -46 - mouth(0).x - 20 * q; alpha = 1 - smooth(q * 1.5); sag = 1 + 10 * q;
          } else {
            if (!send(channel, id, 1)) { finishDeparture(active, false); return; }
            finishDeparture(active, true); return;
          }
          putFrame(progress, travel, lean, alpha, sag);
          if (!send(channel, id, progress)) { finishDeparture(active, false); return; }
          active.request = window.requestAnimationFrame(frame);
        } catch (_) { finishDeparture(active, false); }
      };
      active.request = window.requestAnimationFrame(active.frame);
    });
  }
  function fail(text) {
    if (disposed) return;
    cancelWork(); clearTimers(); state = 'error'; startup = false;
    root.classList.toggle('transition', false); root.classList.toggle('startup-handoff', false);
    if (shade) shade.hidden = true;
    failureMessage = text || 'Unable to open this page. Please try again.';
    showDog(false); retry.hidden = false; if (back) back.hidden = false; renderMessage();
  }
  function connectionChanged() { if (!disposed && state !== 'idle') renderMessage(); }
  function visibilityChanged() {
    if (!departure) return;
    departure.previous = null;
    if (!document.hidden && !departure.request) departure.request = window.requestAnimationFrame(departure.frame);
  }
  function resize() { if (!disposed && (departure || paints.size)) cancelWork(); }
  function motionChanged() {
    if (!reduced.matches || !departure) return;
    const active = departure;
    finishDeparture(active, send(active.channel, active.id, 1));
  }
  function dispose() {
    if (disposed) return;
    disposed = true; cancelWork(); clearTimers(); if (runner) runner.destroy();
    window.removeEventListener('offline', connectionChanged); window.removeEventListener('online', connectionChanged);
    window.removeEventListener('resize', resize); window.removeEventListener('pagehide', dispose);
    if (document.removeEventListener) document.removeEventListener('visibilitychange', visibilityChanged);
    if (reduced.removeEventListener) reduced.removeEventListener('change', motionChanged);
    else if (reduced.removeListener) reduced.removeListener(motionChanged);
  }
  window.addEventListener('offline', connectionChanged); window.addEventListener('online', connectionChanged);
  window.addEventListener('resize', resize); window.addEventListener('pagehide', dispose, { once: true });
  if (document.addEventListener) document.addEventListener('visibilitychange', visibilityChanged);
  if (reduced.addEventListener) reduced.addEventListener('change', motionChanged);
  else if (reduced.addListener) reduced.addListener(motionChanged);
  window.YalovyLoading = Object.freeze({ start, present, suspend, depart, fail, dispose });
})();
