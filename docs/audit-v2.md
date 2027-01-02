# Kids Drawing — Repository Audit & Migration Plan (v2)

Response to the Master Product & Engineering Prompt, §21.
**No product code was written for this document.** Everything below was read out
of the repository at commit `4f97a4a` (branch `arena/3448897a-drawingapp`).

Where the master prompt states a fact about the repository, §A.4 checks it
against the actual code. Three of those claims are wrong and are corrected here,
as instructed by §3 ("Do not invent repository functionality").

---

## A. COMPLETE REPOSITORY AUDIT

### A.1 Size

| Area | Files | Lines |
| --- | --- | --- |
| `lib/` (all Dart) | 61 | 20,866 |
| — of which `lib/vector/` (SVG colouring engine) | 17 | 4,383 |
| `test/` | 31 | 5,100 |
| **test cases** (`test(` + `testWidgets(`) | — | **273** |
| `tool/` (Python generators) | 8 | 2,082 |
| `docs/` | 25 | 4,637 |
| `ci-assets/` (base64, decoded by CI) | — | 15 MB |

`ci-assets/` breakdown: **art 1.4 MB** (40 colouring pages + 24 story images),
**audio 11 MB** (5 voice packs + music), **avatars 2.5 MB** (5 characters),
**fonts 1.1 MB** (Fredoka ×3 + Noto Nastaliq Urdu).

### A.2 Dependencies (`pubspec.yaml`)

| Package | Version | Needed after v2? |
| --- | --- | --- |
| `audioplayers` | ^6.1.0 | **Only if** we keep tap sounds (see G.6) |
| `shared_preferences` | ^2.3.0 | Yes — language, sound, picture index |
| `path_provider` | ^2.1.4 | Yes — the pictures folder |
| `flutter_lints` (dev) | ^3.0.0 | Yes |

No network, database, state-management or image package. The dependency
surface is already small and healthy.

### A.3 Content inventory (actual, counted)

40 colouring pages, `/assets/art/pages/<id>.png`, all 1024×1024 line art,
one category each:

| Category | Pages | Keep in v2? |
| --- | --- | --- |
| `space` | 7 | ✔ Space |
| `animals` | 4 | ✔ Animals |
| `scenery` | 4 | ✘ no named category |
| `patterns` | 4 | ✔ Patterns (the 4 "simple" pages) |
| `birds` | 3 | ✔ Birds |
| `jungle` | 3 | ✘ no named category |
| `fairies` | 3 | ✘ no named category |
| `superheroes` | 3 | ✘ no named category |
| `machines` | 3 | ✔ Machines |
| `food` | 3 | ✘ no named category |
| `sea` | 3 | ✔ Sea |
| **total** | **40** | **24 in, 16 orphaned** |

