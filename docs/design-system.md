# Kids Drawing — Design System specification

Companion to [`ui-ux-blueprint.md`](ui-ux-blueprint.md). This is the contract an implementation agent
builds against: tokens, components, motion, sound, responsive rules, accessibility and localisation.

**Status:** specification only. Nothing here is implemented yet. Where the current app already has a value
that survives, it is marked **[keep]** with today's value so migration is mechanical.

---

## 1. Principles the system enforces

1. One light source per world (upper-left). UI shadows follow it.
2. One icon family. Emoji never appears in chrome.
3. One radius family (12 / 20 / 28 / pill) and one shadow family (3 tiers).
4. Two fonts (display + text) and one 6-step type scale.
5. Every interactive element has 5 states: rest, pressed, selected, disabled, locked.
6. Any component that cannot state its purpose in one child sentence is removed.

---

## 2. Colour

### 2.1 Paper neutrals (the base of every screen)

| Token | Hex | Use |
| --- | --- | --- |
| `paper.0` | `#FFFBF3` | sheet/canvas surface **[keep `bgGradient[0]`]** |
| `paper.1` | `#FFF6E9` | app background **[keep `K3D.cream`]** |
| `paper.2` | `#F6E3C7` | sunken areas, studio desk **[keep `creamDeep`]** |
| `paper.edge` | `#E8D3B4` | 1.5 dp cut edge on panels |
| `ink.900` | `#3A2B20` | headings (new, darker than today for contrast) |
| `ink.700` | `#4A3728` | body strong **[keep `K3D.ink`]** |
| `ink.500` | `#7A6350` | secondary text **[keep `K3D.inkSoft`]** |
| `ink.300` | `#A8968A` | disabled text, hints |

**Contrast (must hold):** `ink.700` on `paper.1` = 9.8:1 ✔ · `ink.500` on `paper.1` = 5.2:1 ✔ (body
minimum 4.5:1) · `ink.300` never used for text a child must read · white on `peach` = 2.6:1 ✘ → buttons use
`ink.900` labels on light fills, or white on `peach.deep` (`#E85F3C`, 3.9:1) for large labels only.

### 2.2 Action palette (unchanged hues, new roles) **[keep hues]**

| Token | Hex | Role |
| --- | --- | --- |
| `peach` | `#FF9E7A` | primary action fill (light) |
| `peach.deep` | `#E85F3C` | primary action fill (dark, for white text) |
| `mango` | `#FFC24B` | stars, rewards, "today" |
| `mint` | `#7FD8A2` | success, completed levels |
| `sky` | `#7FC4F5` | information, colouring |
| `grape` | `#B79CF0` | stories, imagination |
| `rose` | `#F79AB8` | gallery, personal |

**60/30/10 rule:** a screen is 60 % paper, 30 % the island's accent (and its tints), 10 % action colour.
Reward colours (`mango`, `mint`) never appear as decoration — only where a reward or progress is real.

### 2.3 Island accents (one per world, used only for that world)

| Island | Accent | Tint (fills) | Deep (text/outline) |
| --- | --- | --- | --- |
| Colour Kingdom | `#E85F3C` terracotta | `#FFE3D6` | `#B23F22` |
| Animal Art Forest | `#3E8E5A` moss | `#DDF0E2` | `#2A6B40` |
| Nature Art Garden | `#7FB069` leaf | `#E6F2DC` | `#557F43` |
| Shape & Pattern Island | `#4A7BC8` cobalt | `#DEE9FA` | `#2F5799` |
| Space Art Galaxy | `#5B4B8A` indigo | `#E4DFF5` | `#3B2F63` |
| Storybook Land | `#B7793F` amber | `#F6E7D3` | `#8A5626` |
| Little Inventors Lab | `#3F8C8C` teal | `#D8EFEF` | `#2A6464` |

Rule: a child never sees two island accents at once. Islands on the map show their accent only in their
landmark glow.

### 2.4 Semantic

| Meaning | Token | Notes |
| --- | --- | --- |
| Locked | `ink.300` + 55 % opacity art | never red |
| Completed | `mint` stamp | plus a shape (✓), never colour alone |
| Current | accent + pulsing halo (1.6 s) | motion carries meaning |
| Error | `#C4452F` (rare: only parent area / save failure) | a child never sees an error dialog |
| Canvas paper | `#FFFFFF` for colouring pages (so ink reads true) | studio paper is `paper.0` |

