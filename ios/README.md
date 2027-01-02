# iOS — not built yet

This folder is a leftover of `flutter create`: it holds `ios/Runner/` with the
asset catalogue but **no `Runner.xcodeproj`**, no `Podfile` and no iOS project
settings. Nothing here can be built, and the Android app is what ships.

That is a stated decision, not an accident: **Kids Drawing is Android-only for
now.**

## What it would take

1. On a Mac with Xcode: `flutter create --platforms=ios .` (this will restore
   `ios/Runner.xcodeproj` and the Podfile).
2. Add the iOS app icons (`Assets.xcassets/AppIcon.appiconset`) and the
   `1.3.0+` version in Xcode.
3. Check the kid-facing rules again for iOS: Kids Category review has its own
   parental-gate and no-external-link requirements, and the bundle id would be
   `com.vozzi.kidsdrawing`.
4. `flutter build ipa` needs a signing certificate and a provisioning profile
   from an Apple Developer account (99 USD/year).

Until all of that is done, the README says Android-only so nobody promises a
parent an iPhone build that does not exist.
