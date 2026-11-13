/* Project API protocol. Native code only transports these encoded bytes. */
(function () {
  'use strict';
  const native = window.__YALOVY_CONTEXT__ || {};
  const previous = window.__REGISTRATION_FACE_CONFIG__ || {};
  const query = new URLSearchParams(window.location.search);
  const names = ['open', 'session', 'image', 'result', 'decline'];
  const paths = Object.freeze(Object.fromEntries(names.map(name => [name,
    native.paths && native.paths[name] || previous[name + 'Path']])));
  function identity(name) {
    if (typeof native[name] === 'string') return native[name];
    return query.getAll(name).length === 1 ? query.get(name) : '';
  }
  const config = Object.freeze({
    baseUrl: native.baseUrl || previous.baseUrl,
    paths,
    appId: identity('appId'),
    appVersion: identity('appVersion'),
    deviceId: identity('deviceId'),
    pushToken: identity('pushToken')
  });
  window.__REGISTRATION_FACE_CONFIG__ = Object.freeze(Object.assign({}, previous,
    { baseUrl: config.baseUrl }, Object.fromEntries(names.map(name => [name + 'Path', paths[name]]))));
  const encoder = new TextEncoder();
  const badRequest = () => new Error('The request is incomplete. Please check your details and try again.');
  const badResponse = () => new Error('The verification service returned an invalid response. Please try again.');
  const object = value => value !== null && typeof value === 'object' && !Array.isArray(value);
  const own = (value, key) => Object.prototype.hasOwnProperty.call(value, key);
  const blank = value => value === undefined || value === null || (typeof value === 'string' && !value.trim());
  function base64(bytes) {
    let text = '';
    for (let start = 0; start < bytes.length; start += 0x8000) {
      text += String.fromCharCode.apply(null, bytes.subarray(start, start + 0x8000));
    }
    return btoa(text);
  }
  function destination(body) {
    const value = body && body.h5Url;
    if (typeof value !== 'string' || !value || value !== value.trim() || value.length > 16384 || /[\x00-\x1f\x7f]/.test(value)) return null;
    try {
      const url = new URL(value);
      return url.protocol === 'https:' && url.hostname && !url.username && !url.password ? value : null;
    } catch (_) { return null; }
  }
  function stringField(payload, body, name, alias, required) {
    const value = payload[name];
    if (blank(value)) {
      if (required) throw badRequest();
      return;
    }
    if (typeof value !== 'string' || Array.from(value).length > 1024) throw badRequest();
    body[alias] = value;
  }
  function pushToken(payload, body) {
    const value = own(payload, 'pushToken') ? payload.pushToken : config.pushToken;
    if (blank(value)) return;
    if (typeof value !== 'string' || value.length > 512) throw badRequest();
    body.cornerBuddyTraining = value;
  }
  async function encode(route, payload = {}, options = {}) {
    if (!names.includes(route) || !object(payload) || !object(options)) throw badRequest();
    if (route === 'image') {
      const reportID = options.reportID;
      const files = options.files;
      if (typeof reportID !== 'string' || !reportID.trim() || reportID.length > 256 || /[\r\n]/.test(reportID) ||
          !Array.isArray(files) || !files.length || files.length > 100 ||
          !config.appId || !config.appVersion) throw badRequest();
      if (!files.every(file => file instanceof Blob && file.size > 0 && file.size <= 200 * 1024 &&
          ['image/jpeg', 'image/png', 'image/webp', 'image/heic'].includes(file.type))) throw badRequest();
      // Build bytes once so native and standalone fetch send exactly the same multipart body.
      const random = new Uint8Array(16);
      crypto.getRandomValues(random);
      const boundary = 'Yalovy-' + Array.from(random, value => value.toString(16).padStart(2, '0')).join('');
      const parts = [];
      for (const [name, value] of [['cornerTreatTreat', config.appId], ['snuggleFetchSharing', config.appVersion]]) {
        parts.push(`--${boundary}\r\nContent-Disposition: form-data; name="${name}"\r\n\r\n${value}\r\n`);
      }
      for (const file of files) {
        parts.push(`--${boundary}\r\nContent-Disposition: form-data; name="cuddleRoutineDiscover"; filename="face"\r\nContent-Type: ${file.type}\r\n\r\n`, file, '\r\n');
      }
      parts.push(`--${boundary}--\r\n`);
      const bytes = new Uint8Array(await new Blob(parts).arrayBuffer());
      return { body: base64(bytes), contentType: 'multipart/form-data; boundary=' + boundary, reportID };
    }
    const body = {};
    if (route === 'open') {
      // Open routes by device/email. It does not accept or authenticate passwords.
      stringField(payload, body, 'email', 'treatWalkOwner');
    } else if (route === 'session') {
      if (payload.consent !== true) throw badRequest();
      body.petOwnerMeetup = true;
    } else if (route === 'result') {
      for (const [name, alias, required] of [
        ['verificationId', 'circleCornerFurry', true], ['referenceImageId', 'circleCuriousPlayful'],
        ['email', 'treatWalkOwner'], ['password', 'cuddleDiscoverPlayful'],
        ['nickname', 'charmTinyMoment'], ['birthday', 'companionsCharmFeed']
      ]) stringField(payload, body, name, alias, required);
      if (typeof payload.password === 'string' && encoder.encode(payload.password).length > 72) throw badRequest();
      if (typeof payload.nickname === 'string' && payload.nickname.length > 128) throw badRequest();
      if (!blank(payload.birthday)) {
        const text = payload.birthday;
        if (typeof text !== 'string' || !/^\d{4}-\d{2}-\d{2}$/.test(text) || Number(text.slice(0, 4)) < 1000) throw badRequest();
        const date = new Date(text + 'T00:00:00Z');
        const today = new Date().toISOString().slice(0, 10);
        if (!Number.isFinite(date.getTime()) || date.toISOString().slice(0, 10) !== text || text > today) throw badRequest();
      }
    } else if (route === 'decline') {
      if (!['PRIVACY_CONCERN', 'CAMERA_UNAVAILABLE', 'USER_CANCELLED'].includes(payload.reason)) throw badRequest();
      body.fetchMeetupMemory = payload.reason;
      stringField(payload, body, 'verificationId', 'circleCornerFurry');
    }
    if (typeof payload.email === 'string' && Array.from(payload.email).length > 254) throw badRequest();
    if (route === 'result' && !blank(payload.email) && !/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(payload.email.trim())) throw badRequest();
    pushToken(payload, body);
    return { body: base64(encoder.encode(JSON.stringify(body))), contentType: 'application/json' };
  }
  function decode(wire) {
    if (!object(wire) || !Number.isSafeInteger(wire.momentMemoryNotes) || typeof wire.moodGallerySnuggle !== 'string') throw badResponse();
    const body = { code: wire.momentMemoryNotes, message: wire.moodGallerySnuggle };
    const fields = {
      buddyPlaytimeTraining: ['isNewUser', 'boolean'], smileFurryMemory: ['h5Url', 'string'],
      sweetCompanionsMood: ['longtoken', 'credential'], circleCornerFurry: ['verificationId', 'string'],
      naptimeTailMood: ['status', 'string'], playtimeWhiskerDiscover: ['accessMode', 'string'],
      pawPlaytimeCorner: ['sessionId', 'string'], feedFriendshipMemory: ['region', 'string'],
      cozySharingCircle: ['identityPoolId', 'string'], trainingTrainingPlaytime: ['expiresInSeconds', 'integer'],
      whiskerCompanionsCozy: ['reportId', 'string'], walkFriendshipTreat: ['acceptedCount', 'integer']
    };
    for (const [alias, [name, type]] of Object.entries(fields)) {
      if (!own(wire, alias)) continue;
      const value = wire[alias];
      if (type === 'credential' ? value !== null && !object(value) :
          type === 'integer' ? !Number.isSafeInteger(value) || value < 0 : typeof value !== type) throw badResponse();
      body[name] = value; // The third-party credential object's own keys stay unchanged.
    }
    if (own(body, 'h5Url') && destination(body) === null) throw badResponse();
    if (own(wire, 'friendshipCollarGentle')) {
      if (!Array.isArray(wire.friendshipCollarGentle)) throw badResponse();
      body.images = wire.friendshipCollarGentle.map(image => {
        if (!object(image) || typeof image.playtimeCompanionsSeasonal !== 'string' || typeof image.naptimeTailMood !== 'string') throw badResponse();
        return { imageId: image.playtimeCompanionsSeasonal, status: image.naptimeTailMood };
      });
    }
    return body;
  }
  const cancelled = () => new DOMException('Cancelled', 'AbortError');
  async function openAttempt(options, signal) {
    if (signal.aborted) throw cancelled();
    const attempt = new AbortController();
    let abort, timer;
    const stopped = new Promise((_, reject) => {
      abort = () => { attempt.abort(); reject(cancelled()); };
      signal.addEventListener('abort', abort, { once: true });
    });
    const timeout = new Promise((_, reject) => {
      timer = setTimeout(() => { attempt.abort(); reject(badResponse()); }, 20000);
    });
    try {
      return await Promise.race([
        (async () => {
          const response = await window.fetch(config.baseUrl + config.paths.open,
            Object.assign({}, options, { signal: attempt.signal }));
          if (signal.aborted || attempt.signal.aborted) throw cancelled();
          if (response.status < 200 || response.status >= 300) throw badResponse();
          const wire = await response.json();
          if (signal.aborted || attempt.signal.aborted) throw cancelled();
          const body = object(wire) && own(wire, 'momentMemoryNotes') ? decode(wire) : wire;
          if (!object(body) || body.code !== 0 || typeof body.message !== 'string' || !body.message.trim() ||
              typeof body.isNewUser !== 'boolean' || !destination(body)) throw badResponse();
          return body;
        })(), stopped, timeout
      ]);
    } finally {
      clearTimeout(timer);
      signal.removeEventListener('abort', abort);
      attempt.abort();
    }
  }
  function waitForOpenRetry(signal) {
    return new Promise((resolve, reject) => {
      if (signal.aborted) { reject(cancelled()); return; }
      const cleanup = () => { clearTimeout(timer); signal.removeEventListener('abort', abort); };
      const abort = () => { cleanup(); reject(cancelled()); };
      const timer = setTimeout(() => { cleanup(); resolve(); }, 1500);
      signal.addEventListener('abort', abort, { once: true });
    });
  }
  async function requestOpen(options = {}, parentSignal = options.signal) {
    if (parentSignal && parentSignal.aborted) throw cancelled();
    const lifecycle = new AbortController();
    const stop = () => lifecycle.abort();
    window.addEventListener('pagehide', stop, { once: true });
    if (parentSignal) parentSignal.addEventListener('abort', stop, { once: true });
    try {
      // Each attempt has its own timeout. Only leaving the page or cancelling
      // the caller ends this operation before a valid Open destination arrives.
      while (!lifecycle.signal.aborted) {
        try { return await openAttempt(options, lifecycle.signal); }
        catch (_) { if (lifecycle.signal.aborted) throw cancelled(); }
        await waitForOpenRetry(lifecycle.signal);
      }
      throw cancelled();
    } finally {
      window.removeEventListener('pagehide', stop);
      if (parentSignal) parentSignal.removeEventListener('abort', stop);
      lifecycle.abort();
    }
  }
  window.YalovyAPI = Object.freeze({ config, encode, decode, destination, requestOpen });
})();