Also present: 4 pages flagged `quick: true` (apple, fish, house, flower —
`kQuickPages`, today's "Quick Colour" row), 24 story illustrations, 21 vector
animal recipes (SVG, drawn by code), 5 avatar PNGs, 5 voice packs + music.

**This is the single most important content finding.** The master prompt names
six categories (Animals, Birds, Sea, Machines, Space, Patterns) — that covers
**24 of 40 pages**. The other 16 (jungle animals, scenery, fairies,
superheroes, fruit/food) belong to no named category, and §5 forbids silently
losing artwork. See **Decision D1**.

### A.4 The master prompt vs. the actual repository

| Prompt claim | Repository reality | Verdict |
| --- | --- | --- |
| "Preserve 40 existing 1024×1024 pages" | 40 pages, all 1024×1024 | ✔ |
| "The four existing simple pattern pages" | `pattern-cogs/mandala/quilt/tiles` | ✔ |
| "Three fixed brush sizes using kBrushSizes" | `kBrushSizes` in `main.dart`, 3 values, already used | ✔ |
| "Isolate-based bucket fill" | `canvas_fill.dart` (106 lines), runs fill off the UI isolate | ✔ |
| "Preserve l10n.dart" | 101 keys, `t()` / `tIn()`, Urdu + English | ✔ |
| "CI: analyze, tests, signed APK/AAB, INTERNET gate, version lockstep" | all five present in `build-apk.yml` (15 steps) | ✔ |
| "Correct Android adaptive icon assets" | vector adaptive icon + monochrome layer exist | ⚠ **partial** — see A.6 |
| "Coordinated splash screen" | `launch_background.xml` is the **untouched Flutter template** | ✘ to build |
| "~40 obsolete tests will be deleted" | **273 test cases** across 31 files | ✘ **7× more than stated** |
| "~10–14k lines deleted" | total `lib/` is 20.9k, so 10–12k is realistic | ✔ |
| Landscape-first | manifest `sensorLandscape` + `main()` sets landscape | ✔ (and it is the #1 complaint) |

### A.5 Architecture as it exists

```
main.dart (376)
 ├─ main(): forces landscape, loads AppSettings → PlayerStore → ArtworkFiles → ProgressStore → AudioService
 ├─ KidsDrawingApp: MaterialApp, Directionality from language, text-scale clamp
 │    home: onboarded ? AppShell : OnboardingScreen   ← onboarding is a gate in front of everything
 └─ AppShell: bottom nav (Stories / Art Lab / Learn / Quick Colour) + extendBody

home.dart (758)  menu of 9 _MenuTile cards + _TodayCard + _IslandsTile
 ├─ designs_screen.dart (374)   → 40 pages, 11 categories, tap → PageColouringScreen
 ├─ colouring.dart (88)         → Quick Colour: 4 simple pages
 ├─ art_library.dart (394)      → kArtCategories(11) + kColouringPages(40)
 ├─ island_screen.dart (460) / world_map_screen.dart (325) / islands.dart (473) / island_art.dart (289)
 ├─ skills_data.dart (708) + skills_screen.dart (278)   ← 50 Art Lab skills
 ├─ stories_data.dart (366) + stories_screen.dart (264)
 ├─ games.dart (3071) + learning.dart (192)
 └─ badges_screen.dart (173) / daily.dart (159) / parent_report.dart (192)

drawing_canvas.dart (705) + canvas_fill.dart (106) + art_files.dart (98)   ← THE KEEPERS
lib/vector/ (17 files, 4383) → SVG parse, region fill, recipes, gallery
theme3d.dart (467)            → soft-3D cards, island colour map
design/tokens.dart (274) + design/responsive.dart (170) → a SECOND design system
```

State is three singletons:

| Store | Lines | Holds | Problem |
| --- | --- | --- | --- |
| `AppSettings` | ~70 | language, `voiceOn`, `musicOn`, `musicVolume`, `ageMode` | v2 wants only language + sound |
| `PlayerStore` | ~140 | onboarding flag, avatar id, child name, unlocks | all of it disappears in v2 |
| `ProgressStore` | ~250 | `skillStars`, `pageSteps`, `storyPage`, **`artworks`**, **`gallery`**, `dailyStreak`, `dayKey`, `saveArtwork`, `deleteArtwork`, `deleteDrawing` | five unrelated concerns in one class |

### A.6 Android configuration, as found

- Manifest: `android:screenOrientation="sensorLandscape"`, label *Kids Drawing*,
  icon `@mipmap/ic_launcher`. Release manifest requests **no permission**
  (debug/profile manifests add INTERNET for dev — correct, and the CI gate
  checks the merged *release* APK).
- Launcher icon: `mipmap-anydpi-v26/ic_launcher.xml` → adaptive icon, background
  `#FFF3E0`, vector foreground = **five coloured paint dots**, plus a monochrome
  layer. It is *not* the pencil mascot the master prompt describes.
- **Gap:** there are no PNG mipmaps (`mipmap-hdpi`, `-xhdpi`, …). Only
  `mipmap-anydpi`. On API < 26 launchers a vector icon can render blank or
  fall back badly. v2 must add real PNG densities.
- Splash: template file, plain white, no branding, no icon.
- `applicationId com.vozzi.kidsdrawing`; `minSdk/targetSdk` come from the Flutter
  defaults (not pinned in `build.gradle` — worth pinning, see G.1).

### A.7 Two string systems, two design systems

- `l10n.dart` (101 keys, keyed) **and** `ui_strings.dart` (222 lines, an
  English→Urdu map for literal English strings inside activity screens).
  Two ways to say the same thing; v2 must pick one (the keyed map).
- `theme3d.dart` (3D depth cards, island accents) **and** `design/tokens.dart`
  (`Palette`, `Space`, `TypeScale`). New screens already mix both.

### A.8 Strengths worth protecting

1. `drawing_canvas.dart` + `canvas_fill.dart`: smooth strokes, eraser, three
   brush sizes, **bucket fill with fill-undo** (fills are rasterised into a
   layer so a later brush stroke does not destroy them), isolate-based fill.
   Tested by `canvas_taps_test.dart` (159) and `artwork_save_test.dart` (201).
2. `art_files.dart`: PNGs written to the app documents folder, atomic-ish
   `write/read/delete/ids()`; `diagnostics.dart` already round-trips a write.
3. 40 pages of consistent line art + 8 generator scripts that reproduce them.
4. Keyed l10n + two bundled fonts + text-scale clamping.
5. A 15-step CI pipeline that already proves: no INTERNET permission, version
   lockstep, signed release, release signature ≠ debug key, APK/AAB sizes.

---

## B. EXISTING ARCHITECTURE ASSESSMENT

**What is good:** the technical core (canvas, fill, file storage) is genuinely
solid and well-tested. The problem is never the engine — it is the product
wrapped around it: nine menu tiles, three stores, two string systems, two design
systems, seven "sections", a curriculum, a games arcade, a story book, a world
map and an unlock chain. That is why the app feels locked and text-heavy: it is
not one product, it is six products sharing an icon.

**What is fatal for ages 3–7, in order:**

1. **Unlock chain** (`PlayerStore`): stories and learn need finished pages first.
   A child meets closed doors on launch. → R1.
2. **Onboarding gate** (`onboarding.dart`, 431 lines) in front of the first
   drawing. → §4/§1.
3. **Home is text** (`home.dart` 758 lines, 9 tiles with subtitles). → R4.
4. **Landscape-only.** → R2.
5. **Three visual languages** (emoji 230 chars in 19 files, vector art, 3D cards).
6. **Reward mechanics** (stars 217 lines, badges 173, daily 159) — compliance,
   not creativity. → R6.
7. **Duplicated artwork storage**: `ProgressStore.artworks` (PNG files) and
   `ProgressStore.gallery` (vector stroke JSON inside prefs) — two galleries,
   two delete methods. My Pictures must be one store.
8. **Duplicated journeys**: the 12-step adventure bar and the 7-island map bar.
   (Open PR #39 patches this; v2 deletes both.)

**Structural risk:** 273 tests pin this vocabulary. Deletion is cheap; the test
churn is the real cost, and it must be paid deliberately, not blindly (§14).

---

## C. PRESERVATION AND DELETION PLAN

### C.1 Preserve (no rewrite)

| Keep | Why |
| --- | --- |
| `drawing_canvas.dart`, `canvas_fill.dart` | proven engine; only the toolbar around it changes |
| `art_files.dart` | correct file storage; extend, do not replace |
| `art_library.dart` data (40 pages) | artwork is good; only the category map changes |
| `assets/art/pages/*` + `tool/pages/*.py` | 40 pages + reproducible generators |
| `l10n.dart` mechanism, both fonts | keyed strings, Nastaliq |
| `.github/workflows/build-apk.yml` | 15 steps, all five gates |
| `docs/privacy-policy.md`, `docs/store/*`, `test/release_test.dart` | release evidence (needs a new icon + screenshots) |
| `design/tokens.dart`, `design/responsive.dart` | the seed of the new design system |

### C.2 Delete (with line cost)

| Delete | Files | Lines | Tests lost |
| --- | --- | --- | --- |
| 50 Art Lab skills | `skills_data.dart`, `skills_screen.dart` | 986 | `skills_test` (81) |
| 10 games + levels | `games.dart` | 3,071 | `levels_test` (64) |
| Stories + art | `stories_data.dart`, `stories_screen.dart`, 24 images | 630 + 0.4 MB | — |
| Letters/numbers | `learning.dart` | 192 | — |
| World map + islands | `islands.dart`, `world_map_screen.dart`, `island_screen.dart`, `island_art.dart` | 1,547 | `islands_test` (376) |
| 5 characters + dialogue | `characters.dart`, `avatar_animation.dart`, `dialogues.dart`, avatar PNGs | 1,297 | `content_test` (70) |
| Voices + music | `audio_service.dart` (voice half), `voice_policy.dart`, 11 MB assets | 253 | — |
| Stars / badges / daily | `badges.dart`, `badges_screen.dart`, `daily.dart`, star fields | 549 | `badges_test` (101), `daily_test` (63) |
| Parent statistics | `parent_report.dart` | 192 | `parent_report_test` (51), `parent_report_urdu_test` (156) |
| Unlock chain + adventure | `profile.dart` (`kAdventure`, `unlockedSections`), `_TodayCard` | ~200 | `adventure_path_test` (149) |
| Landscape | manifest line + `main()` SystemChrome block | ~6 | — |
| Onboarding gate | `onboarding.dart` | 431 | parts of `phase1_child_blocking_test` (180) |
| **Subtotal** | | **≈ 9,300** | **≈ 1,150 test lines** |

Plus replacement work: `theme3d.dart` (467) is retired in favour of the new
tokens; `home.dart` (758) is rewritten; `app_state.dart` (429) is replaced by
two small stores. Total `lib/` goes from **20.9k → roughly 6–7k lines**.

Naming the real numbers, as §14 requires: **≈ 9,300 lines of product code and
≈ 1,150 lines / ≈ 90 test cases are deleted intentionally**, not lost by
accident. The master prompt's "10–14k / ~40 tests" is directionally right on
lines and wrong on tests — the true figure is ~7× the stated test count.

### C.3 Replace (not delete, not keep)

| Today | Becomes |
| --- | --- |
| `theme3d.dart` + `design/tokens.dart` | one `design/` system (colour, type, space, cards, buttons) |
| `app_state.dart` singles | `SettingsStore` (language, sound, parent gate) + `PicturesStore` (one PNG index) |
| `home.dart` | new Home (§E.1) |
| `designs_screen.dart` + `colouring.dart` | one Colour flow: categories → pages → canvas |
| `ui_strings.dart` | deleted; every literal moves into `l10n.dart` keys |
| launcher icon + splash | new pencil-mascot identity (PNG densities + adaptive + splash) |
| `docs/*` (25 files) | 3 files: this audit, `docs/product.md`, `docs/release.md` |

### C.4 Migration sequence (dependency-safe)

1. Freeze: close/abandon open PR #39 (it edits two files v2 deletes).
2. Land the **new** foundation first (tokens, stores, Home, portrait) behind no
   flag — then delete. Deleting first leaves the app unable to compile for the
   whole phase, which makes every CI run meaningless.
3. Delete one cluster at a time, each with its tests, each a green CI run.
4. Only then rewrite the tests that describe surviving behaviour.
5. Re-cut store assets (icon, feature graphic, screenshots) last, once the UI
   is final.

---

## D. PROPOSED NEW ARCHITECTURE

```
lib/
  main.dart                  portrait lock, two stores loaded, runs App
  app.dart                   MaterialApp + Directionality + text-scale clamp
  store/
    settings.dart            language, sound, parent-gate state  (≈90 lines)
    pictures.dart            one index of PNG files               (≈140 lines)
  data/
    pages.dart               categories → pages (from art_library, 6–8 cats)
    strings.dart             = today's l10n.dart, single source of truth
  design/
    tokens.dart              colour, type, space, radii, motion
    components.dart          BigCard, RoundSwatch, ToolButton, ParentGate
  screens/
    home.dart                mascot + DRAW + COLOUR + pictures strip + ⚙
    draw_screen.dart         canvas + toolbar
    colour_categories.dart   6–8 icon cards
    colour_pages.dart        thumbnails
    colour_canvas.dart       page + fill/brush/eraser/undo + save
    gallery.dart             My Pictures
    parent_sheet.dart        language · sound · delete all · policy · version
  canvas/
    drawing_canvas.dart      KEPT (705)
    canvas_fill.dart         KEPT (106)
    art_files.dart           KEPT (98), extended with deleteAll
assets/
  art/pages/*.png            KEPT (40)
  mascot/pencil-wave.png, pencil-happy.png     NEW (pixel, 8× nearest)
  fonts/*                    KEPT
```

Rules for the architecture: no navigation stack deeper than 3; no singleton
that knows about another feature; no string outside `strings.dart`; no colour
outside `tokens.dart`; no emoji as an icon.

**Data model (one picture):**

```dart
class Picture { final String id; final File file; final DateTime saved; }
// name: pic_<epochMs>_<4 hex>.png — sortable, collision-safe, no overwrite
```

`PicturesStore` rebuilds its index by listing the folder on launch, so a
corrupted preference file can never lose a picture. Gallery shows the index;
delete removes file + index entry; delete-all goes through the parent gate.

---

## E. UI/UX IMPLEMENTATION PLAN

### E.1 Home — 360×740dp reference

| Element | Spec |
| --- | --- |
| Mascot | pencil, 96 dp, top centre, wave loop 2 s, ±3° rotate |
| DRAW card | 100% width × 240 dp, radius 32, accent `#E85F3C`, pencil icon 64 dp + one word |
| COLOUR card | 100% width × 240 dp, accent `#7A5AF8`, palette icon 64 dp + one word |
| Pictures strip | 72 dp tall, 5 thumbnails 56 dp, radius 12, tap = My Pictures |
| ⚙ | 44 dp hit area, corner, 40% opacity |
| Background | paper `#FFFBF3`, no gradient, no decoration |
| Total taps to canvas | **1** (tap DRAW) — better than the required 2 |

No bottom navigation bar. No cards other than these. Nothing scrollable on a
740 dp screen (verified by a test that asserts no `Scrollable` on Home at
360×740 — see F.3).

### E.2 Draw

Canvas fills the screen above a 128 dp toolbar. Toolbar = 2 rows:
row 1: 6 swatches × 2 pages (12 colours, 56 dp, 8 dp gap, selected = 3 dp white
ring + 2 dp ink outline); row 2: brush · eraser · bucket · undo · sizes
(3 dots). Back = 56 dp with a 2-button confirm ("Keep drawing" / "Leave").
Save = 72 dp green button, persistent. Save shows the happy mascot for 800 ms
only after `ArtworkFiles.write()` returns true.

### E.3 Colour

Level 1: 2×3 or 2×4 grid of cards, 150 dp tall, icon 72 dp, one word.
Level 2: 2-column thumbnails, 160 dp wide, white page on paper card, no labels.
Level 3: page fills 100% width with `InteractiveViewer` **off** (no pinch-zoom:
it fights a child's finger); bucket is the default tool, brush/eraser secondary.

### E.4 Design system v2

- Palette: paper `#FFFBF3`, ink `#3A2B20`, 8 accents (draw x2, colour x6) all
  ≥ 4.5:1 against white for text, ≥ 3:1 for large icons.
- Type: Fredoka for English (600/700 only), Noto Nastaliq Urdu for Urdu with
  `height: 2.0` and 10% extra leading — the current clipping risk is line
  height, not font choice.
- Radii 16/24/32; elevation: one soft shadow, never two; motion 120–200 ms,
  nothing looping except the mascot's wave.
- Icons: a small hand-built vector set (12 glyphs), replacing all 230 emoji
  characters. No third-party icon font (keeps the APK small and the style
  consistent).

### E.5 Branding

Pencil mascot = the icon. Adaptive foreground = pencil head at 62% inside the
72 dp safe zone on `#FFF3E0` (keep the existing safe-zone geometry, replace the
art). Export PNG mipmaps at 48/72/96/144/192 dp **and** the vector adaptive
layers. Splash = paper background + 160 dp pencil, drawn as a vector
`launch_background` (no bitmap, no async window). Store icon 512 and feature
graphic 1024×500 regenerated from the same source script.

---

## F. TESTING AND CI MIGRATION PLAN

### F.1 The 273 existing cases, by fate

| Fate | Files | Cases (approx) |
| --- | --- | --- |
| **Delete** (test deleted products) | skills, games/levels, islands, badges, daily, parent_report ×2, content/characters, adventure_path, guided_colour, phase1_child_blocking | ~1,200 lines / ~110 cases |
| **Keep** (surviving behaviour) | canvas_taps, artwork_save, gallery, art_test, urdu, release_test, store_assets, phase4_release | ~900 lines / ~55 cases |
| **Rewrite** (same intent, new UI) | widget_test, design_system_test, components_test, phase2_device_test, phase3_language_test, device_check_test | ~1,500 lines / ~70 cases |
| **Added** (new product) | new files listed in F.3 | ~25 cases |

### F.2 CI changes

Keep every existing step. Add three:

1. **Portrait gate** — a test asserting `AndroidManifest.xml` has
   `screenOrientation="portrait"` and `main.dart` contains no landscape
   orientation constant. (A grep-level test; cheap, and it stops the exact
   regression that happened last week.)
2. **Asset manifest gate** — every `assets/` entry in `pubspec.yaml` exists on
   disk after the decode step, and no entry points at the deleted story/avatar/
   audio folders.
3. **Emoji gate** — fail if any emoji appears in a `lib/` string that is used as
   an icon (whitelist: none). Prevents relapsing into §7's "no emoji icons".

Remove from the decode step: 11 MB audio, 2.5 MB avatars, 0.4 MB story art.
Build gets faster and the APK smaller (expect ~65 MB → under 30 MB — the 40
pages are the bulk that stays).

### F.3 New tests (product-level)

- `home_test`: DRAW and COLOUR are the only two cards; tap DRAW reaches the
  canvas in **one** tap; → tap COLOUR reaches categories; ⚙ requires the gate.
- `home_layout_test`: no `Scrollable` on Home at 360×740; every tap target
  ≥ 72 dp (walks the widget tree and measures).
- `draw_test`: stroke, eraser, bucket, undo ×20, size change, colour change,
  save writes a real file, back-confirm keeps the drawing on "Keep drawing".
- `colour_test`: category → page → fill → save; every page reachable; no page
  shows a lock or a count.
- `pictures_test`: index survives restart, delete removes the file, delete-all
  clears everything, corrupt PNG does not crash the gallery, empty state shows.
- `parent_test`: gate blocks a wrong answer, language switch flips RTL live,
  sound pref persists, delete-all asks first.
- `l10n_test`: every key has both languages; no key is unused; no English
  literal in a screen widget (walk `lib/screens/`).
- `nastaliq_test`: widest Urdu label at 360 dp with textScale 1.3 does not clip
  (measures `RenderParagraph` overflow).

### F.4 Honest limits

There is **no Flutter SDK in this sandbox**. Every claim about compiling,
testing or building must come from a CI run, quoted with its run id. Local
`dart format` / `flutter test` are impossible here; I will never report them.

---

## G. RISKS AND UNRESOLVED QUESTIONS

| # | Risk | Severity | Mitigation |
| --- | --- | --- | --- |
| G.1 | `minSdk` is not pinned in `build.gradle` (Flutter default). Vector-only launcher icon can render blank on API < 26. | High (visible on old phones) | Pin `minSdk`/`targetSdk`, add PNG mipmap densities |
| G.2 | Nastaliq clipping at large system font scale | High (Urdu users) | `height: 2.0`, clamped text scale, `nastaliq_test` |
| G.3 | 16 of 40 pages have no category in the 6-category model (**D1**) | Blocks P4 | Owner decision, §D |
| G.4 | The vector animal library (17 files, 4.4k lines, 21 SVG animals, real region fill) is a third colouring engine. Keep or cut? | Medium | **D2** |
| G.5 | Delete-first vs build-first ordering; a half-deleted tree cannot be tested | Medium | Build foundation → delete in clusters (§C.4) |
| G.6 | Sound on/off with **no sounds** is a dead switch. Either keep a few soft UI sounds (`audioplayers` stays) or drop the switch | Medium | **D3** |
| G.7 | No illustrator: mascot, 12-glyph icon set and splash must be **procedural** (Python/vector) | Medium | Script + review; say so, never imply hand art |
| G.8 | ~110 cases deleted; coverage of real behaviour must not drop with them | Medium | F.3 replaces them, one-for-one on surviving features |
| G.9 | PR #39 is open and edits `home.dart` + `islands.dart`, both deleted here | Low | **D4** — close it |
| G.10 | Store listing, screenshots, feature graphic all show the old app | Medium | Re-cut in P5 |
| G.11 | Owner blockers survive any redesign: device pass, keystore, hosted policy | High (release) | Unchanged; stay in `docs/ship-checklist.md` |

### Decisions genuinely requiring owner approval

**D1 — Categories (blocks P4).** Six named categories hold 24 of 40 pages.
Options: **(a)** six cards + a seventh "More" card for the 16 leftovers
(recommended — nothing lost, still icon-only); **(b)** drop the 6-category rule
and use the 11 existing categories (familiar but 11 cards is a lot for a child);
**(c)** cut the 16 pages (art lost — not recommended).

**D2 — The vector animal library.** 21 animals drawn as SVG, filled by region —
the crispest colouring content in the repo, but a second engine. **(a)** move to
`assets/` as 21 more pages under Animals/Birds + delete the engine (recommended:
one engine, 61 pages); **(b)** keep the engine as a fourth screen; **(c)** delete
all 21.

**D3 — Sound.** **(a)** keep `audioplayers` with 3 soft sounds (tap, fill, save)
and the switch; **(b)** delete audio entirely and the switch with it
(recommended if silence is acceptable — it is honest and 11 MB smaller).

**D4 — PR #39.** Close it as superseded (recommended), or merge it first so the
branch history reads as "then we replaced it".

**D5 — Language default.** Device language, or always Urdu in Pakistan, or
always English. (Recommendation: device language, fall back to English.)

---

## H. P1 IMPLEMENTATION SCOPE (proposal, not started)

**P1 = portrait + foundation + deletion + mascot.** No new Home, no new canvas
UI. The app must compile and run at the end of P1 with a Home that is a
placeholder pointing at the new structure — visible, not broken.

In scope:

1. `main.dart`: portrait lock; keep the safe startup steps; load only the two
   new stores.
2. `store/settings.dart`, `store/pictures.dart` — new, small, tested.
3. `design/tokens.dart` — v2 palette/type/space/motion; `components.dart` with
   `BigCard`, `RoundSwatch`, `ToolButton`, `ParentGate`.
4. Delete in clusters with their tests: skills, games, stories, learning, map,
   avatars, voices, badges, daily, parent report, adventure/unlocks, onboarding.
5. `canvas/` folder: move (not rewrite) `drawing_canvas.dart`,
   `canvas_fill.dart`, `art_files.dart`; extend `art_files` with `deleteAll()`.
6. Manifest portrait + `minSdk` pinned; `pubspec.yaml` assets pruned to
   `art/pages` + `fonts` + `mascot`; story/avatar/audio decode steps removed
   from CI.
7. `tool/mascot/make_pencil.py` → `pencil-wave.png`, `pencil-happy.png` at
   32×32 ×8; new adaptive foreground, monochrome layer, PNG mipmaps, vector
   splash.
8. New `test/` baseline: canvas keeps its tests, `pictures_test`,
   `portrait_test`, `asset_manifest_test`; delete the obsolete ones.
9. CI green, then the phase report.

Explicitly **not** in P1: the new Home design, the draw toolbar, the colour
flow, My Pictures UI, parent sheet UI, store screenshots. Those are P2–P5 and
wait for approval each time.

Expected end state of P1: `lib/` ≈ 12k → ~7k lines after P1's deletions, app
opens portrait, mascot visible, nothing locked, CI green, ~90 test cases gone
and ~20 new ones in.

---

## Owner actions right now

1. Answer **D1–D5** (five lines).
2. Say "P1 approved" (or edit the scope above).
3. Optional: confirm the app name stays *Kids Drawing*.

Nothing is deleted, renamed or merged until then. PR #39 is still open and
unmerged.
