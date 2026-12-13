/**
 * Adapter to safely access Keycloak context and environment variables.
 * Keeps parsed context in a private ES module closure (no global window.kc_context exposure).
 */
import { loadLocale } from '@/login/services/i18n-service.js';

// Private module-scoped context & i18n store
let kcContext = null;
let i18nTexts = null;
let i18nPromise = null;

/**
 * Hydrate private Keycloak context from strict-CSP-safe JSON script tag and remove it from DOM.
 */
export const initKeycloakContext = () => {
  if (kcContext) return kcContext;

  const el = document.getElementById('kc-context');
  if (el) {
    try {
      kcContext = JSON.parse(el.textContent || '{}');
    } catch (err) {
      console.error('[kc-context] Failed to parse context JSON:', err);
      kcContext = {};
    }
    el.remove();
  } else if (typeof window !== 'undefined' && window.kc_context) {
    // Fallback for local dev/test harnesses
    kcContext = window.kc_context;
    try { delete window.kc_context; } catch (_) {}
  } else {
    kcContext = {};
  }

  return kcContext;
};

/**
 * Scrub sensitive fields (e.g. TOTP secrets, recovery codes) from the private context once consumed.
 */
export const clearSensitiveContext = (key) => {
  if (kcContext && key in kcContext) {
    try { delete kcContext[key]; } catch (_) {}
  }
};

/**
 * Validate and normalize URLs, blocking open redirects, backslash protocol-relative URLs,
 * and dangerous schemes (javascript:, data:, vbscript:).
 * Same-origin is enforced by default; set allowExternal=true only for explicit off-origin URLs.
 */
export const safeUrl = (url, fallback = '', { allowExternal = false } = {}) => {
  if (!url || typeof url !== 'string') return fallback;
  const cleaned = url.replace(/&amp;/g, '&').trim();
  if (!cleaned) return fallback;

  // Reject protocol-relative and backslash-prefixed URLs (//evil, /\evil, \\evil, \/evil)
  if (/^[\\/]{2}/.test(cleaned) || /^\/\\/.test(cleaned) || /^\\/.test(cleaned)) {
    return fallback;
  }

  try {
    const parsed = new URL(cleaned, window.location.origin);
    if (parsed.protocol !== 'http:' && parsed.protocol !== 'https:') {
      return fallback;
    }
    if (!allowExternal && parsed.origin !== window.location.origin) {
      return fallback;
    }
    return parsed.href;
  } catch {
    return fallback;
  }
};

