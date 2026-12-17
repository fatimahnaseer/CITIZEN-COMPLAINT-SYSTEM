/**
 * Reusable REST API client for the Admin Web Portal.
 * Automatically attaches DRF Token when signed in and falls back cleanly to
 * `window.PUNJAB_MOCK_DATA` if Django is offline.
 */
window.PunjabApi = (() => {
  const cfg = window.PUNJAB_CONFIG;

  function getToken() {
    return localStorage.getItem(cfg.TOKEN_STORAGE_KEY) || "";
  }

  function getUser() {
    try {
      return JSON.parse(localStorage.getItem(cfg.USER_STORAGE_KEY) || "null");
    } catch {
      return null;
    }
  }

  function setSession(token, user) {
    localStorage.setItem(cfg.TOKEN_STORAGE_KEY, token);
    localStorage.setItem(cfg.USER_STORAGE_KEY, JSON.stringify(user));
  }

  function clearSession() {
    localStorage.removeItem(cfg.TOKEN_STORAGE_KEY);
    localStorage.removeItem(cfg.USER_STORAGE_KEY);
  }

  async function request(endpoint, options = {}, fallbackData = null) {
    const headers = { "Content-Type": "application/json", ...(options.headers || {}) };
    const token = getToken();
    if (token) headers.Authorization = `Token ${token}`;

    try {
      const response = await fetch(`${cfg.API_BASE_URL}${endpoint}`, { ...options, headers });
      if (!response.ok) {
        const errPayload = await response.json().catch(() => ({}));
        throw new Error(errPayload.detail || `HTTP ${response.status}`);
      }
      const data = await response.json();
      return { ok: true, live: true, data };
    } catch (err) {
      if (fallbackData !== null) {
        return { ok: true, live: false, data: fallbackData, error: err.message };
      }
      return { ok: false, live: false, error: err.message };
    }
  }

  async function login(identifier, password) {
    return request(
      "/auth/login/",
      { method: "POST", body: JSON.stringify({ identifier, password }) },
      null
    );
  }

  return { getToken, getUser, setSession, clearSession, request, login };
})();
