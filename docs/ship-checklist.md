# Ship checklist — 1.5.0

Ordered so the cheapest annoyance is caught first and the expensive one last.
Every line has an owner type: **[code]** is done and proved by CI, **[you]** needs
a person with a device or an account, **[device]** needs a real handset.

**The release is blocked until every [you] line is closed.** Nothing in this list
is a formality: the app has never been run on a phone.

---

## 0. Blockers (nothing else matters until these are closed)

| # | Item | Owner | State |
| --- | --- | --- | --- |
| 0.1 | Run [`device-checklist.md`](device-checklist.md) on at least one real phone, release APK | [you] + [device] | **Open** |
| 0.2 | Put the real upload keystore in repository secrets: `KEYSTORE_BASE64`, `KEYSTORE_PASSWORD`, `KEY_PASSWORD`, `KEY_ALIAS` | [you] | **Open** |
| 0.3 | Host `privacy-policy.md` at a public URL and replace the placeholder contact address | [you] | **Open** |

Why 0.1 blocks everything: CI proves the APK *builds* and *is signed*. It cannot
prove it opens, that Nastaliq renders, that a bucket fill stays inside the line,
or that the map's seven silhouettes are readable at arm's length. Those are the
ways this release can be broken for a child while every check is green.

---

## 1. Before the build

- [ ] **[code]** `pubspec.yaml` says `version: 1.5.0+28` — Gradle takes both
      numbers from here.
- [ ] **[code]** `flutter analyze` clean, `flutter test` green (CI enforces both).
- [ ] **[you]** Confirm nothing in Play Console still points at 1.4.0+27 as the
      "current" release if you intend to upload 1.5.0 over it.
- [ ] **[you]** Back up the upload keystore somewhere you will still have it in
      five years. Losing it means the app can never be updated again under the
      same package name.

## 2. Build and inspect

- [ ] Build the AAB and the release APK (see `release-1.5.0.md`).
- [ ] Check the CI run's notices for the APK and AAB sizes; a sudden jump means
      something large got in.
- [ ] Read the CI "Verify APK contents" step: package name, `MainActivity`,
      icon, ≥4 fonts, signature, **no internet permission**, matching version.

## 3. Install on a phone and work through the device checklist

- [ ] `adb install -r app-release.apk` (release build, not debug).
- [ ] Parent gate → **Check this device**: five green ticks. If any is red, stop
      and send the screenshot — the rest of the list will not go better.
- [ ] Sections 1–7 of `device-checklist.md`, including **§2b The world map** and
      **§3b The generated pages**.

## 4. Store listing

- [ ] Icon 512×512 and feature graphic 1024×500 uploaded (`docs/store/`).
- [ ] Title, short description, full description (English and Urdu) pasted from
      `docs/store/listing.md`.
- [ ] Screenshots: **landscape**, at least two for phone, plus 7" and 10"
      tablet, in English and Urdu. The app is landscape-locked, so portrait
      screenshots would misrepresent it.
- [ ] Content rating questionnaire answered as in `listing.md` (Everyone /
      Everyone 10 and under), **Designed for Families** programme joined.
- [ ] Data safety: "No data collected" and "No data shared", with the policy URL
      from 0.3.
- [ ] Privacy policy URL entered and reachable in a private browser window.

## 5. Release

- [ ] Upload to **internal testing** first; install that exact build on a phone.
- [ ] Closed testing for a week with a handful of families.
- [ ] Production, staged 10% → 50% → 100%.
- [ ] Watch crash rate and ANR rate against 1.4.0. Any regression: **halt the
      staged rollout**.

## 6. After the release

- [ ] Tag the released commit.
- [ ] Open the issues the device pass will surely produce (layout on a short
      landscape screen, fill edges on high-DPI panels, and whichever silhouette
      reads badly).
- [ ] Decide the two open product questions that this release purposely left
      alone: retiring the linear adventure path, and the island/world art pass.

---

## What is deliberately *not* in 1.5.0

- iOS build (needs a Mac and a paid account).
- Urdu voice recordings (deferred by you; Urdu stays silent by design).
- The island/world art pass: painted multi-layer environments, per-island
  transitions and ambience need an illustrator and audio work. The map ships
  with procedural silhouettes and says so in `islands.md`.