export const useKeycloakContext = () => {
  const env = window.env || {};
  const kc = kcContext || initKeycloakContext();

  const restartUrl = safeUrl(kc.urls?.loginRestartFlowUrl || '');
  const loginUrl = safeUrl(kc.urls?.login || '');

  // Load i18n texts if not already loaded
  if (!i18nTexts && !i18nPromise) {
    const resourcesPath = safeUrl(kc.urls?.resourcesPath || '');
    const currentLocale = kc.locale?.current || env.locale || 'es';
    const lang = currentLocale.substring(0, 2).toLowerCase();
    i18nPromise = loadLocale(lang, resourcesPath).then(texts => {
      i18nTexts = texts;
      return texts;
    });
  }

  return {
    pageId: kc.pageId || '',

    // Realm configuration
    realm: {
      name: kc.realm_config?.name || '',
      rememberMe: !!kc.realm_config?.rememberMe,
      resetPasswordAllowed: !!kc.realm_config?.resetPasswordAllowed,
      registrationAllowed: !!kc.realm_config?.registrationAllowed,
      loginWithEmailAllowed: kc.realm_config?.loginWithEmailAllowed ?? true,
      registrationEmailAsUsername: !!kc.realm_config?.registrationEmailAsUsername,
      duplicateEmailsAllowed: !!kc.realm_config?.duplicateEmailsAllowed,
      isAppInitiatedAction: !!kc.realm_config?.isAppInitiatedAction,
    },

    // User data
    user: {
      username: kc.user?.username || '',
      firstName: kc.user?.firstName || '',
      lastName: kc.user?.lastName || '',
      email: kc.user?.email || '',
      editUsernameAllowed: !!kc.user?.editUsernameAllowed,
    },

    // Register form pre-filled data
    register: {
      firstName: kc.register?.firstName || '',
      lastName: kc.register?.lastName || '',
      email: kc.register?.email || '',
      username: kc.register?.username || '',
    },

    // Locale (same-origin Keycloak URLs)
    locale: {
      current: kc.locale?.current || 'es',
      currentLabel: kc.locale?.currentLabel || 'Español',
      supported: (kc.locale?.supported || []).map(l => ({
        ...l,
        url: safeUrl(l.url, '#')
      })),
    },

    // Internal Keycloak URLs (strict same-origin)
    urls: {
      loginAction: safeUrl(kc.urls?.loginAction, ''),
      loginResetCredentials: safeUrl(kc.urls?.loginResetCredentials, ''),
      registrationAction: safeUrl(kc.urls?.registrationAction || kc.urls?.loginAction, ''),
      registration: safeUrl(kc.urls?.registration, ''),
      loginRestartFlowUrl: restartUrl,
      login: safeUrl(restartUrl || loginUrl, '/'),
      logoutConfirmAction: safeUrl(kc.urls?.logoutConfirmAction || kc.urls?.loginAction, ''),
      resourcesPath: safeUrl(kc.urls?.resourcesPath, ''),
    },

    // Messages
    message: {
      type: kc.message?.type || '',
      hasError: !!kc.message?.error || kc.message?.type === 'error',
      isInfo: kc.message?.type === 'info',
      isSuccess: kc.message?.type === 'success',
      summary: kc.message?.summary || kc.message?.error || '',
      header: kc.message?.header || '',
    },

    // Required actions & redirects
    actionUri: safeUrl(kc.actionUri, ''),
    pageRedirectUri: safeUrl(kc.pageRedirectUri, '', { allowExternal: true }),
    requiredActions: kc.requiredActions || [],

    // Terms & Conditions from Keycloak
    termsText: kc.termsText || '',
    termsTitle: kc.termsTitle || '',

    // IDP Broker
    idpAlias: kc.idpAlias || '',
    idpDisplayName: kc.idpDisplayName || '',

    // Social IDP Providers (off-origin login URLs allowed)
    social: {
      displayInfo: kc.social?.displayInfo || false,
      providers: (kc.social?.providers || []).map(p => ({
        ...p,
        loginUrl: safeUrl(p.loginUrl, '#', { allowExternal: true })
      })),
    },

    // Multiple Authenticator Selections
    authExecutions: kc.authExecutions || [],

    // WebAuthn registration
    webauthn: kc.webauthn || {},

    // TOTP & OTP
    totp: {
      ...(kc.totp || {}),
      manualUrl: safeUrl(kc.totp?.manualUrl, ''),
      qrUrl: safeUrl(kc.totp?.qrUrl, ''),
    },
    mode: kc.mode || 'barcode',
    otpLogin: kc.otpLogin || {},

    // OAuth 2.0 Consent & Client
    oauth: {
      code: kc.oauth?.code || '',
      action: safeUrl(kc.oauth?.action, ''),
      clientScopesRequested: kc.oauth?.clientScopesRequested || []
    },
    client: {
      ...(kc.client || {}),
      baseUrl: safeUrl(kc.client?.baseUrl, '', { allowExternal: true }),
      logoUri: safeUrl(kc.client?.logoUri, '', { allowExternal: true }),
      tosUri: safeUrl(kc.client?.tosUri, '', { allowExternal: true }),
      policyUri: safeUrl(kc.client?.policyUri, '', { allowExternal: true }),
    },

    // Recovery codes config
    recoveryCodesConfig: kc.recoveryCodesConfig || { generatedRecoveryAuthnCodesList: [] },

    // Device flow verification
    device: {
      ...(kc.device || {}),
      verificationAction: safeUrl(kc.device?.verificationAction, ''),
    },
    triggered_from_aia: !!kc.triggered_from_aia,

    // Environment config with i18n texts
    config: {
      ...env,
      brand: i18nTexts?.brand || {},
      common: i18nTexts?.common || {},
      pages: i18nTexts?.pages || {},
      i18nReady: i18nPromise
    }
  };
};
