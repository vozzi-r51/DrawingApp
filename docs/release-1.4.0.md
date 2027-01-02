# Release 1.4.0 — what changed

**2027-01-01** · `com.vozzi.kidsdrawing` · `version: 1.4.0+27`

The version had drifted: `pubspec.yaml` said `1.22.0+26` while every document
called the app 1.3.0. The single source of truth is now `pubspec.yaml`, and it
says 1.4.0+27 — the next number after the 1.3.0 release notes, so `versionCode`
still only ever goes up.

## 1. A real identity

`applicationId` was Flutter's generated `com.kidsdrawing.kids_drawing`, with the
`TODO: specify your own unique Application ID` comment still above it. It is now
**`com.vozzi.kidsdrawing`** — chosen once, because on Play the package name can
never change. `MainActivity` moved with it.

## 2. Signed, not debug-signed

The release build used the **debug** key, which Play refuses and which lets
anyone rebuild an update for the same package. The release now reads
`android/key.properties` (git-ignored) and falls back to the debug key only on a
laptop, printing a warning when it does. CI writes its own throwaway keystore,
builds, and proves the result is not debug-signed with `keytool -printcert`.
Human steps: [release-signing.md](release-signing.md).

## 3. An icon that belongs on a home screen

One flat 108 dp vector was being cropped into a white pill by every Android 8+
launcher. There is now a proper **adaptive icon** (background, foreground inside
the 72 dp safe zone, monochrome layer for Android 13 themed icons), a round
variant, and a pre-API-26 fallback — four files instead of one.

## 4. Smaller download

- R8 minification and resource shrinking are on, with keep rules for the classes
  the plugins reach reflectively (`io.flutter.**`, `audioplayers`,
  `path_provider`, `shared_preferences`).
- The release APK **splits by CPU** (`armeabi-v7a`, `arm64-v8a`, `x86_64`) and
  still produces one universal APK.
- CI also builds an **.aab**, which is what Play actually accepts.

## 5. iOS is declared, not pretended

`ios/` holds an asset folder and no Xcode project — it cannot be built. The
README now says **Android-only for now** and `ios/README.md` explains exactly
what restoring iOS would take. No parent is promised an iPhone build.

## 6. Play readiness written down

[docs/play-families.md](play-families.md): ads, data collection, permissions,
parental gate, "nothing creative is ever locked", audio switches, store assets
and the pre-upload checklist — each item marked as done or still outstanding.

## Still open

| What | Why it is not here |
| --- | --- |
| Urdu voice recordings | Content task (human recordings). Urdu is silent until then. |
| 512×512 listing icon, feature graphic, screenshots | Design assets, not code. |
| Privacy policy URL | Needs hosting; the app collects nothing. |
| iOS build | Needs a Mac, Xcode and an Apple Developer account. |
| Device verification of R8 + adaptive icon | No emulator in this environment; CI proves the build, not the pixels. |

*(The 1.3.0 notes in the sibling file still describe that release.)*
