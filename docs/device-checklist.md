# Before you ship: check it on a real phone

CI proves the build compiles, the tests pass, the APK/AAB is signed and no
permission is requested. It cannot prove the app *works* on a handset. These
are the things only a device can answer, in the order that catches a real
problem fastest. **Portrait only** — if a screen rotates, that is a bug.

## 1. It opens, and it is signed

- [ ] Install the **release** APK: `adb install -r app-release.apk`.
- [ ] The launcher icon is the pencil mascot, on cream, readable inside the
      circle / squircle / rounded square your launcher uses.
- [ ] Android 13+: long-press the icon → themed icon appears (monochrome layer).
- [ ] Launch: the splash shows the pencil on paper, then Home. No white flash
      longer than a moment, no crash.
- [ ] App info → **Permissions: none**.

## 2. Portrait and reach

- [ ] Turn the phone sideways: the app stays portrait.
- [ ] Home at 360×740 dp: the two doors fill the screen, nothing scrolls, both
      thumbs reach both doors.
- [ ] Font size set to the largest in Android settings: nothing clips, Home
      still reaches both doors without scrolling.

## 3. The child's path (the acceptance test)

- [ ] A child who cannot read finds **Draw** without help (A1).
- [ ] One tap on Draw → the canvas. One tap on Colour → the doors.
- [ ] No screen shows more than three large controls (A2).
- [ ] Nothing anywhere is locked (A3).

## 4. Draw

- [ ] A finger drag draws a smooth line; a tap leaves a dot.
- [ ] Eraser rubs out; bucket fills a region in one tap; undo steps back 20×.
- [ ] All three brush sizes feel different.
- [ ] Save → the picture appears in the strip on Home and in My Pictures.
- [ ] Back with a drawing on screen asks first; "Keep drawing" keeps it.
- [ ] Force-stop the app, reopen: the picture is still there.

## 5. Colour

- [ ] Seven doors, each showing a real page, none empty, none locked.
- [ ] A page opens with its line art under the child's colour.
- [ ] Bucket fills a region without leaking through outlines.
- [ ] Filling a page, saving, and reopening from My Pictures shows the colour.

## 6. My Pictures

- [ ] Empty state invites a drawing and its button opens the canvas.
- [ ] Thumbnails are the real pictures, newest first.
- [ ] Delete one asks first; keeping it keeps it.
- [ ] Delete all (parent area) asks first and empties the gallery.

## 7. Parents

- [ ] The gate refuses a wrong answer and accepts 6 + 7.
- [ ] Language → اردو: every screen flips to RTL and no English label remains.
- [ ] Back to English: everything flips back, no restart needed.
- [ ] The parent area has no sound switch (audio was removed with its assets).
- [ ] Privacy policy opens and scrolls; the version matches the APK.

## 8. Urdu, on the real font

- [ ] Home, both doors, and every parent row: no clipped Nastaliq, no
      overlapping diacritics, no line-height collisions.
- [ ] Long lines in the privacy policy wrap instead of clipping.
- [ ] Numbers inside Urdu text are Urdu digits.

## 9. Low-end phone

- [ ] Bucket fill on a big page takes under a second and does not freeze the UI.
- [ ] Ten pictures in My Pictures scroll smoothly.
- [ ] No out-of-memory crash after twenty save/open cycles.

## 10. Sign-off

Write the device, the Android version and the APK size in the release notes,
then tick the first three blockers in `docs/ship-checklist.md`.
