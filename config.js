// Supabase credentials — committed to the repo and shipped to the browser.
//
// This is safe with the publishable key (sb_publishable_*) because:
//   1. The key is *designed* to be public — it has no elevated privileges.
//   2. Every table has Row Level Security enabled, so reads/writes are
//      restricted to `auth.uid() = user_id` regardless of who holds the key.
//
// Never put the service_role key or your Personal Access Token here. Those
// bypass RLS and would leak the entire database.
//
// When we split staging and production into separate Supabase projects,
// switch this file to pick by hostname (localhost → staging, else prod).

window.SUPABASE_URL              = 'https://pppdysgulcovopfthcvh.supabase.co';
window.SUPABASE_PUBLISHABLE_KEY  = 'sb_publishable_EZ-wl1Owq3q3nr5mTbxotQ__7MG0KaL';
