# Soultakers website – to-do list

Tick items off as they're done. Most important first.

## 1. Fix what looks broken or unfinished

- [ ] **"I am human" check (hCaptcha):** set it up with a real key, or hide it until then (Sign up and Contact pages show an error right now)
- [ ] **About page:** replace the "Add a short description…" and "Add a few sentences…" placeholder text with your own words
- [ ] **About page:** add a creator photo, or remove the photo circle
- [ ] **Terms of Service:** fill in "[your state or country]" and check the rest
- [ ] **Privacy Policy:** remove "[Update when accounts go live]" and say what's collected (email, username, contact messages), that Supabase stores it, and the 13+ age rule

## 2. Make the home page show what Soultakers is

- [ ] Turn the home page into a short pitch: logo, one or two lines about the game, an image, and **Create account** / **Sign in** buttons
- [ ] Move the login form to its own **Sign in** page

## 3. Polish

- [ ] Nav bar: when logged in, show your username and **Log out** instead of **Sign in / Create account** on every page
- [ ] Set up Resend (custom email) so Supabase emails say Soultakers and include the username
- [ ] Email notifications when a Contact message arrives (uses Resend too)
- [ ] Characters page: add real names, sides and pictures when you're ready to reveal them
- [ ] Contact page: after logging in from Contact, return to Contact instead of the game page

## 4. Before real game content goes up

- [ ] Make the GitHub repo **private** (old versions of a public repo stay visible, so do this first)
- [ ] Choose a web host and buy your own domain name
- [ ] Move the site to the new host, and update the addresses in Supabase (Site URL and Redirect URLs)
- [ ] Look into trademarking the name "Soultakers" and the logo

## Done ✅

- [x] Footer on every page
- [x] Sign up and log in (Supabase), with "Keep me logged in" (unticked by default)
- [x] Log in with **username or email**
- [x] Game page for logged-in players ("coming soon")
- [x] Forgot password and reset password pages
- [x] Usernames are unique, and ADLE, Lightbringer, Soultaker and Soultakers are reserved
- [x] Contact form with "I have an account" (username and password checked) or "I don't have an account"
- [x] Messages saved in Supabase, verified or not verified
- [x] Login form no longer flashes for logged-in players
- [x] Characters page: Light and Dark, 6 each, with Side, Order and Search filters