### 2.5 Colour-blind safety

Every state pairs colour with a **shape or motion** cue: completed = ✓ stamp, current = halo + bounce,
locked = padlock glyph, selected = thick ink outline. Test with deuteranopia simulation before release.

---

## 3. Typography

### 3.1 Families (bundled assets — decision Q4)

| Role | Latin | Urdu | Why |
| --- | --- | --- | --- |
| Display / titles | **Fredoka SemiBold/Bold** (OFL, ~180 kB) | **Noto Nastaliq Urdu** (OFL, subset ≈ 900 kB) | Fredoka is round, friendly, not childish-cheap; Nastaliq is the correct Urdu idiom |
| Text / UI | **Nunito Sans** Regular/SemiBold (OFL, ~220 kB) | **Noto Sans Arabic** (subset, ~250 kB) | matched x-height, excellent numerals |

Today the app bundles **no fonts** (`fontFamilyFallback` only) — this is why typography looks like the
device. Migration: add `assets/fonts/` + `pubspec` `fonts:` entries; keep the fallback stack as the last
resort.

### 3.2 Scale (logical px, static — the app does not scale by device)

| Token | Size / line-height / weight | Latin tracking | Urdu (size / line-height) | Use |
| --- | --- | --- | --- | --- |
| `display` | 34 / 40 / 700 | −0.5 | 32 / 52 / 700 | island names, reward titles |
| `title` | 26 / 32 / 700 | −0.25 | 25 / 44 / 700 | screen titles **[keep 26 today]** |
| `heading` | 20 / 26 / 700 | 0 | 20 / 36 / 700 | card titles, level names |
| `body` | 17 / 24 / 500 | 0 | 17 / 32 / 500 | sentences to children **[keep 17]** |
| `caption` | 14 / 20 / 600 | 0.2 | 14 / 28 / 600 | secondary labels, facts |
| `micro` | 12 / 16 / 700 | 0.4 | 12 / 24 / 700 | ribbon counts, nav micro-labels |

**Urdu rules:** Nastaliq needs ~1.55× line-height and +2 px optical size; never letter-space Urdu; never
use `TextOverflow.ellipsis` on Urdu titles (cut a word instead); numbers inside Urdu sentences use Latin
digits (child learns those) — the app already does this via `num3()`.

**Text scaling:** support up to **1.5×** (today clamped at 1.3). Layouts use `Flexible` + `FittedBox` on
titles; no fixed-height text rows.

---

## 4. Spacing, grid, radii, elevation

### 4.1 Spacing scale (4-base, 6 steps)

`space.1 = 4` · `space.2 = 8` · `space.3 = 12` · `space.4 = 16` · `space.5 = 24` · `space.6 = 32` ·
`space.7 = 48`

Rules: component inner padding 12–16; gap between cards 12 (compact) / 16 (regular); screen edge 16
(phone) / 24 (tablet); section separation 24–32. No other values are allowed.

### 4.2 Landscape grid

| Breakpoint (shortest side) | Columns | Edge | Gutter | Card min width | Rail |
| --- | --- | --- | --- | --- | --- |
| `compact` < 360 | 2 | 12 | 10 | 120 | bottom rail (icons only) |
| `phone` 360–599 | 2–3 | 16 | 12 | 148 | bottom rail |
| `tablet` 600–899 | 4 | 24 | 16 | 172 | left rail 88 wide |
| `large` ≥ 900 | 5–6 | 32 | 20 | 190 | left rail 104 + optional detail panel |

Grids are **derived** (`SliverGridDelegateWithMaxCrossAxisExtent(maxCrossAxisExtent: 190)`), never fixed
counts. This single change replaces today's four fixed `crossAxisCount: 2` grids.

### 4.3 Radii

`sm 12` (chips, small buttons) · `md 20` (cards, level nodes) · `lg 28` (sheets, hero cards) · `pill 999`
(ribbons, primary buttons, palette chips). Studio canvas corner = 24 with a 2 dp paper edge.

### 4.4 Elevation (one family, 4 tiers)

| Tier | Shadow | Use |
| --- | --- | --- |
| `e0` flat | none, 1.5 dp `paper.edge` outline | trays, rails, inline panels |
| `e1` resting | `0 4 10 rgba(90,62,40,.14)` + inner `0 1 0 white .8` | cards, tiles, level nodes |
| `e2` raised | `0 8 20 rgba(90,62,40,.18)` + inner highlight | hero cards, preview sheet, buttons pressed-on |
| `e3` floating | `0 16 36 rgba(90,62,40,.22)` | modal sheets, gallery frames, guide bubble |

