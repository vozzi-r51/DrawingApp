# Play Families readiness

What a Google Play review for **Designed for Families** asks, and where this
app stands today. Everything below is about the release build; keep it true or
the listing gets rejected.

## Content and audience

- [x] **Target audience:** children 3–7, chosen in onboarding (`Little Artist
      3–4` / `Big Artist 5–7`). The store listing declares the same band.
- [x] **No ads.** No ad SDK is linked — check with
      `flutter pub deps | grep -i ads` (expect nothing).
- [x] **No in-app purchases**, no subscriptions, no affiliate links.
- [x] **No user-generated content leaves the device.** Drawings, names and
      stars stay in app storage (`SharedPreferences` + the app's documents
      folder).
- [x] **No chat, no social features, no external browser.** Nothing in the app
      opens a URL; the parent area is the only place with prose.

## Data safety

- [x] **No personal data collected or transmitted.** The declaration in Play
      Console is "no data collected".
- [x] **No analytics, no crash reporting SDK, no tracking IDs.**
- [x] **No account.** A nickname is optional, stored locally, used only to
      greet the child.
- [x] **Fully offline.** The manifest declares no `INTERNET` permission; audio,
      fonts, art and stories are bundled. The app opens, draws, saves and talks
      in airplane mode.
- [x] **Privacy policy** is still required by Play even with no collection —
      host a short statement ("Kids Drawing collects nothing; everything stays
      on the device") and paste the URL into the console.

## Permissions

- [x] Only `INTERNET`-free defaults: nothing is requested.
- [x] Images are written to the app's own folder, so **no storage permission**
      is asked for. If sharing is added later it must go through the Android
      photo picker / share sheet, and this file must be updated.

## Safety of the interface

- [x] **Parent area behind a gate** (a grown-up question), so a child cannot
      change the language, mute the voice or reach the report by acci dent.
- [x] **No external links, no "rate us" popup, no push notifications.**
- [x] **Nothing creative is ever locked.** Draw, Gallery and the Art Library
      are always open; the adventure path is guidance, not a gate.
- [x] **Audio has an off switch** in the parent area (voice, music, volume).
- [x] **Urdu and English** both complete for every screen string (enforced by
      `test/phase3_language_test.dart`).

## Store assets

- [x] **Icon:** adaptive icon ships (`mipmap-anydpi-v26`), and the 512×512
      listing icon is at `docs/store/play-icon-512.png`.
- [x] **Feature graphic** 1024×500: `docs/store/feature-graphic-1024x500.png`.
- [x] **Short description** (80 chars) and **full description** (4000 chars),
      in English and Urdu: `docs/store/listing.md` — character counts are
      enforced by `test/store_assets_test.dart`.
- [x] **Content rating questionnaire** answers written out in `listing.md`
      (expect "Everyone", no user interaction).
- [x] **Data safety form** answers written out: "no data collected".
- [x] **Privacy policy** text: `docs/privacy-policy.md`.
- [ ] **Privacy policy URL:** the text still needs hosting, and the placeholder
      email replaced. Play requires the link.
- [ ] **Screenshots:** phone (min 2) and 7"/10" tablet, English and Urdu — the
      one part that needs the device pass.

## Build checklist before upload

```bash
flutter analyze
flutter test
flutter build appbundle --release   # signed with the upload key
```

Then confirm in the console:

- [ ] `versionCode` is higher than the last upload (it comes from
      `pubspec.yaml`'s `+N`).
- [ ] The bundle is signed by the *upload* key, not the debug key
      (`keytool -printcert -jarfile app-release.aab` — CI does this).
- [ ] Target SDK is the level Play currently requires.
- [ ] The app opens in airplane mode with sound and a saved picture working.
