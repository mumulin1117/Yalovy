/* Present the original pet-community data only after the server-selected rules page is acknowledged. */
(() => {
  'use strict';
  const native = window.webkit && window.webkit.messageHandlers && window.webkit.messageHandlers.yalovyJournalSession;
  if (!native) return;
  const project = window.YalovyProject.journal;
  const started = Date.now();
  const accountKey = project.accountStorageKey;
  const homePath = project.homePath;
  let committed = false;
  let handingOff = false;
  let leaving = false;
  function message(event) { native.postMessage({ event }); }
  const copy = value => JSON.parse(JSON.stringify(value));
  const emailOf = value => typeof value === 'string' ? value.trim().toLowerCase() : '';
  function rememberAccount(accountID) {
    try { window.localStorage.setItem(accountKey, JSON.stringify({ accountID })); } catch (_) {}
  }
  function forgetAccount() {
    try { window.localStorage.removeItem(accountKey); } catch (_) {}
  }
  function restoredAccountID() {
    try { return JSON.parse(window.localStorage.getItem(accountKey) || '{}').accountID; } catch (_) { return null; }
  }
  function attach() {
    // #warning 【新项目接入】A store 适配：下方字段、prepare/save 方法和 sign_out/delete_current_account 动作须与目标 A 实现配套，不能仅替换 store ID。
    const app = document.getElementById(project.appRootID)?.__vue_app__;
    const store = app?.config.globalProperties.$pinia?._s.get(project.piniaStoreID);
    if (!store) {
      if (Date.now() - started < 14000) setTimeout(attach, 50);
      else message('failed');
      return;
    }
    function createDisplayAccount(email = '', nickname = '', existingProfile = null) {
      const id = window.crypto.randomUUID();
      const name = nickname || (email ? email.split('@')[0] : project.defaultDisplayName);
      const profile = existingProfile ? copy(existingProfile) : {
        user_id: 'user_' + id, user_name: email ? name : project.anonymousUsernamePrefix + id.slice(0, 8), display_name: name,
        avatar_url: project.defaultAvatarURL, user_bio: '', pet_summary: '', follower_count: 0,
        following_count: 0, token_total: email ? project.registeredInitialTokens : project.anonymousInitialTokens, joined_year: String(new Date().getFullYear())
      };
      const account = {
        account_id: 'account_' + id, email, user_id: profile.user_id,
        created_at: new Date().toISOString(), last_login_at: '', user_profile: profile
      };
      // A local display record carries no password, token or verification verdict.
      store.auth_account_list.push(account);
      if (!existingProfile) store.user_list.unshift(copy(profile));
      return account;
    }
    function isDeleted(account) {
      const email = emailOf(account?.email);
      return email && store.deleted_account_email_list.some(value => emailOf(value) === email);
    }
    const host = {
      async enter(identity) {
        const router = app.config.globalProperties.$router;
        if (!router || typeof router.replace !== 'function') return false;
        // Uni-app's initial route and splash mounted hook can still be pending at documentEnd.
        try { if (typeof router.isReady === 'function') await router.isReady(); } catch (_) { return false; }
        if (typeof store.prepare_app_data === 'function') store.prepare_app_data();
        if (typeof store.complete_first_splash === 'function') store.complete_first_splash();
        const supplied = identity && typeof identity === 'object' ? identity : {};
        const candidate = emailOf(supplied.email);
        const email = /^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(candidate) ? candidate : '';
        const registrationNickname = typeof supplied.registrationNickname === 'string'
          ? supplied.registrationNickname.trim() : '';
        let account;
        if (registrationNickname && registrationNickname.length <= 128) {
          account = store.auth_account_list.find(value => value.registration_nickname === registrationNickname);
          if (!account) {
            account = createDisplayAccount('', registrationNickname);
            account.registration_nickname = registrationNickname;
          }
        } else if (email) {
          const deleted = store.deleted_account_email_list.some(value => emailOf(value) === email);
          if (!deleted) {
            account = store.auth_account_list.find(value => emailOf(value.email) === email);
            // The existing Amy profile and all of its records stay intact; never recreate its seed.
            if (!account && email !== project.seedAccountEmail) {
              const nickname = typeof supplied.nickname === 'string' ? supplied.nickname.trim().slice(0, 128) : '';
              account = createDisplayAccount(email, nickname);
            }
          }
        } else if (store.auth_state.is_logged_in && store.current_user.user_id) {
          account = store.auth_account_list.find(value => value.user_id === store.current_user.user_id);
          if (!account) account = createDisplayAccount('', '', store.current_user);
        } else {
          const accountID = restoredAccountID();
          if (typeof accountID === 'string' && accountID) account = store.auth_account_list.find(value => value.account_id === accountID);
        }
        // Rules acknowledgement always reaches the pet community. Without a usable identity,
        // start an independent neutral display profile rather than selecting an existing owner.
        if (!account?.user_profile?.user_id || isDeleted(account)) account = createDisplayAccount();
        const current = store.auth_state.is_logged_in && store.current_user.user_id === account.user_id
          ? store.current_user : account.user_profile;
        store.current_user = copy(current);
        store.auth_state.is_logged_in = true;
        store.auth_state.has_agreed_eula = true;
        store.auth_state.pending_redirect_url = '';
        store.auth_state.login_error_message = '';
        store.login_form = { email: emailOf(account.email), password: '' };
        if (store.signup_form) store.signup_form.password = '';
        account.last_login_at = new Date().toISOString();
        store.save_state();
        handingOff = true;
        try {
          await router.replace(homePath);
          if (router.currentRoute?.value && router.currentRoute.value.path !== homePath) return false;
          // Let the community render before native removes the handoff cover.
          if (typeof window.requestAnimationFrame === 'function') {
            await new Promise(resolve => window.requestAnimationFrame(() => window.requestAnimationFrame(resolve)));
          }
          if (router.currentRoute?.value && router.currentRoute.value.path !== homePath) return false;
        } catch (_) { return false; }
        finally { handingOff = false; }
        rememberAccount(account.account_id);
        committed = true;
        leaving = false;
        return true;
      }
    };
    Object.defineProperty(window, '__YalovyPetJournalSession', { value: Object.freeze(host), configurable: false });
    function leave() {
      if (!committed || leaving) return;
      leaving = true;
      forgetAccount();
      message('logout');
    }
    store.$onAction(({ name, after }) => {
      if (['sign_out', 'delete_current_account'].includes(name)) after(result => {
        if (name === 'sign_out' || result === true) leave();
      });
    }, true);
    // #warning 【新项目接入】旧登录路由：按目标项目核对 login/signup/forgot/splash 路径；保留成功交接后的旧启动页跳转保护。
    const isLegacyAuthRoute = path => /\/pages\/(login|signup|forgot(?:-password)?|splash)\//.test(path || '');
    const router = app.config.globalProperties.$router;
    if (typeof router?.beforeEach === 'function') router.beforeEach(to => {
      // The original splash owns an uncancelled delayed login navigation. A retired
      // route is not a sign-out; only the original account actions end this session.
      // Keep the old auth UI blocked while native is replacing this leaving document.
      if ((handingOff || committed) && isLegacyAuthRoute(to?.path || to?.fullPath)) {
        return false;
      }
      return true;
    });
    window.addEventListener('hashchange', () => {
      if (!leaving && (handingOff || committed) && isLegacyAuthRoute(window.location.hash)) {
        Promise.resolve(router.replace(homePath)).catch(() => message('failed'));
      }
    });
    // Native supplies only display identity. Keep account selection and community
    // handoff in this H5 adapter, then remove the one-shot presentation value.
    const presentation = window.__YALOVY_PRESENTATION__;
    delete window.__YALOVY_PRESENTATION__;
    if (presentation && typeof presentation === 'object' && !Array.isArray(presentation)) {
      Promise.resolve(host.enter(presentation)).then(entered => message(entered ? 'entered' : 'failed'), () => message('failed'));
    } else message('ready');
  }
  attach();
})();