No shadows on text. No coloured shadows. Today's `K3D.depth()` doubles as e1/e2 — split into tokens.

---

## 5. Components

Every component below is specified as: anatomy · sizes · states · rules. **[E]** exists today.

### 5.1 `Button3D` v2 **[E: improve]**

```
┌─────────────────────────────┐
│  [icon]   Label             │   ← pill, 1.5 dp ink outline, inner top highlight
└─────────────────────────────┘
              ▔▔▔▔▔             ← 3 dp "thickness" edge in a darker tint
```

| Size | Height | Padding | Text | Use |
| --- | --- | --- | --- | --- |
| `hero` | 64 | 32 h | `heading` | "Let's make it", the one action on a screen |
| `primary` | 56 | 24 h | `body` strong | normal actions |
| `standard` | 48 | 20 h | `body` | secondary |
| `icon` | 48 / 56 | — | — | tool and rail buttons (≥ 56 in studios) |

**States:** rest (e2) · pressed (translate +4 dp, shadow → e1, 90 ms) · disabled (no shadow, 45 % opacity,
no outline) · loading (label → 3 dots, button inert) · locked (padlock replaces icon, tap → guide line,
never a dialog).

**Rules:** one `hero` per screen; icon left in LTR / right in RTL; label is a verb ("Colour", "Save"); no
all-caps; no gradient that crosses two hues (today's peach→pink is allowed only for `hero`).

### 5.2 `PaperSheet` **[N]**

Bottom sheet, radius 28 top, grabber 40×4, `e3`, slides 260 ms `easeOutCubic`. Content: title row, body,
one hero action. Used by level preview, clear confirmation, export options, parent prompts.
**States:** closed, peeking (38 % height), full (76 %), dismissing (drag down ≥ 25 % velocity).

### 5.3 `Tile` **[E: DepthCard replacement]**

```
╭──────────────────────╮
│  [art 56]            │
│  Title               │   ink.700, heading
│  Subtitle            │   ink.500, caption
│                     ▶│
╰──────────────────────╯
```

Sizes: `sm` 96 tall (rail), `md` 120 (grid), `lg` 160 (hero). Radius 20, `e1`.
**States:** rest, pressed (scale .982, 90 ms), selected (3 dp accent outline), locked (55 % + padlock,
tap → guide), loading (paper shimmer), **never** a naked grey box.

### 5.4 `LevelNode` **[N]** — 64 dp circular medallion; ring = state; inner = thumbnail; 3 star dots below;
stem 2.5D painted. States: locked / available / current (halo pulse 1.6 s) / completed (✓ stamp) /
mastered (mango ring + sparkle). Touch box ≥ 88 dp.

### 5.5 `IslandMarker` **[N]** — landmark silhouette (authored vector), 96–160 dp, drop shadow baked,
accent halo when focused, name plate below in cut-paper letters (only when focused or ≥ tablet).
Locked: greyed art + padlock on a small tag, still tappable (explains, never dead).

### 5.6 `PaperRibbon` **[N]** — the app's badge for facts and counts (stars, streak, language). Height 32,
pill, paper fill, ink text, optional leading glyph. Never interactive except the language tag.

### 5.7 `GuideCharacter` **[E: keep, re-frame]** — the existing `AnimatedAvatar` (6 moods) at 20–26 % of
screen height, anchored bottom-left (LTR) / bottom-right (RTL), with `GuideBubble` (max 2 lines, `body`,
fades in 180 ms, auto-hides after the line's audio). Rules: one character on screen at a time in world
views; never covers a level node; reacts to every success.

### 5.8 `CategoryRail` **[N]** — vertical list of chips (48 tall), island-coloured, showing count; selected
chip gets an ink underline. Horizontally scrollable version for `compact`.

### 5.9 `PaletteSwatch` **[E: improve]** — 54 dp circle, selected 62 dp with 3 dp ink ring + white gap;
`Semantics(label: colourName)` in the active language (today only English); long-press-free (children).

### 5.10 `ToolButton` **[E: improve]** — 56 dp squircle, icon 28, selected = tinted fill + ink outline,
disabled = 40 %; tooltips replaced by the character naming the tool on first use.

### 5.11 `ThreeStepBar` v2 **[E: improve]** — a paper ribbon with 3 stamps: done (mint ✓), current (pulsing
accent), future (ghost). 44 dp tall; text `micro`; `Step 1 of 3` in the child's language.

### 5.12 `ProgressRibbon` **[N]** — thin 6 dp track with 2 dp ink outline, filling in the island accent;
used inside activities; never a spinner for a known duration.

### 5.13 State components (required on every list screen)

* `EmptyState` — one illustration (character peeking), one sentence, one action.
* `LoadingState` — character breathing + 3 paper dots (no spinner ring).
* `ErrorState` — a "lost page" illustration, "Try again" + "Go back"; **never technical text**.
* `SuccessState` — the reward moment (§7).

### 5.14 `SearchField` **[E: improve, exists in Designs]** — 48 tall pill, magnifier glyph, placeholder
"Search pictures", cancel "×" 44 dp; filters as the child types (already implemented); no keyboard tricks.

### 5.15 `PaperTag` **[N]** — language switch (EN / اردو) as a paper tag that flips 220 ms; lives in the
parent area and on the world map corner.

### 5.16 `ParentLockButton` **[E: redesign]** — 48 dp; opens the gate: hold 3 s on a paper seal → three
randomised single-digit additions (not one 2-digit) → 4-digit answer pad; wrong answer resets the hold;
bilingual.

---

## 6. Iconography

* **One family, authored**: 24 dp grid, 2.5 dp rounded stroke, ink.700, filled variant for selected.
* Required glyphs (16): world, draw, paint, colour, gallery, story, game, lesson, star, lock, back, close,
  save, export, sound-on, sound-off, parent, undo, redo, eraser.
* Sizes: 20 (inline), 24 (default), 32 (rail), 40 (hero empty states).
* **Emoji is banned in chrome.** It remains allowed *only* inside child-authored content (canvas stamps)
  until authored stamp art replaces it (Phase G) — because a stamped emoji is content the child placed, not
  UI the app chose.

---

## 7. Motion

### 7.1 Tokens

| Token | Duration | Curve | Use |
| --- | --- | --- | --- |
| `m.tap` | 90 ms | `easeOut` | press/scale feedback |
| `m.quick` | 140 ms | `easeOut` | toggles, chips, hover-equivalents |
| `m.standard` | 220 ms | `easeOutCubic` | sheet slide, bubble in, card lift |
| `m.emphasis` | 320 ms | `easeInOutCubic` | reward entrance, star flight start |
| `m.camera` | 620–720 ms | `easeInOutQuart` | island focus / enter |
| `m.reveal` | 900 ms | `easeOutCubic` | first-run world reveal |

**Rules:** never animate more than 3 things at once; never animate layout while the canvas is being drawn;
respect `MediaQuery.disableAnimations` (reduced motion → all camera moves become 1-frame cuts, rewards
become a static stamp); no infinite motion except the "current level" halo (1.6 s) and the guide's idle
bob (2.4 s, already in the app).

### 7.2 Choreography table

| Event | Sequence |
| --- | --- |
| Island tap | 90 ms focus ring → 620 ms camera dolly → 180 ms landmark settle → guide line |
| Enter island | camera 720 ms → foreground layers fade → level path draws itself in 340 ms (stagger 40 ms/node) |
| Level select | node lifts 8 dp + `e2` → 120 ms → sheet slides 260 ms |
| Start activity | sheet collapses 180 ms → activity fades in from 0.96 scale, 220 ms |
| Success | character hop 180 ms → stars fly 400 ms along a quadratic curve → stamp 160 ms → new node glow 900 ms |
| Save art | tiny paper "thwip" + thumbnail flies to the gallery ribbon (not a toast) |
| Error/missing asset | 120 ms fade to placeholder + guide line (never a red box) |

---

## 8. Sound direction

Current reality: **72 voice clips + 1 music loop; no SFX**. Voice categories already exist
(`greeting/praise1-3/encourage/goodbye` + colour names + story pages).

### 8.1 Vocabulary to author (10 SFX, ~150 kB total, human-recorded or synthesised-but-warm)

| Cue | Feel | Trigger |
| --- | --- | --- |
| `sfx.tap` | soft paper tap | any primary press |
| `sfx.tool` | wooden click | tool select |
| `sfx.fill` | gentle water plop | bucket fill |
| `sfx.erase` | brush sweep | eraser |
| `sfx.stamp` | soft thud | stamp placed |
| `sfx.star` | single bell | star awarded |
| `sfx.unlock` | two-note rise | island/level unlocked |
| `sfx.page` | page turn | story page |
| `sfx.error` | soft "hm?" | wrong game answer (never harsh) |
| `sfx.save` | camera click | artwork saved |

### 8.2 Mixing rules (extends today's ducking)

* Music 0.18; ducks to 0.06 under any voice or `sfx.star`/`sfx.unlock`.
* SFX 0.35; never two SFX within 80 ms (coalesce).
* Voice 1.0, always finishes; never interrupted by SFX (SFX queues behind).
* Parent "Talk less" reduces voice frequency by 50 %; "Off" silences voice + SFX, keeps music.
* No sound on scroll, hover, or camera movement.

---

## 9. Responsive, accessibility and localisation

### 9.1 Responsive rules

* **Orientation:** landscape only. Android manifest `android:screenOrientation="sensorLandscape"` +
  `SystemChrome.setPreferredOrientations([landscapeLeft, landscapeRight])`. If the device is held
  portrait at launch, show a pale "turn me sideways" illustration with an arrow (no rotation animation
  needed).
* **Minimum usable:** 640 × 360 dp (4.5" phone landscape). Below 320 dp shortest side, collapse to
  icon-only rails and hide subtitles.
* **Safe areas:** always `SafeArea`, plus explicit handling of landscape notches: `MediaQuery.padding.left/
  right` becomes extra canvas padding in studios (never a cut tool).
* **Touch targets:** ≥ 48 dp absolute, **≥ 56 dp for anything a child taps repeatedly** (tools, palette,
  level nodes ≥ 88 dp hit box). Gaps ≥ 8 dp so a finger cannot hit two things.
* **Content scaling:** no global scale factor; layouts reflow by breakpoint. Canvas size is always the
  leftover space, never a fixed aspect.
* **Tablet adaptation:** left rail instead of bottom rail; 4–6 columns; preview sheet becomes a side panel
  at ≥ 900 dp; studio gains zoom controls and a wider palette.

### 9.2 Accessibility

* Every interactive widget gets a `Semantics` label in the active language (today: **1** in the app).
* Images that convey meaning (level thumbnails, island landmarks) get labels; purely decorative art is
  excluded.
* Text contrast: body ≥ 4.5:1, large ≥ 3:1, verified for every island accent (see §2.1).
* Text scaling to 1.5× with no clipping (test at 1.0, 1.3, 1.5 in both languages at `compact`).
* Reduced motion respected globally.
* No interaction depends on time, colour alone, or precise dragging.
* Audio is a bonus, never the only channel: every spoken line is also on screen.

### 9.3 Localisation (Urdu RTL / English LTR)

| Rule | Detail |
| --- | --- |
| Layout mirroring | mirror order of UI columns, rails, icon+label pairs, and level paths' *entry side*; **never mirror painted art or characters** |
| Direction source | one `Directionality` at the app root driven by `AppSettings.language` (already exists — keep) |
| Strings | one registry, `{key: (en, ur)}`, coverage test that fails a merge on a missing key (replaces today's three mechanisms) |
| Numbers | Latin digits inside both languages (already the convention via `num3`) |
| Text growth | Urdu runs ~15 % longer; every button/badge must be tested with Urdu first, English second |
| Fonts | Nastaliq line-height 1.55; never truncate an Urdu title with an ellipsis |
| Voices | recordings are English today; Urdu appears as on-screen text only (standing product decision — no TTS) |
| Content parity | level names, objectives, guide lines and parent copy all bilingual; parent area is currently English-only and must change |

### 9.4 Acceptance checklist (per screen, before merge)

1. Renders at 640×360, 800×480, 1024×600, 1280×800 without overflow.
2. Both languages, at text scale 1.0 / 1.3 / 1.5.
3. Every target ≥ 56 dp, gaps ≥ 8 dp.
4. All 5 states of every interactive element are reachable (incl. locked).
5. Empty / loading / error states exist and are kind.
6. Golden test committed for the default state at `phone` and `tablet`.
7. No emoji in chrome; no hard-coded English string.
8. 60 fps on the reference device during entry, scroll and exit.
