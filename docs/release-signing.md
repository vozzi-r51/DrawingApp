# Release signing

The release key is **never** in this repository. `android/key.properties` and
every `*.jks` / `*.keystore` are ignored by git, so a leaked clone cannot
produce an update that Play (or a phone) would accept.

## One-time: make a keystore

Run this on your own machine, once, and keep the file and the passwords
somewhere you will still have them in five years. If this key is lost, the app
can never be updated on Play again — a new package name is the only way back.

```bash
keytool -genkeypair -v \
  -keystore ~/keys/kids-drawing-upload.jks \
  -alias kidsdrawing \
  -keyalg RSA -keysize 2048 -validity 10000 \
  -dname "CN=Kids Drawing, O=Vozzi, C=PK"
```

## One-time: tell Gradle about it

Create `android/key.properties` (it is git-ignored):

```properties
storePassword=…
keyPassword=…
keyAlias=kidsdrawing
storeFile=/absolute/path/to/kids-drawing-upload.jks
```

`android/app/build.gradle.kts` reads that file. When it is missing, the release
build falls back to the debug key **and prints a warning** — fine for
`flutter run --release` on a laptop, refused by Play. CI never relies on the
fallback: it writes its own `key.properties` before building and then proves
the artefact is signed with that key, not the debug one.

## Every release

```bash
flutter build appbundle --release     # what Play wants
flutter build apk --release           # sideloading / testing
```

The bundle lands in `build/app/outputs/bundle/release/app-release.aab`. The APK
splits by CPU (`armeabi-v7a`, `arm64-v8a`, `x86_64`) plus one universal APK.

## In CI

`.github/workflows/build-apk.yml` generates a **throwaway** keystore on every
run, writes `android/key.properties`, builds the bundle and both APKs, then
checks the signature with `keytool -printcert`. That proves the signing path
works without ever storing a real key in the repository.

To publish from CI later, add these repository secrets and swap the throwaway
keystore for them:

| Secret | Contents |
| --- | --- |
| `KEYSTORE_BASE64` | `base64 ~/keys/kids-drawing-upload.jks` |
| `KEYSTORE_PASSWORD` | store password |
| `KEY_PASSWORD` | key password |
| `KEY_ALIAS` | `kidsdrawing` |

## Play App Signing

Upload with **Play App Signing** enabled (the default for new apps). Google
keeps the app signing key; the key above becomes the *upload* key, which is
replaceable — so a lost upload key costs a support request, not the app.
