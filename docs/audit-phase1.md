# Kids Drawing — Phase 1 Project Audit

**Repository:** `vozzi-r51/DrawingApp` · **Package:** `kids_drawing` **1.22.0+26**
**Branch audited:** `arena/3448897a-drawingapp` (base `76930fa`, HEAD `1a81ab8`, 53 commits)
**Date:** 2027-01-01
**Scope:** read-only audit. No source, UI, asset or functionality change was made in this phase.
**Compiler used:** CI only (no Flutter/Dart/JDK in this sandbox). Every statement below is derived
from reading the code, counting it, or inspecting committed assets — nothing is taken from the README.

---

## 0. Verdict

The app is a real, working, unusually well-crafted children's app for its size — but it is currently
**shipping with a blocker that makes most of it unreachable after the first drawing**, and the canvas
loses artwork on save once the bucket tool is used. Both are small, local fixes; nothing about the
architecture prevents them.

**The two things that matter most**

| # | Finding | Effect on a real child |
| --- | --- | --- |
| **P0-1** | The adventure path contains a step (`colour1`) that **no code path ever completes**. The bottom navigation gates Designs / Games / Gallery on it. | After the first drawing, Designs, Games and Gallery are **permanently locked**; Stories, Art Lab (skills) and Learn are unreachable from Home; "Today's adventure" is stuck on one line forever. Most of the product is invisible. |
| **P0-2** | A bucket fill bakes the canvas into a raster layer and **clears the stroke list**; the gallery only serialises strokes. | A coloured-in page saved to the gallery is **blank** (or contains only strokes drawn after the last fill). The child's art is lost while the screen showed it as complete. |

Both defects pass the existing test suite (98 tests green on CI). That is itself an audit finding:
the suite tests the *mechanism* (`complete('colour1')` called directly in a test) but never the
*reachability* (does the app ever call it?).

