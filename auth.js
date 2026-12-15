// Login settings for Soultakers, using Supabase (supabase.com).
// Paste your project's details from Supabase: Project Settings > API.
// Use the "Project URL" and the "anon" / "publishable" key ONLY.
// Never put the "service_role" or "secret" key here: anyone can read this file.
var SUPABASE_URL = 'https://nvdsqmbqhplkmiiujlfo.supabase.co';
var SUPABASE_KEY = 'sb_publishable_AfbR5bkpWrxYZBp-p717tw_QOaNjYRt';

// "Keep me logged in" ticked: the login is saved in the browser (localStorage)
// and lasts until the person logs out. Not ticked: it's saved only for this
// tab (sessionStorage) and ends when the tab is closed.
var REMEMBER_FLAG = 'soultakers-remember';

function authIsConfigured() {
  return SUPABASE_URL.indexOf('PASTE_') !== 0 && SUPABASE_KEY.indexOf('PASTE_') !== 0;
}

function getAuthClient() {
  if (!authIsConfigured() || !window.supabase) return null;
  var remember = localStorage.getItem(REMEMBER_FLAG) !== 'no';
  return window.supabase.createClient(SUPABASE_URL, SUPABASE_KEY, {
    auth: {
      storage: remember ? window.localStorage : window.sessionStorage,
      persistSession: true,
      autoRefreshToken: true
    }
  });
}

function setRemember(remember) {
  localStorage.setItem(REMEMBER_FLAG, remember ? 'yes' : 'no');
}

// Turns Supabase's error messages into plain ones for visitors.
function friendlyAuthError(error) {
  var text = (error && error.message) || '';
  if (/invalid login credentials/i.test(text)) return 'Wrong username, email or password.';
  if (/email not confirmed/i.test(text)) return 'Please confirm your email first. Check your inbox.';
  if (/already registered/i.test(text)) return 'An account with that email already exists.';
  if (/database error saving new user/i.test(text)) return 'That username is taken or not allowed. Please pick another.';
  if (/captcha/i.test(text)) return 'Please complete the "I am human" check.';
  if (/rate limit|too many/i.test(text)) return 'Too many tries. Please wait a minute and try again.';
  return 'Something went wrong. Please try again.';
}
