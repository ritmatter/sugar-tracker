// Supabase client. Expects config.js and the supabase-js UMD bundle to
// be loaded before this script. Exposes the client as `window.sb` so
// everything else (which loads via text/babel) can reach it.
//
// The library's UMD build also lives at `window.supabase`; we aliased to
// `sb` to avoid confusion with the library itself.

(function () {
  if (!window.SUPABASE_URL || !window.SUPABASE_PUBLISHABLE_KEY) {
    console.error('[supabase.js] Missing SUPABASE_URL or SUPABASE_PUBLISHABLE_KEY. Fill in config.js.');
    return;
  }
  if (!window.supabase || typeof window.supabase.createClient !== 'function') {
    console.error('[supabase.js] supabase-js UMD bundle not loaded before supabase.js.');
    return;
  }
  window.sb = window.supabase.createClient(
    window.SUPABASE_URL,
    window.SUPABASE_PUBLISHABLE_KEY
  );
})();