**Phase 2 progress (2027-01-01):** ✅ **P0-1 fixed** and ✅ **P0-2 fixed**, both merged to `main`
with tests (PRs #21, #22) — Quick Colour now finishes `colour1` (and bucket fills count), and a save
flattens the canvas to one PNG, so the gallery shows exactly what the child saw. P1-14 (CI) is fixed
next: pull requests are validated and a release build can no longer fail silently.

✅ **P2-1 (dead catalogue) fixed (#24):** `lib/catalog.dart` (2,390 lines, 1,440 designs, unreachable
from every screen) and its test are deleted, `material_ui` is no longer a dependency, and the four real
tests that lived in that file (50 skills, 4 stories, 5 friends, clip paths) moved to
`test/content_test.dart`. The app now has **two** direct dependencies: `audioplayers` and
`shared_preferences`. Everything else in this register is unchanged and still stands.

**Severity summary**

| Severity | Count | Examples |
| --- | --- | --- |
| P0 — shipped blocker / data loss | 2 | unlock deadlock, save-loses-fill |
| P1 — serious UX or correctness | 11 | undo can't undo fills, eraser paints white, story 4 narrated with the wrong character's clips, gallery growth unbounded, iOS target is a stub, release APK signed with debug keys, CI does not run on PRs |
| P2 — debt, duplication, drift | 16 | 2,390 lines of dead `catalog.dart` (+ the only reason `material_ui` is a dependency), three parallel i18n mechanisms, `shouldRepaint => true`, docs that describe a different app |
| P3 — polish | 8 | hard-coded 600 px gallery scale, duplicate UI dictionary keys, undiscarded `TextEditingController`, English-only parent area |

**What is genuinely good** (so Phase 2 does not damage it): the vector art engine (path parser, exact
hit-testing, real undo/redo, per-region state, save/restore, pixel tests); the hand-drawn asset set
(32 pages + 24 story pages + 72 human-recorded voice clips); the calm, consistent soft-3D design
language; the "never punish, never fail" game design (10 games × 3 levels, no timers); and defensive
JSON parsing and startup (`_safeStartupStep`) that keep a child from ever seeing a crash.

---

## 1. Method and evidence

* Full import graph of `lib/` computed from source (45 files) — used to prove dead code and layering.
* Every screen, canvas, game, story, skill, badge, settings and storage path read in full or in the
  parts that decide behaviour.
* Counts taken from source, not docs: line counts, clip names in `ci-assets/`, dialogue lines parsed
  per character, skill/badge/game/story inventories.
* Build surface inspected: `pubspec.yaml`, `android/` (AGP 9.3.1, Kotlin 2.4.20, manifest, icons),
  `.github/workflows/build-apk.yml`, `analysis_options.yaml`, `.gitignore`.
* Documentation claims cross-checked against code (`README.md`, `ROADMAP.md`, `docs/*.md`).
* **Not verifiable here:** on-device frame times and memory (no device, no profiler), APK size and
  R8 output (no JDK/Flutter), iOS build (target is a stub, see P1-11). Performance numbers in §10 are
  static estimates from allocation size and work per event, labelled as such.

Useful commands are listed in the appendix so any finding can be re-checked.

---

## 2. Repository inventory

| Area | Reality |
| --- | --- |
| Dart source | **45 files / 18,225 lines** in `lib/` — 28 flat files at the top level, `lib/vector/` (12), `lib/vector/animals/` (4), `lib/vector/illustrations/` (1) |
| Largest files | `games.dart` 3,040 · `catalog.dart` 2,390 (**unused by the app**) · `animal_composer.dart` 1,076 · `dialogues.dart` 980 · `skills_data.dart` 708 · `home.dart` 661 · `animal_recipes.dart` 653 · `drawing_canvas.dart` 573 · `gallery_parent.dart` 573 · `vector_colour_screen.dart` 571 |
| Tests | 17 files / 1,878 lines / 98 cases |
| Assets in VCS | `ci-assets/` only: 134 base64 files, 14 MB on disk → **10.3 MB decoded** (32 pages, 24 story pages, 72 voice clips + 1 music loop, 5 avatars). `assets/` does **not** exist in the repo; the workflow decodes it before building. |
| Tooling | `tool/artwork/` — 4 Python scripts / 1,108 lines (SVG authoring bench, gate, previews) |
| Docs | `README.md` 112, `ROADMAP.md` 26, `docs/*.md` 1,078 lines |
| Platforms | `android/` real · `web/` partial (no icons) · `ios/` **stub, 4 files** |
| Direct dependencies | `audioplayers ^6.1.0`, `shared_preferences ^2.3.0` (`material_ui` was removed with the dead catalogue) |
| Hygiene | 0 `TODO`s in `lib/`, 0 `print`s, analyzer clean, no licence, no CHANGELOG, no `CONTRIBUTING` |

---

## 3. Architecture as it actually is

### 3.1 Structure

```mermaid
graph TD
  M[main.dart<br/>4 × _safeStartupStep] --> A[KidsDrawingApp<br/>AnimatedBuilder · MaterialApp · Directionality · clamped text scale]
  A --> OB{onboarded?}
  OB -- no --> ON[OnboardingScreen]
  OB -- yes --> SH[AppShell]

  SH --> IS[IndexedStack — 5 tabs stay mounted]
  IS --> H[HomeScreen<br/>character header · daily card · adventure card · 5 friend cards]
  IS --> D[DrawScreen]
  IS --> DS[DesignsScreen<br/>32 pages · search · vector card]
  IS --> G[GamesScreen<br/>10 games]
  IS --> GA[GalleryScreen]

  SH -. Navigator.push .-> ST[StoriesScreen] & SK[SkillsScreen] & LE[LearningScreen] &
       CO[ColouringScreen] & PG[ParentSettingsScreen] & VL[VectorLibraryScreen]

  DS --> PCS[PageColouringScreen] --> CV[DrawingCanvas + DrawingCanvasState]
  CO --> PCS
  ST --> CV
  SK --> CV
  D --> CV
  VL --> VCS[VectorColourScreen] --> VAS[VectorArtState]

  CV --> PS[(SharedPreferences<br/>gallery · pageSteps)]
  GA --> PS
  VAS --> PS
  CV --> AS[AudioService] --> AI[audioplayers ×2]
```

* **No layer separation.** All 28 top-level files are a mix of model, data, painter and screen; there
  is no `features/`, `data/`, `domain/` or `widgets/` folder. `home.dart` is imported by nine screens
  purely to reuse `CharacterHeader`, which makes it a de-facto shared-widget module (works, but the
  dependency direction is inverted: leaf screens depend on a screen).
* **State:** four process-wide singletons (`AppSettings`, `PlayerStore`, `ProgressStore`,
  `AudioService`) extending `ChangeNotifier`, plus `VectorArtState` per vector screen, plus
  `ValueNotifier`s in audio. No DI container, no `InheritedWidget`/`AppScope`, no state library. Widgets
  reach singletons directly (`PlayerStore.instance`), so every screen is un-unit-testable in isolation
  and tests must call `SharedPreferences.setMockInitialValues({})`.
* **Navigation:** imperative `Navigator.push(MaterialPageRoute(...))`, no router, no named routes, no
  deep links, no back-stack restoration. Sub-screens are wrapped in a Scaffold by the caller
  (`AppShell._push`) — consistent, but push sites are spread across 8 files.
* **Theme:** `theme3d.dart` (gradients, `Screen3D`, `DepthCard`, `depth()` shadows) — the product's
  visual identity, and the one place where design is genuinely centralised.
* **Audio:** `AudioService` owns one `AudioPlayer` for voice and one for music, ducks music under
  speech, exposes `speakingCharacter` for lip-sync. `_clipFor(category)` maps 12 dialogue categories
  onto 6 recorded clips, so 360 written lines resolve to 72 recorded clips (+24 colour-name clips).
  This is a deliberate, documented compromise, not a bug — but it means most written dialogue is never
  heard, only read as a bubble.

### 3.2 The two drawing engines (the heart of the product)

| | Raster canvas (`drawing_canvas.dart`) | Vector canvas (`vector/`) |
| --- | --- | --- |
| Used by | Draw, Quick Colour, 32 pages, stories, Art Lab | Art Library (20 animals + elephant) |
| Colour regions | flood fill on pixels, tolerance 64 | `Path.contains` hit-test, exact |
| Undo | `strokes.removeLast()` only | full undo/redo edit stack (fill, stroke, clear) |
| Erase | paints **white** | eraser stroke on its own layer |
| Save | strokes → JSON in `SharedPreferences` | fills + strokes → JSON per art id |
| Zoom | none | pinch-zoom + pan |
| Tests | indirect only | pixel + interaction + geometry tests |

The vector engine is the better engine in every dimension except breadth (21 pages vs 56 raster
pages). **Phase 2 should not invent a third canvas; it should promote the vector engine's state model
into the raster canvas** (see §14 and Phase 3).

---

## 4. Feature-by-feature verified status

Legend: ✅ implemented and verifiable · ⚠️ implemented but degraded/buggy · 🚫 claimed but not real

| Feature | Status | Evidence / caveat |
| --- | --- | --- |
| 5 characters with voices, lip-sync | ✅ | `characters.dart`, `avatar_animation.dart`; 5 avatar PNGs decoded from `ci-assets/avatars` |
| 72 scripted bilingual lines per friend (360 total) | ✅ | parsed from `dialogues.dart`: home 4, draw 6, colour 5, fill 4, games 10, stories 10, skills 10, learn 10, praise 5, encourage 4, mistake 2, goodbye 2 |
| Human-recorded voices, no TTS | ✅ | 72 clips, per-character folders; `_clipFor` fallback when a clip is missing |
| Calm music + ducking + parent mute | ✅ | `AudioService`, `applyMusicSettings` |
| Draw: 12 colours, 3 brushes, stamps, eraser, undo, bucket, save | ⚠️ | eraser paints white; undo cannot undo fills; save drops stamps and anything before a fill (§5) |
| Quick Colour (4 first pages) | ⚠️ | works, but completing it **does not tick the adventure step it belongs to** (P0-1) |
| 32 hand-drawn pages, 10 categories, search, guided 3-step colouring | ✅ | `art_library.dart` 32 `id:` entries, 10 `ArtCategory`, `kGuidedColourSteps` + `[3,6,10]` touches |
| Stories: 4 × 6 pages, page-by-page narration, progress | ⚠️ | pages/art complete; **story 4 has no recording and silently plays Noor's story-1 clips** (P1-3) |
| Games: 10, each with 3 levels, no timers | ✅ | `kGameLevels = 3`, all ten games advance/reset levels; no `Timer`/`Future.delayed` anywhere in `games.dart` |
| Art Lab: 50 skills × 3 steps, stars | ✅ | 50 `DrawingSkill`, 8 groups, `kStretchSteps` per group, stars in `ProgressStore` |
| Learn: 8 letters + 10 numbers tracing | ✅ | `kLetters`/`kNumbers`, `_TracePainter`; no correctness scoring (by design) |
| Gallery: save, view, swipe, delete | ⚠️ | view/delete work; **saved content is incomplete after fills/stamps** (P0-2) |
| Badges: 12 trophies | ⚠️ | 12 defined; "whole adventure" is unattainable while P0-1 stands |
| Today's job (offline, date-seeded) + streak | ✅ | `dailyTaskFor` mod-5 on the date; deterministic, offline; often points at a **locked** section (P0-1) |
| Onboarding: name, age, friend, language | ✅ | single profile only, no re-run, no second child |
| Parent gate + settings + report | ⚠️ | gate = 2 s hold + 2-digit addition, English-only text, no lockout; settings contain two dead switches (§9) |
| Adventure path (8 steps, sequential unlock) | 🚫 | **broken at step 2** (P0-1) |
| 1,440 ready-made designs ("Elite" catalogue) | 🚫 | `catalog.dart` exists and is 2,390 lines, but **nothing in `lib/` imports it** — it is dead in the app; only `test/elite_test.dart` uses it |
| Vector Art Engine: elephant + 20 animals | ✅ | 21 pages, 536 colourable parts over 20 animals, 245 kB SVG, 1.6 ms/page; reachable from the Designs screen card |
| Vector library of 500+ | 🚫 | not present (planned; engine is ready for it) |
| iPhone / iOS | 🚫 | `ios/` has 4 files and no Xcode project, `Info.plist` or Podfile — cannot be built |
| Web build | ⚠️ | `web/index.html` + `manifest.json` only; `icons/Icon-*.png` referenced by the manifest are missing |
| Offline / no network / no accounts | ✅ | manifest declares **no permissions at all**; only 3 dependencies; nothing contacts the network |
| Urdu + English, RTL | ⚠️ | three different i18n mechanisms, parent area English-only, no coverage test (§9) |
| Accessibility (labels, text scale) | ⚠️ | text scaling clamped 0.9–1.3; colour swatches have `Semantics`; most widgets have no labels |

---

## 5. Canvas and colouring deep audit

`DrawingCanvasState` is ~480 lines and is the single most exercised code in the app (Draw, Quick
Colour, all 32 pages, all 24 story pages, all 50 skills). What it actually does:

| Behaviour | Code | Assessment |
| --- | --- | --- |
| Stroke capture | `_down`/`_move` append to `CanvasStroke` | fine; no point throttling, so a 5-second scribble can add **thousands** of points (see save size) |
| Repaint | `_StrokesPainter.shouldRepaint => true` (`:572`) | repaints the whole canvas every frame and on **every** ancestor rebuild — the single cheapest perf win available |
| Bucket fill | `_bucketFill` (`:136`): rasterise full canvas → `toImage(w,h)` → `toByteData(rawRgba)` → flood fill → `decodeImageFromPixels` → `_base = filled` → **`strokes.clear()`** (`:186-190`) | two full-canvas RGBA copies per tap (~6.5 MB each at 1080×1500) plus a full repaint; tolerance 64 lets colour bleed across the anti-aliased outlines of the 32 PNGs |
| Undo | `if (strokes.isNotEmpty) strokes.removeLast()` (`:456`) | after any fill the stroke list is empty, so **undo becomes a no-op** exactly when a child most needs it |
| Eraser | `_eraser ? Colors.white : _selected.colour` (`:254`) | paints white; on a filled page it leaves white smears, and in the gallery it appears as white blobs |
| Stamps | emoji via `TextPainter`, `width: 0` strokes | never serialised: `saveToGallery` filters `s.stamp == null` (`:232-237`) |
| Save | `saveDrawing(strokesToJson(...))` → one JSON string in `SharedPreferences` | **`_base` (all fills + all strokes before the last fill) is never saved** → P0-2 |
| Load | `_bgImage` decoded from the page PNG on open | correct, and disposed on `dispose()` |
| Clear | `strokes.clear(); _base = null` | irreversible, no confirmation (fine for children, but it also nukes the fill layer) |

**Consequence chain for P0-2.** Child opens a page → paints → taps bucket twice → screen shows a
fully coloured picture → taps save → gallery stores `strokes` (empty after the last fill) → the
gallery card renders a blank page. This is a data-loss bug, and it is the app's flagship interaction
("one-tap bucket fill" is advertised in the README and in the guided-colouring copy).

**Why it is invisible to tests.** No test constructs a canvas, performs a fill and asserts on what is
saved; `guided_colour_test.dart` only checks that touches advance the guide, and `gallery_test.dart`
feeds hand-written stroke JSON straight into `GalleryPainter`.

---

## 6. Assets and illustration pipeline

| Asset class | Count | Notes |
| --- | --- | --- |
| Colouring pages | 32 PNG | 7.5–24 kB each, thick outlines, large fill regions; 10 categories; 4 of them are the `quick` set |
| Story pages | 24 PNG | 4 stories × 6; all present and mapped in `kStoryPageAssets` |
| Voice clips | 72 MP3 | noor 24 (6 core + 12 colour + 6 story1), zimal 12, haroon 12, coco 18, bobo 6 |
| Music | 1 MP3 | `calm_loop` |
| Avatars | 5 PNG | one close-up per friend |
| Vector pages | 21 (code) | elephant 37 regions; 20 animals, 536 colourable parts, 245 kB of SVG, ~1.6 ms each |

* **The base64 pipeline is unusual but sound:** 14 MB of `.b64` in git, decoded to `assets/` by a
  workflow step. Cost: **a fresh clone cannot build** — `flutter build` fails on the missing
  `assets/art/pages/` directory because `pubspec.yaml` declares it, and the only decoder is inline in
  `.github/workflows/build-apk.yml`. A committed `tool/decode_assets.sh` (or a `make assets`) is a
  one-file fix that removes a real onboarding cliff.
* **Illustration generation is legitimate and offline:** all 20 animal pages are hand-authored
  Dart geometry (`animal_recipes.dart` / `animal_composer.dart`), validated by a geometry gate and by
  a permanent parity test. No image service, no model, no network. This is the strongest technical
  asset in the repo and the correct foundation for the 500-page library.
* **Missing icon reality:** Android uses a single 108 dp vector drawable (`res/drawable/ic_launcher.xml`)
  with no density buckets and no adaptive icon; iOS has no icon images at all; web is missing its four
  manifest icons. `flutter_launcher_icons` is not used.

---

## 7. Storage, profiles, artwork, offline

| Store | Key(s) | Shape | Risk |
| --- | --- | --- | --- |
| `AppSettings` | `kid.settings*` | flags + volume | none |
| `PlayerStore` | profile, `kid.steps` | JSON object / id list | none |
| `ProgressStore` | `skillStars`, `pageSteps`, `storyPage`, `gallery`, `daily`, `dailyStreak` | JSON blobs | **gallery is one string containing every drawing** |
| `VectorArtStore` | one key per art id | fills + strokes JSON | good pattern — per-item keys, defensive parse |

* **Child data:** name + age + chosen friend + language, on device, no account, no upload — verified:
  the Android manifest requests **no permissions**, and only `shared_preferences`, `audioplayers` and
  `material_ui` are dependencies.
* **Artwork storage is the weakest subsystem.** Every save rewrites the entire gallery string
  (read-modify-write of all drawings), the whole gallery is parsed at startup, points are stored as
  unrounded doubles, and nothing is ever pruned. A child who saves one picture a day for a year
  accumulates a multi-megabyte JSON string rewritten on every save — eventual slow startup and jank,
  with no thumbnails and no cap. Vector art already shows the better pattern (per-item keys).
* **Offline:** complete. No network code path exists anywhere in `lib/`.
* **Profiles:** exactly one child (`PlayerStore.instance.profile`); `resetPath()` exists but is never
  reachable from any UI, so a second child, a sibling, or a "start over" is impossible without
  clearing app data.

---

## 8. Defect register

### P0

| ID | Defect | Where | Impact | Fix sketch |
| --- | --- | --- | --- | --- |
| P0-1 ✅ **fixed (#21)** | Adventure step `colour1` is never completed; navigation gates on `isUnlocked` | `profile.dart:52-58` (step), `drawing_canvas.dart:244-247` (a colouring page completes `designs1`, never `colour1`), `main.dart:139-142` and `:267-275` (gates), no completion site anywhere | Designs/Games/Gallery tabs locked forever; Stories/Skills/Learn unreachable from Home; adventure card stuck; "whole adventure" badge impossible; daily tasks frequently point at locked sections | Either complete `colour1` when a `quick` page is painted, or remove `colour1` from `kAdventure`; then gate on the **step's own section**, not on prefix-completeness |
| P0-2 ✅ **fixed (#22)** | Gallery save drops the fill layer and all pre-fill strokes | `drawing_canvas.dart:186-190`, `:232-240`; `app_state.dart:208-214` | Saved art is blank/missing parts; the child's finished picture is lost | Save the fill layer (as regions) or flatten to PNG on save; both keep "what you see is what you save" |

### P1

| ID | Defect | Where | Impact |
| --- | --- | --- | --- |
| P1-3 | Story 4 (`honey-hunt`) maps to `_ => 1` and plays Noor's story-1 clips under Bobo's art and text | `stories_screen.dart:106-113` | Wrong narrator, wrong words; Bobo has no story recordings at all |
| P1-4 | Undo cannot undo fills; after a fill it does nothing | `drawing_canvas.dart:456`, `:188` | The most-used recovery button appears broken to a child |
| P1-5 | Eraser paints white instead of erasing | `drawing_canvas.dart:254` | White smears on filled pages; corrupts saved art |
| P1-6 | Fill rasterises the full canvas per tap (2× RGBA copies + decode) and bleeds across anti-aliased outlines (tolerance 64) | `drawing_canvas.dart:136-196`, `:207-218` | 200–600 ms freeze per fill on low-end devices (estimate), visible colour leaks on PNG pages |
| P1-7 | Gallery is unbounded in `SharedPreferences`, rewritten wholesale on each save, fully parsed at startup | `app_state.dart:110-160`, `:208-214` | Growing startup cost and save jank; no cap, no thumbnails |
| P1-8 | Stamps are filtered out of saved art | `drawing_canvas.dart:232-237` | A stamped picture saves without its stamps |
| P1-9 | One child profile only; `resetPath()` unreachable from UI | `profile.dart:202`, `gallery_parent.dart` | No sibling support, no "start over" |
| P1-10 | Parent gate: English-only, 2 s hold + 2-digit addition, no lockout, no re-lock | `gallery_parent.dart` `showParentGate` | Weak by design; a 7-year-old can pass it. Acceptable for a settings screen, not for anything sensitive (nothing sensitive exists — so this is a UX/i18n defect, not a safety hole) |
| P1-11 | iOS target is a stub: 4 files, no `Runner.xcodeproj`, no `Info.plist`, no `Podfile`, no icon images | `ios/` | "Android and iPhone from one codebase" is not true; no iPhone build is possible |
| P1-12 | Web manifest points at 4 icons that do not exist | `web/manifest.json` | PWA install shows no icon / 404s |
| P1-13 | Release APK is signed with the **debug** key; `applicationId` is still the template placeholder | `android/app/build.gradle.kts:18`, `:34-36` | Cannot be published to Play; upgrade path impossible (different signing identity = new app) |
| P1-14 ✅ **fixed (#23)** | CI runs only on `push: [main]` and `workflow_dispatch`; release build and APK verification are `continue-on-error` | `.github/workflows/build-apk.yml:3-5`, `:108`, `:115` | PRs merge unvalidated; a broken release build looks green |

### P2 (selected, full list in §9)

* Settings contain two **dead controls**: "Age mode" (`isYoungMode` is never read) and "How much
  characters talk" (`talkAmount` is never read beyond flipping `voiceOn`).
* The parent area string reads "50 approved lines per friend — 360 in total", i.e. it contradicts
  itself on screen because the count is computed (72) and the label is hard-coded (50).
* Story-page count comment says "18 pages" above a 24-entry map.

---

## 9. Duplication and technical debt

| # | Debt | Detail |
| --- | --- | --- |
| 1 ✅ **fixed (#24)** | **Dead catalogue** | `catalog.dart` — 2,390 lines, 1,440 procedural designs, `final kDesigns` built eagerly — is imported by **nothing** in `lib/` (import graph proves it). It also is the **only** consumer of the `material_ui` dependency, and `test/elite_test.dart` (90 lines) exists only to test it |
| 2 | **Three i18n mechanisms** | (a) key→[en, ur] map, 51 keys, `t()`; (b) English→Urdu dictionary, 119 entries, `ui()`; (c) 24 inline `isUrdu ? … : …` ternaries across 16 files. Missing keys silently fall back to English, and only (b) has partial test coverage |
| 3 | **Screen duplication** | `ColouringScreen` and `DesignsScreen` are near-identical grids of `PageColouringScreen` cards (different categories/padding); both rebuild the same card widget |
| 4 | **Shared widget living in a screen** | `CharacterHeader` lives in `home.dart` and is imported by 9 screens — leaf screens depend on a screen module |
| 5 | **`shouldRepaint => true`** | `_StrokesPainter` (`:572`) and `GalleryPainter` — repaint everything on every frame/rebuild |
| 6 | **`IndexedStack` keeps 5 tabs mounted** | Home + a live canvas + the 32-page grid + games + the whole gallery stay in memory for the session |
| 7 | **Silent failure culture** | 13 `catch (_)` blocks; a missing avatar, clip or page becomes a blank space with no log, metric or fallback message |
| 8 | **Number "constants" scattered** | `600` as the gallery scale, aspect ratios, touch counts `[3,6,10]` inline in data files |
| 9 | **Duplicate dictionary entries** | `ui_strings.dart` carries both `Play again` and `Play Again`, `Done!` and `Done! ⭐` — a symptom of string-by-string translation |
| 10 | **No layer boundaries** | Data, model, painter and screen in one file; `games.dart` is 3,040 lines holding ten unrelated games |
| 11 | **Undisposed controller** | `showParentGate` creates a `TextEditingController` per invocation and never disposes it |
| 12 | **Old lint baseline** | `flutter_lints ^3.0.0` with default rules; no `strict-casts`/`strict-raw-types`; nothing prevents `catch (_)` or hard-coded English |

---

## 10. Android, performance, memory

| Topic | Finding |
| --- | --- |
| Toolchain | AGP **9.3.1**, Kotlin **2.4.20**, Java 17, `compileSdk/minSdk/targetSdk` inherited from the Flutter template (`flutter.*Version`) — i.e. **unpinned**, so the effective minSdk moves with the SDK. Pin them for reproducibility. |
| Signing | release = `signingConfigs.getByName("debug")` — not shippable (P1-13) |
| Packaging | no `abiFilters`, no `splits`, no `minifyEnabled`/`shrinkResources` overrides → one universal release APK, code shrinking left at Flutter defaults |
| Permissions | **none declared** — the strongest possible privacy story, and it is real (verified in the manifest) |
| Icon | single 108 dp vector drawable, **no** mipmap density set, **no** adaptive icon |
| Assets in APK | 10.3 MB of PNG/MP3 in `flutter_assets`; CI verifies avatars are present. Decoding happens at runtime, page by page |
| Startup | four awaited steps before `runApp` (`AppSettings`, `PlayerStore`, `ProgressStore`, `AudioService`), then the whole gallery is parsed; no splash/reporting if a step throws (it is swallowed by design) |
| Drawing perf | full-canvas repaint every frame (`shouldRepaint => true`) + a `GestureDetector` appending every pointer sample. Frame time is fine on mid-range devices, at risk on Android Go |
| Fill perf | per tap: `PictureRecorder` → `picture.toImage(w,h)` → `toByteData(rawRgba)` → flood fill (iterative stack over w×h) → `decodeImageFromPixels`. At 1080×1500 that is **~6.5 MB × 2** transient allocations and ~1.6 M pixel visits — a visible freeze on low-end hardware, and the `_filling` guard blocks further taps |
| Memory | live objects: one canvas (`_base` ≈ 6.5 MB after a fill, `_bgImage` ≈ 5.7 MB decoded from a 1200 px PNG), the gallery painters, the 32-page grid. Two canvases can coexist (Draw tab kept alive by `IndexedStack` + a pushed page). No leaks found in `dispose()` paths (`_base` and `_bgImage` are both disposed) |
| Web | works in principle, but `audioplayers` + CanvasKit `toImage` are untested in CI, and the manifest icons 404 |

---

## 11. Tests and CI

**Inventory (17 files, 98 cases, 1,878 lines).** Strong suites: vector engine (44 cases: SVG parse,
path parse, geometry gate, hit-testing, pixel rendering, save/restore), Urdu coverage for skills and
story pages, levels for all ten games, badges, daily determinism, guided colouring, parent report,
dialogue uniqueness (10 lines per feature per friend), adventure unlock ordering.

**Gaps that matter**

| Gap | Why it matters |
| --- | --- |
| No test of **reachability** for adventure steps | `widget_test.dart:102-113` calls `complete('colour1')` by hand, so the app could (and does) never call it and the test stays green — this is exactly how P0-1 shipped |
| No canvas behaviour test | fill/eraser/undo/save are untested, which is how P0-2, P1-4, P1-5, P1-8 shipped |
| No test that a saved drawing renders like the screen | the actual promise of the app ("save my picture") is unverified |
| No test for `home.dart`, `main.dart` nav gating, `onboarding`, `learning`, `colouring`, `audio_service`, `characters` | the shell and the first-run path are the least covered code |
| No golden tests | 32 pages + 21 vector pages have no visual regression guard beyond the vector pixel tests |
| No asset-existence test | a typo in an asset path renders an empty screen silently |
| No `integration_test` | no end-to-end run on a device/emulator |
| No coverage gate, no `flutter test --coverage` in CI | coverage is unknown and cannot regress visibly |
| `test/elite_test.dart` tests dead code | ~90 lines of maintenance for something the app cannot reach |

**CI (`build-apk.yml`)** does a lot right: decodes assets, `flutter analyze --no-fatal-infos`, `flutter
test`, debug APK, release APK, and a genuinely smart APK-content check (dex + avatar assets). What is
missing: **no `pull_request` trigger** (every PR here merged unvalidated), release/verification steps
set `continue-on-error: true` (a red release build shows green), no coverage, no iOS job, no store
artifact, no dependency pinning check.

---

## 12. Documentation drift

| Claim | Reality |
| --- | --- |
| README "Status: Release 1.3.0", "workflow file ready at `docs/github-actions-build-apk.yml`, copy it in the web UI" | version is 1.22.0+26; the workflow has lived in `.github/workflows/` for many releases |
| README "50 approved lines per friend (250 total)" | `dialogues.dart` has **72 per friend / 360 total**; the same README also says "72 scripted lines each" |
| README "Platforms: Android and iPhone … plus web build" | iOS is a stub (§8 P1-11); web lacks icons |
| README "32 hand-drawn pages", "10 games × 3 levels", "50 skills", "4 stories × 6 pages", "12 badges", "no ads/links/network" | all verified true |
| README vector section: "prototype … one illustration, 37 regions" | 21 pages / 536 colourable parts shipped |
| ROADMAP "English only", "1440 ready-made designs", "5 games", "3 stories" | stale on all four counts; the 1,440 designs are dead code |
| `docs/vector-engine.md` "prototype only. One illustration exists" | outdated since the 20-page merge (its measured numbers were updated, its status line was not) |
| `docs/step-*.md`, `docs/release-1.3.0.md`, `docs/elite-upgrade*.md` | historical design records; not labelled as such |
| Parent area on-screen text "50 approved lines per friend — 360 in total" | self-contradictory (§8 P2) |

Documentation is the most out-of-date part of the repository, and it is the part a new contributor or
a store reviewer reads first.

---

## 13. Missing features against the stated goals

1. **Vector library 20 → 500+.** Engine, gate and parity tests are ready; what is missing is the
   content pipeline (per-category recipes, LOD/preview thumbnails, category browse + search, lazy
   composition, a size/perf budget per page) and the decision of how the 32 raster pages coexist.
2. **Reusable part vocabulary for 8 subject families** (animals, birds, fruit, vehicles, flowers,
   nature, people, machines). `animal_shapes.dart`/`vector_parts.dart` only cover animal anatomy.
3. **Multi-child profiles** and a resettable path.
4. **Real artwork persistence** (files + thumbnails) instead of one JSON blob.
5. **Narration completeness**: story 4 recording, and dialogue audio for the 360 written lines
   (currently 72 clips cover 12 categories).
6. **iOS target**, store-ready signing, adaptive icons, Play Families compliance artefacts.
7. **Parent-area localisation** and a genuinely parent-proof gate.
8. **Accessibility pass** (semantic labels on every interactive control, larger text support).

---

## 14. Recommended target architecture

Guiding rule: **no rewrite, no new state library, no external services, and nothing that changes what
a child sees today** until the P0s are fixed. Everything below is incremental and keeps the existing
UI, navigation, characters and bilingual behaviour.

### 14.1 Structure

```
lib/
  app/            main.dart, app_shell.dart, routing (one place for push sites)
  core/           strings/ (one i18n registry), theme/, widgets/ (CharacterHeader, DepthCard, …)
  data/           storage/ (prefs keys + gallery files), repositories/, models/
  features/
    draw/         canvas (state model), tools/, painter/
    colouring/    pages, guided steps, page screen
    vector/       engine/, library/, recipes/ (existing code, moved as-is)
    stories/  games/  skills/  learn/  gallery/  parents/  onboarding/
```

Low-risk migration: create `core/` and `app/` first and move `CharacterHeader`, `theme3d`, i18n,
`main.dart`; move the rest feature by feature **without editing their internals**.

### 14.2 Two decisions worth taking now

1. **One canvas state model for both engines.** Lift the vector engine's `_Edit` undo stack, per-region
   fills and per-item save into the raster canvas: fills become *regions/colour ops*, not a flattened
   bitmap. That single change removes P0-2, P1-4, P1-5 and P1-8 at once, and halves the code that
   needs testing.
2. **Artwork on disk, settings in prefs.** Gallery → one small JSON + one PNG per drawing (thumbnail +
   full), loaded lazily; `shared_preferences` stays for settings/progress. This fixes P1-7 and makes
   "print/share my picture" trivial later.

### 14.3 State and DI without a dependency

Wrap the four singletons in an `AppScope extends InheritedWidget` (or `InheritedNotifier`) built once
in `main.dart`, and let screens read `AppScope.of(context).progress` instead of
`ProgressStore.instance`. Same behaviour, testable, no package.

### 14.4 i18n

One registry: `{key: (en, ur)}` with `tr(key, ctx)`, generated keys from the existing `ui()` English
strings (mechanical, scriptable), plus a test that **every** `tr()` key exists and every key has a
non-empty Urdu value. Parent area strings move in at the same time.

---

## 15. Dependency review

| Dependency | Verdict | Reason |
| --- | --- | --- |
| `flutter` / `flutter_test` | **keep** | — |
| `audioplayers ^6.1.0` | **keep** | 72 clips + ducking work; no alternative is lighter for asset playback |
| `shared_preferences ^2.3.0` | **keep, narrow** | right tool for settings/progress; wrong tool for artwork (see Phase 4) |
| `material_ui ^1.14.0` | **remove** | its only consumer is the dead `catalog.dart`; removing both is a pure win (smaller dependency graph, fewer pins) |
| `flutter_lints ^3.0.0` | **upgrade** (`^6`) + tighten | catch `catch (_)`, unused code, prefer-const; plus `strict-casts`/`strict-raw-types` |
| `path_provider ^2.x` | **add (Phase 4)** | official, offline: the only sane way to put artwork on disk instead of in prefs |
| `flutter_launcher_icons` (dev) | **add (Phase 8)** | generates adaptive Android icons + all iOS sizes from the existing avatar art |
| `integration_test` (SDK) | **add (Phase 2)** | the unlock deadlock and "save what you see" are end-to-end properties |
| Provider / Riverpod / Bloc / go_router / sqflite / freezed | **do not add** | the singleton + `InheritedWidget` design is adequate at this size; a router or a DB would be architecture theatre here |

Constraints respected: nothing added that needs network, accounts or a server; total new runtime
dependencies after Phase 4 = **1** (`path_provider`).

---

## 16. Phased implementation roadmap (proposal — needs your approval)

Each phase is independently shippable, ends with a green CI run and a merged PR, and does not start
until the previous one is verified.

**Phase 2 — Stop the bleeding (P0 + P1 quick wins).** Fix `colour1` (or drop it from the path) and
gate on the step's own section; make save faithful (flatten to PNG, or persist the fill layer); story-4
narration fallback; undo/eraser/stamps correctness; add `pull_request` CI trigger and remove
`continue-on-error` from the release steps; add tests for reachability, save-fidelity and the canvas.
*Done when:* a fresh install can reach all 8 steps and every saved picture matches the screen, proven
by tests; CI blocks on PRs.

**Phase 3 — Canvas v2 (one state model).** Move the raster canvas onto the vector edit-stack model
(region fills, real undo/redo, layer-correct eraser), cap fill resolution, keep the PNG pages as the
background layer, keep the current toolbar and look. *Done when:* fill/undo/erase/save round-trip
tests exist and the 32 pages behave identically for a child.

**Phase 4 — Artwork storage.** Gallery → files + thumbnails, lazy loading, migration of existing
prefs data, delete/restore. *Done when:* 100 saved drawings start in under a second and no save
rewrites the whole store.

**Phase 5 — Vector library 100 → 500.** Category browse + search, reusable part vocabulary for the 8
subject families, per-page perf/size budget in the gate, LOD thumbnails, lazy composition, keep the 32
PNG pages untouched. *Done when:* 500 pages validate, compose in <2 s total, add <8 MB, and every page
passes the geometry + pixel + hit-test gates.

**Phase 6 — Content completeness.** Story-4 recording, colour/dialogue audio plan (human recordings
only), 12 badges re-checked against the fixed path, daily task never points at a locked section.

**Phase 7 — i18n consolidation + accessibility.** One registry, coverage test, localised parent area,
semantic labels, larger text support.

**Phase 8 — Release readiness.** Signing config, real `applicationId`, adaptive + iOS icons, R8/shrink,
split ABI, iOS scaffolding (or an explicit "Android-only for now" statement in the README), Play
Families checklist, real release CI job (no `continue-on-error`), docs rewritten to match reality.

**Phase 9 — Hardening.** `shouldRepaint` correctness, lazy tabs, startup budget with a first-frame
splash, memory budget per canvas, integration tests on a device, coverage gate.

---

## 17. Open questions for you (answered before Phase 2 starts)

1. **P0-1 behaviour:** fix by completing `colour1` on a Quick Colour page (path unchanged, 8 steps), or
   drop `colour1` and go to 7 steps? (Recommend: fix the completion — keeps the promised journey.)
2. **Save fidelity:** flatten the finished picture to a PNG on save (simplest, and printable/shareable
   later), or persist fills as regions (keeps re-editing, more code)? (Recommend: PNG + keep strokes.)
3. **Unlock gating in general:** should a child of 3 really be blocked from Gallery until 8 ordered
   steps are done? (Recommend: never lock Gallery/Draw; keep the path as guidance, not as a gate.)
4. **iOS:** scaffold it now, or declare Android-only and revisit? (Recommend: declare, and put the
   decision in the README.)
5. **Vector library order:** 100 pages across all 8 families, or 500 within animals/birds first?

---

## Appendix — verification commands

```bash
# import graph, dead code, layering
python3 - <<'PY'   # (script used: walks lib/, resolves imports, reports files nobody imports)
PY

# the P0-1 deadlock: a step nobody completes
grep -rn "colour1" lib/                       # only profile.dart:53 + test/widget_test.dart
grep -rn "\.complete(" lib/ | grep -v profile.dart

# the P0-2 data loss
sed -n '180,200p;228,242p' lib/drawing_canvas.dart   # _base = filled; strokes.clear(); save filters stamps
sed -n '208,216p' lib/app_state.dart                  # gallery stores strokes only

# assets actually shipped
find ci-assets -type f | sed 's|/[^/]*$||' | sort | uniq -c
du -sh ci-assets                                      # 14 MB b64 ≈ 10.3 MB decoded

# tests
ls test/*.dart | wc -l; grep -c "test(\|testWidgets(" test/*.dart
grep -rn "saveToGallery\|bucketFill\|unlockedSections" test/   # → no canvas/save/gating coverage

# release readiness
grep -n "signingConfig\|applicationId\|TODO" android/app/build.gradle.kts
sed -n '1,8p' .github/workflows/build-apk.yml         # no pull_request trigger
find ios -type f | wc -l                              # 4 (stub)
```

*End of Phase 1 audit. No source, UI, asset or functionality change has been made. Awaiting approval
before any Phase 2 code.*
