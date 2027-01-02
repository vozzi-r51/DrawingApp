# Release 1.5.0 (+28) — the islands release

Previous release: **1.4.0+27**. This one is `version: 1.5.0+28` in `pubspec.yaml`;
Gradle reads both numbers from there (`versionCode = flutter.versionCode`), so
there is exactly one place to change them.

**Do not upload 1.5.0 before the three blockers in
[`ship-checklist.md`](ship-checklist.md) are closed.** Everything below "In this
release" is code that CI already proves; everything under "Blocked" cannot be
proved by CI at all.

---

## In this release

### The seven islands (the world map)

- A landscape map of seven worlds — Colour Kingdom, Animal Art Forest, Nature
  Art Garden, Shape & Pattern Island, Storybook Land, Space Art Galaxy, Little
  Inventors Lab — each with its own eight-step path, wide `docs/islands.md`.
- Islands unlock on the previous island's **third finished step**, so a child is
  never more than one world from where they were, and no island can close again.
- **Nothing creative is ever locked:** Studio, the colour shelf, the animal
  library and the games shelf are open on every island, including the six that
  are still locked.
- A locked island says exactly which island opens it.

### Eight new colouring pages

Shape Island had no pages and Space had three; both now have real pages, drawn
by the two committed generators in `tool/pages/` (1024×1024, 1-bit, 12 px lines
so a finger cannot cross a boundary, despeckled so no unfillable pin-holes
ship). Library: **40 pages**.

### The parent report speaks Urdu

The last English screen in Urdu mode. Its sentences are built from numbers
("3 stars", "2 of 8 first steps"), which a flat string map could not hold; they
now go through `tIn()` with Urdu numerals and names inserted unchanged in either
script.

### Everything else

Nothing else changed on purpose. No dependency was added, removed or upgraded in
this release; no permission was added.

---

## What CI proves on every push (and therefore what this release can claim)

| Claim | How it is proved |
| --- | --- |
| Compiles, analyses clean | `flutter analyze` (warnings fail the run) |
| Behaviour holds | full `flutter test` suite |
| Debug + release APK and release AAB build | three build steps, each failing the run |
| The APK opens: package, `MainActivity`, launcher icon | `aapt2 dump badging` |
| The fonts are inside the APK (≥4, incl. Nastaliq) | `unzip -l` on the APK |
| The release is signed by the release key, not the debug key | `apksigner verify --print-certs` |
| **The APK asks for no internet permission** | `aapt2 dump permissions`, added for this release |
| **The APK's versionName/versionCode match `pubspec.yaml`** | `aapt2 dump badging`, added for this release |
| Every page has 1024×1024 art in `ci-assets` | `test/art_test.dart` |
| The store listing text is inside Play's limits | `test/store_assets_test.dart` |
| The icons are the right size and weight | `test/store_assets_test.dart` |

The internet-permission gate matters most: the privacy policy's central promise
is "this app has no internet permission". A single dependency could add it
through a merged manifest, silently, without touching a line of our code.

---

## Build the artefacts

```bash
flutter pub get
flutter analyze          # must be clean
flutter test             # must be green
flutter build apk   --release
flutter build appbundle --release
```

Artefacts: `build/app/outputs/flutter-apk/app-release.apk` (hand-install and the
device pass) and `build/app/outputs/bundle/release/app-release.aab` (Play).

Signing is described in [`release-signing.md`](release-signing.md). CI uses a
**throwaway** key on purpose; the real upload key lives in the four repository
secrets and nowhere else.

---

## Rollout

1. Internal testing track → complete `docs/device-checklist.md` on a real
   handset. **This is the gate, not a formality:** nothing in this release has
   ever been seen running on a phone.
2. Closed testing (family + a few parents) for a week.
3. Production, staged at 10% → 50% → 100%, watching the Play vitals: crash rate,
   ANR rate, start-up time.
4. If the crash rate rises above the previous release, **halt the staged rollout**
   (Play keeps the old APK live for the users who have not updated) and fix
   forward with a 1.5.1.

## Rollback

There is no code rollback path inside Play; halting the staged rollout is the
rollback. Local data is not migrated in 1.5.0 — a child's drawings, stars and
progress carry over untouched, so downgrading by reinstalling 1.4.0 does not
lose anything either.

---

## Known limits, stated plainly

| Limit | Why it stands |
| --- | --- |
| Screenshots are not in this release folder | They need the device pass: Play wants 16:9 **landscape** shots (the app is landscape-locked) of a real phone and a real tablet, in English and Urdu. |
| The privacy policy has no public URL yet | `docs/privacy-policy.md` is ready; it needs a host and a real contact address, and the `HOSTING NOTE` in it names both. |
| Urdu is silent | By design and by your call: Urdu screens show text, never a voice, rather than an Urdu sentence in an English voice. |
| iOS is not built | Needs a Mac and a paid account; the app is Android-only in this release. |
| The linear adventure path still exists beside the map | Two journeys, one product. Deliberate for 1.5.0 — taking the old path out changes what unlocks when, which is a product decision, not a cleanup. |
