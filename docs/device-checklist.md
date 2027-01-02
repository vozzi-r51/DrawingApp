# Before you ship: check it on a real phone

CI proves the build compiles, the tests pass, the APK/AAB is signed and the
fonts are inside the package. It cannot prove the app *works* on a handset.
These are the things that only a device can answer, in the order that costs
the least time to catch a real problem.

**Fastest first step:** open the app → parent gate → **Check this device**.
Five ticks means fonts, the picture folder, saved settings, sound and the
bucket fill all work on this handset with this build. A red line names what
failed. If any line is red, stop and send me the screenshot — the rest of this
list will not go better.

## 1. It opens and it is signed

- [ ] Install the **release** APK (not debug): `adb install -r app-release.apk`.
- [ ] App icon: a proper rounded icon, not a white square with a shrunken
      picture inside it. Long-press the icon and open the app info: the icon
      should still look right in the circle/squircle the launcher uses.
- [ ] Android 13+: long-press the icon → **themed icon** appears (this is the
      monochrome layer).
- [ ] Launch: no white flash longer than a moment, no crash.

## 2. Urdu is really Urdu

- [ ] Parent area → language → **اردو**.
- [ ] Home, a game, the Art Lab and the parent area: every label is Urdu, and
      the letters join and hang correctly (**Nastaliq**, not a plain Naskh).
- [ ] No Urdu line is cut off top or bottom in cards, buttons and chips
      (Nastaliq descenders are the usual casualty).
- [ ] The layout flips right-to-left, but the **drawing canvas does not**:
      draw an arrow pointing right — it must point right.
- [ ] Switch back to English: everything returns, nothing stays mirrored.

## 2b. The world map

- [ ] Home → **Explore the islands**: seven islands, one open. Dots on the home
      card match the ones on the map.
- [ ] Every silhouette is readable at arm's length and no two look alike
      (castle, owl-tree, greenhouse, cogs, book-hill, rocket, workshop).
- [ ] A locked island: tapping it explains *which* island opens it, and does
      not open anything else.
- [ ] Open **Colour Kingdom** → its path lists real pages; a step you have
      finished shows a tick; the "next" card opens the same page the tile does.
- [ ] **Studio** at the bottom of the map opens the canvas with every island
      still locked (nothing creative is ever locked).
- [ ] In Urdu: island names fit under their circles without clipping, and the
      path tiles on a page are right-aligned.
- [ ] The map is a landscape board: four islands on the top row, three on the
      bottom, all visible without scrolling on a normal phone. On a very short
      landscape screen (under ~230 dp of map height) the second row may need a
      short scroll — check the studio door never covers it.
- [ ] Rotating the phone never turns the app portrait (it is landscape-only),
      and the map does not jump or clip when the phone is turned 180°.

## 3. Drawing and filling

- [ ] Brush: a **single tap** leaves one dot.
- [ ] Brush: a drag leaves a smooth line that follows the finger.
- [ ] Eraser: a tap erases a dot; a drag erases a line.
- [ ] Stamp: a tap places exactly **one** stamp; a tap that slips does not
      place two.
- [ ] Bucket: a tap fills the region; a **swipe** does not flood the page.
- [ ] Bucket on a high-DPI phone (most modern ones): the colour edges are
      sharp, not soft or blurry, and the fill does not leak through line art.
- [ ] Undo after a fill puts back what the fill swallowed.
- [ ] Save: the picture in Gallery looks exactly like the screen.

## 3b. The generated pages (Shape Island's Patterns, Space Galaxy)

- [ ] Shape Island → the four Pattern pages appear on its path and open.
- [ ] Space Galaxy → the four new space pages appear and open; the ringed
      planet's ring disappears behind the planet rather than crossing it.
- [ ] Bucket-fill a quilt triangle, a cog tooth, a mandala petal and a window
      tile: the colour stays inside and never leaks into the neighbour. Lines
      are 12 px at 1024 — on a small phone they must still be thick enough to
      stay inside.
- [ ] Zoom/pinch if the colouring screen allows it: at full zoom-out the thin
      diagonal of a quilt block should still be a line, not a grey smear.

## 4. Nothing is lost

- [ ] Save three pictures, force-stop the app, reopen: all three are there.
- [ ] Upgrading from an older install (if you have one): old pictures still
      appear, and the app does not slow down opening.
- [ ] Colour a vector page, press back **without** Save, reopen the page: the
      colouring is still there (autosave).
- [ ] Airplane mode: everything still works — drawing, saving, story narration.

## 5. Sound behaves like a guest in the house

- [ ] Music starts quietly on Home.
- [ ] A friend's line plays; music dips under it and comes back.
- [ ] Press Home (app to background): **everything goes silent**.
- [ ] Come back: music resumes, no double-playback, no stutter.
- [ ] Urdu mode: the friend is silent (no English clip under Urdu text).
- [ ] Parent area → voice off: silence everywhere, music unchanged.

## 6. The slow-phone pass

- [ ] On the oldest phone you can find: Home opens in about a second.
- [ ] Ten saved pictures: Gallery scrolls without stutter.
- [ ] A full-page bucket fill: the spinner appears briefly, the UI does not
      freeze, and the fill lands where the finger was.
- [ ] Battery: ten minutes of drawing does not heat the phone noticeably.

## 7. Report back

Send: phone model + Android version, which box failed, and a screenshot.
Anything red on this list is a release blocker; anything odd but not listed is
worth mentioning anyway — a child will find it.
