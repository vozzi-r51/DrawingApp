# Kids Drawing — Premium UI/UX Master Design Blueprint

**Status:** design and planning only. No source, asset, navigation or UI change accompanies this
document. Implementation starts only after explicit approval.
**Repository state audited:** `main` @ `a9ecf97` + Phase-2 fixes (1.22.0+26, 44 Dart files / 16,036
lines, 2 direct dependencies, 107 declared test cases, all green on CI).
**Audience:** the implementation agent and the art director who will build this.

| Document | Contents |
| --- | --- |
| **this file** | audit, quality gap, visual identity, decisions, screen inventory, navigation, world map + camera, level/activity experience, roadmap, risks, open questions |
| [`design-system.md`](design-system.md) | colour, typography, spacing, components, states, motion, sound, responsive landscape rules, accessibility + RTL |
| [`islands.md`](islands.md) | the seven island bibles, content mapping, locked/unlocked states, entry/exit transitions |
| [`studios.md`](studios.md) | Drawing / Painting / Colouring studio specifications and the artwork quality standard |

Deliverable map (§13 of the brief → where it lives): 1 audit → §2 · 2 gap analysis → §3 · 3 identity → §4 ·
4 design system → `design-system.md` · 5 screens → §6 · 6 navigation/flows → §7 · 7 world map + camera → §8 ·
8 islands → `islands.md` · 9 levels → §9 · 10 studios → `studios.md` · 11 artwork standards → `studios.md` §6 ·
12 motion → `design-system.md` §7 · 13 responsive → `design-system.md` §8 · 14 accessibility/localisation →
`design-system.md` §9 · 15 roadmap → §11 · 16 risks → §12.

---

## 0. The one-paragraph version

The app today is a warm, kind, competently built **portrait card app**: cream gradients, rounded "soft
3D" cards, emoji as iconography, five bottom tabs, fixed two-column grids. It is honest and safe, and it
already contains surprisingly deep content (32 hand-drawn pages, 24 story pages, 72 recorded clips, 21
vector animals, 10 games, 50 skills). It is **not** yet a premium storybook world, and it cannot become
one by redecorating: it needs a landscape-first shell, an authored 2.5D world map, a real component
library, and an artwork quality programme — in that order. The blueprint below specifies all four
without changing what children can already do, and it deliberately keeps the app offline, lightweight
and dependency-light (no 3D engine, no image-generation service, no runtime network).

---

## 1. Product vision and design principles

### 1.1 Vision

**A creative adventure world a child can walk into, with a professional studio inside it.**
The child lands on a storybook island world, travels to worlds with different personalities, plays a
short creative activity, and can always escape into a full studio where nothing is judged.

### 1.2 Principles (these decide every later argument)

1. **The canvas is sacred.** In a studio, ≥70 % of the screen is paper. Chrome never competes with the
   drawing.
2. **World is 3D-feeling, UI is 2D-crisp.** Depth sells the world; flat, sharp, legible components make
   it usable. Never a 3D button.
3. **One idea per screen.** A 4-year-old must be able to answer "what do I do here?" in one second.
4. **Nothing is punished.** No timers, no losing, no streaks that break. Missing a day costs nothing.
5. **Every screen has an owner character** who speaks, moves and reacts — the app's warmth comes from
   five characters, not from decoration.
6. **Premium = restraint + consistency.** Fewer elements, one icon language, one shadow family, one
   curve family, one type scale.
7. **Offline and light are features, not constraints to apologise for.** No network calls, no accounts,
   no analytics, no 3D runtime engine.
8. **Bilingual is native, not a translation layer.** Urdu is right-to-left in layout, not just in text.
9. **Nothing is dead.** A control a child cannot use is removed, not greyed.

### 1.3 Audience

| Age | Mode | Needs | Design consequence |
| --- | --- | --- | --- |
| 3–4 | Little Artist | cause→effect, big targets, audio naming | 72 dp targets, one-tap actions, no text dependency, very few choices visible |
| 5–7 | Big Artist | mastery, progression, "I made this" | level paths, badges, gallery pride, guided lessons |
| Parent | gate | trust, quiet, control | dashboard behind gate, no ads, plain language, local-only data |
| Adult artist (future) | studio | real tools | Painting Studio depth without polluting the child path |

---

## 2. Current UI/UX audit (verified in source, not from docs)

### 2.1 Screen inventory as it actually exists — 16 screens + 10 game screens

| # | Screen | File | Entry | Notes |
| --- | --- | --- | --- | --- |
| 1 | Home | `home.dart` | tab 0 | greeting card, 5 friends row, speech bubble, Daily card, Adventure card, 2-col menu grid (6 tiles) |
| 2 | Draw (studio) | `main.dart` → `DrawScreen`, `drawing_canvas.dart` | tab 1 | character header + full canvas |
| 3 | Designs | `designs_screen.dart` | tab 2 | 32 pages, 2-col grid, search, one "Art Library" card |
| 4 | Quick Colour | `colouring.dart` | Home tile | 4 simple pages, 2-col grid |
| 5 | Page colouring | `designs_screen.dart` | 3,4,6,7 | canvas + guided 1-2-3 bar + lamp toggle |
| 6 | Games | `games.dart` | tab 3 | vertical list of 10 cards + friends banner |
| 7–16 | Ten games | `games.dart` | 6 | each own scaffold, own colour world, 3 levels |
| 17 | Gallery | `gallery_parent.dart` | tab 4 | 2-col grid of flattened pictures |
| 18 | Gallery viewer | `gallery_parent.dart` | 17 | paged "show-off" frame with child's name |
| 19 | Stories | `stories_screen.dart` | Home tile | 4 stories |
| 20 | Story player | `stories_screen.dart` | 19 | page art + narration + progress |
| 21 | Art Lab (skills) | `skills_screen.dart` | Home tile | 50 skills, stars |
| 22 | Skill activity | `skills_screen.dart` | 21 | prompt + canvas + stars |
| 23 | Learn (letters/numbers) | `learning.dart` | Home tile | 8 letters, 10 numbers, tracing |
| 24 | Onboarding | `onboarding.dart` | first run | name, age, friend, language |
| 25 | Parent settings | `gallery_parent.dart` | gate | report, language, audio, age mode (dead), profile |
| 26 | Vector Art Library | `vector/vector_library_screen.dart` | card on 3 | 21 animals, 2-col grid, facts line |
| 27 | Vector colouring | `vector/vector_colour_screen.dart` | 26 | exact region fill, brush, undo/redo, zoom, export |

Navigation: **5 bottom tabs** (`IndexedStack`, all kept alive) + **11 imperative `Navigator.push` sites**.
There is no router, no named routes, no deep links, no back-stack restoration.

### 2.2 Layout reality — the landscape problem

| Finding | Evidence | Consequence |
| --- | --- | --- |
| **No orientation policy at all** | no `SystemChrome.setPreferredOrientations`, no `screenOrientation` in the manifest | the app rotates freely; every layout is tuned for portrait |
| **Every main grid is a fixed 2 columns** | `home.dart:73`, `designs_screen.dart:94`, `colouring.dart:27`, `gallery_parent.dart:67`, `vector_library_screen.dart:64` | in 16:9 landscape each card becomes ~400 dp wide with a squashed aspect — the single biggest "not designed" tell |
| Game grids are fixed too | `games.dart` 7 / 4 / 3 / 3 / 2 columns | the 7-column board is cramped on small landscape widths and stranded on tablets |
| **No breakpoints, no `LayoutBuilder` policy** | only `DrawingCanvas` uses `LayoutBuilder` (for canvas size) | tablets get the phone layout stretched, small phones get clipping |
| Fixed paddings everywhere | e.g. `EdgeInsets.fromLTRB(16, 10, 16, 120)` on Home | the 120 dp bottom pad is a portrait bottom-bar allowance; wrong in landscape |
| Text scaling hard-clamped | `main.dart:63` `withClampedTextScaling(0.9, 1.3)` | protects layout, but caps accessibility at 1.3× |

### 2.3 Visual language reality

| Element | What exists | Verified detail |
| --- | --- | --- |
| "3D" | **not 3D** — gradients, double shadows, translate-on-press | `theme3d.dart`: `K3D.depth()` = warm shadow + white inner highlight; `Button3D` shifts 4 dp when pressed |
| Background | 3-stop cream gradient + 2 radial glows per screen | `Screen3D` |
| Palette | cream `#FFF6E9`, ink `#4A3728`, peach/mango/mint/sky/grape/rose | fixed; 8 section accents |
| Type | system font stack + `Noto Nastaliq Urdu` **fallback only** | **no font files are bundled** — Urdu rendering depends on the device |
| Iconography | **emoji as primary iconography** | 36 emoji in `art_library`, 43 in `games`, 17 in `home`; `Icon3D(emoji:)`; Material icons used separately for tools/nav |
| Cards | one `DepthCard` for almost everything | uniform: every surface is the same rounded gradient card |
| Characters | 5 avatar PNGs, animated with transform + lip-sync pulse, 6 moods | `avatar_animation.dart` — genuinely good, keep |
| Stamps/shapes | 6 emoji stamps | emoji again (device-dependent look) |
| Illustration | 32 PNG pages, 24 story pages, 21 vector pages | line art on white, thick outlines |

### 2.4 Interaction reality

* Gestures: tap everywhere; drag only on canvas; **no swipe, no long-press for children** (only the
  parent gate uses long-press), no pinch except vector colouring.
* Feedback: press transform on `Button3D`; `SnackBar` toasts; **1 `Semantics(` in the whole app**
  (the colour swatch) — no other accessible labels.
* Motion: implicit `AnimatedContainer`/`AnimatedOpacity` at 110–200 ms; **no page transitions of its own**,
  no shared-element transitions, no camera movement.
* Sound: voice clips + one music loop; **no sound effects** (no tap/plop/sparkle SFX exist in
  `ci-assets`), and ducking is implemented.
* Empty/loading/error states: gallery has a real empty state; other lists have none; missing assets fall
  back silently via `catch (_)` (13 sites).

### 2.5 Content reality (what a world map would actually contain)

| Surface | Count | Verified |
| --- | --- | --- |
| Colouring pages | 32 across 10 categories (3–4 each) + 4 `quick` | `art_library.dart` |
| Story pages | 4 stories × 6 = 24, all mapped | `stories_data.dart` |
| Vector pages | 21 (20 animals + elephant), 536 colourable parts | `animal_library.dart`, metrics |
| Games | 10, each with 3 levels (verified all ten) | `games.dart` |
| Art Lab skills | 50 in 8 groups (Fine Motor 7, Lines & Shapes 7, Colours 6, Patterns 6, Nature 6, Animals & People 6, Imagination 6, Storytelling 6) | `skills_data.dart` |
| Learn | 8 letters, 10 numbers | `learning.dart` |
| Characters | 5 (Noor, Coco, Bobo, Zimal, Haroon) × 72 bilingual lines | `dialogues.dart` |
| Recordings | 72 clips + 1 music loop; **story 4 (Bobo) has none** | `ci-assets/audio` |
| Badges | 12 | `badges.dart` |

**Content honesty:** any island design must be built from these counts. There is no "Space Galaxy" content
beyond 3–4 space pages; "Little Inventors" has machines/superheroes pages and imagination prompts, not a
curriculum. The blueprint marks every island's *existing* vs *needed* content (§`islands.md`).

---

## 3. Professional visual quality gap analysis

Scored against a premium children's-app bar (Procreate/Toca/Sago-class polish, offline constraints kept).
Severity: **S1 blocker · S2 major · S3 moderate · S4 polish**.

| Axis | Current | Bar | Gap | Sev |
| --- | --- | --- | --- | --- |
| Orientation & layout system | portrait cards, fixed 2-col | landscape-first, breakpoint-driven | no system exists | **S1** |
| World / sense of place | a menu list of cards; no place | authored world with camera, islands, personality | nothing to build on yet | **S1** |
| Iconography | emoji (renders differently on every device) | one authored icon family + illustrated hero objects | looks amateur on some devices | **S1** |
| Artwork quality (characters) | parametric `mammal()` body: 15 of 20 animals share one silhouette; horse has no long neck/hooves, cat has a generic body | species-true silhouette, expression, character | needs an art programme, not a tweak | **S1** |
| Typography | **no bundled fonts**; system fallback; one scale | bundled display + text faces, 6-step scale | identity depends on the phone | **S2** |
| Component variety | one `DepthCard` for 90 % of surfaces | 8–10 purposeful components with real hierarchy | everything reads at same importance | **S2** |
| Screen transitions | default Material | choreographed camera + island transitions | adds no wonder | **S2** |
| Sound feedback | voice + music only | soft SFX vocabulary for touch/plop/success | silent interactions feel inert | **S2** |
| Accessibility | 1 semantic label, text max 1.3× | labels everywhere, 1.5× text, 4.5:1 | not reachable for low-vision | **S2** |
| Empty / loading / error states | 1 of 16 screens has one; failures are silent | every screen has 4 states | feels broken when something is missing | **S2** |
| Studio interface | canvas + emoji toolbar row | 3 distinct studios with rails, opacity, redo, zoom | thin for "professional" claim | **S2** |
| Depth craft | one shadow pair reused | light direction, occlusion, layered parallax | flat, not "storybook" | **S3** |
| Illustration consistency | PNG pages (thick ink) + vector animals (thin) coexist | one line-weight and palette family | two art styles side by side | **S3** |
| Rewards | 12 badges, a toast | a moment: celebration, character, collection | no emotional peak | **S3** |
| Personalisation | name + friend + language | child's art used as world decoration | no ownership | **S4** |

**What is already at or above the bar (protect it):** the 5-character warmth + lip-sync; the "never
punish" rule set; the guided 3-step colouring idea; the vector engine's exact hit-testing and real
undo/redo; the offline/asset pipeline; the bilingual content depth (72 lines/friend, 50 skills, 24 story
pages).

---

## 4. Final product visual identity

### 4.1 Art direction

> **"A handmade storybook that happens to be a studio."**
> Painted paper textures, warm lamplight, soft gouache foliage, hand-inked outlines with a slight
> wobble, and colour that is rich but never neon. Interfaces are clean cut-paper layers laid *on* the
> painted world — precise, quiet, and always readable.

**Three materials, used consistently:**

| Material | Where | Rules |
| --- | --- | --- |
| **Painted gouache** (matte, textured, soft edges) | world map, island grounds, scenery, decorative props | baked lighting, no live gradients; one light source per island (sun side is always upper-left) |
| **Cut paper** (flat fill + 1.5 dp warm outline + 1 soft shadow) | all UI panels, cards, buttons, sheets | radius 20/28, shadow `0 8 20 rgba(90,62,40,.18)` + inner top highlight 1 px |
| **Ink & wash** (illustrated line art) | colouring pages, character line art, studio stamp tips | one ink colour per family, 5 units at a 400-unit page, rounded caps, slight taper |

**Depth model (this is what makes it read as 3D):**
1. **Three parallax planes minimum** per world view: sky/far (0.15×), midground (0.45×), island (1.0×),
   foreground props (1.25×).
2. **Every plane gets a different blur + contrast**: far = −12 % contrast, +2 px blur; island = sharp;
   foreground = +6 % contrast.
3. **One light direction per island, baked into art.** UI shadows always match that direction on that
   island.
4. **No live 3D transforms on art** except camera dolly (uniform scale + translate). No perspective
   skew on painted art — it breaks the gouache illusion instantly.

### 4.2 The 3D decision (explicit, with trade-offs)

The brief asks for a 3D world map with camera movement. **There is no 3D in the app today** (no engine,
no models, no depth). Three ways to deliver that feeling:

| Option | What it is | Cost | Risk | Verdict |
| --- | --- | --- | --- | --- |
| A. Real-time 3D engine (`three_dart`, `flutter_gl`, `scene`) | imported glTF islands, true perspective camera | +1 heavy dependency, +8–15 MB models, GPU-heavy, shader/GL bindings are fragile on low-end Android | high; contradicts "lightweight, offline, low-end phones" | **Reject** |
| B. **Authentic 2.5D diorama** | each island authored as 4–6 painted layers; camera = animated scale+translate with per-layer parallax; hit regions as invisible paths | art time only; zero new dependencies; 60 fps everywhere | needs art direction discipline | **Adopt** |
| C. Baked video/frame sequences | pre-rendered camera flights | huge files, no interactivity | dead end | **Reject** |

**Adopted: Option B.** The UI contract is written so it can be swapped for real 3D later without a
redesign: everything talks to a `WorldCamera` (offset, scale, focus) and a `WorldLayer` list. If a future
device class makes 3D cheap, only the renderer changes.

**Naming honesty:** in code and docs this is `2.5D` / "painted depth". Marketing language may say 3D;
engineers must not assume a 3D engine exists.

### 4.3 Identity signature (how you recognise the app in one screenshot)

1. Cream paper canvas with a warm inner glow; everything sits on it.
2. Islands are **round-topped green hills with a landmark silhouette** (each island's landmark is unique
   and readable at 48 dp).
3. A character is always present on screen, bottom-left, at 20–26 % screen height, slightly overlapping
   the UI edge.
4. One accent colour per island (never more), used for the level path, focus ring and the island's
   landmark.
5. Ink-outlined shapes, no black shadows, no blue-grey UI.
6. Bilingual ribbon: the current language is shown as a paper tag, never a toggle in the child area.

### 4.4 Do / don't

| Do | Don't |
| --- | --- |
| one light source, baked into art | drop shadows in three directions |
| 2–3 hues per island + paper neutrals | rainbow gradients across screens |
| hand-inked 5-unit outlines | 1 px hairlines or 12 px cartoon outlines |
| one icon family, 3 dp rounded stroke | emoji as navigation icons |
| motion that explains a spatial change | motion that decorates |
| character reaction on every success | confetti on every tap |
| empty space around the canvas | a toolbar down both sides |

---

## 5. Decisions: KEEP / IMPROVE / REDESIGN / REPLACE / REBUILD

Every major component classified, with the reason. **Nothing is kept merely because it exists.**

| Component | Verdict | Why |
| --- | --- | --- |
| 5 characters + `avatar_animation` (6 moods, lip-sync, bob) | **KEEP** | the app's warmth; already expressive and cheap; extend moods, don't replace |
| Dialogue library (72 lines × 5, bilingual) | **KEEP**, extend | deep, child-appropriate, already category-mapped |
| Voice clips + ducking | **KEEP** | 72 human recordings, offline, correct approach |
| Music loop | **IMPROVE** | one loop for a whole world map; give each island a 20–40 s variant (authored, not generated) or a per-island pitch/tempo layer over the existing loop |
| Guided 3-step colouring (`ThreeStepBar`) | **IMPROVE → KEEP CONCEPT** | excellent pedagogy; restyle as a paper ribbon with 3 stamps |
| Vector engine (`Path.contains` fill, undo/redo, save, PNG export, parity gate) | **KEEP (core)** | technically superior to the raster canvas; this is the studio engine |
| Raster canvas (flood fill, strokes, stamps) | **REDESIGN** | fixes shipped for save fidelity, but model is single-layer; move to the vector engine's edit-stack model (roadmap Phase C) |
| Parametric `mammal()` composer (15 animals) | **IMPROVE, then partially REPLACE** | it guarantees colourability but flattens anatomy; keep it for *background/simple* species, hand-author hero species (horse, cat, deer, owl) |
| 32 PNG colouring pages | **KEEP** | good content, right line weight; re-label and re-categorise for islands |
| 24 story pages | **KEEP** | complete; story 4 needs its recording |
| 10 games | **IMPROVE** | rules are right (no timers, 3 levels); presentation is a list of cards, not island arcades |
| 50 skills (Art Lab) | **IMPROVE** | content is strong, screen is a list; becomes island lesson paths |
| 12 badges | **IMPROVE** | good triggers; no ceremony, no collection surface |
| `DepthCard` (one card for everything) | **REPLACE** | collapses hierarchy; replace with a component set (tile, level node, sheet, ribbon, panel, hero card) |
| `Button3D` | **IMPROVE** | press-shift is good; needs 4 sizes, icon slot, disabled/locked/loading states |
| `Screen3D` (cream gradient + 2 glows) | **REPLACE** | background becomes per-world scene; keep a neutral variant for settings/parent only |
| Emoji iconography | **REPLACE** | device-dependent rendering; replace with an authored icon set + 3D-ish illustrated hero objects |
| Material `NavigationBar` + `IndexedStack` (5 tabs) | **REBUILD** | 5 permanent tabs contradict a world map; replace with World → Island → Level hierarchy + one persistent "Studio" entry + one "Gallery" entry |
| Imperative `Navigator.push` (11 sites) | **IMPROVE** | introduce a single route table + typed transitions; keeps Flutter's `Navigator` (no new dependency) |
| `theme3d.dart` tokens | **IMPROVE → evolve into `design-system`** | values are decent; needs tokens, not a god-class |
| `l10n.dart` + `ui_strings.dart` + inline ternaries | **REBUILD** | three mechanisms; one registry with coverage tests |
| Parent gate (2 s hold + 2-digit addition, English only) | **REDESIGN** | needs to be genuinely parent-proof and bilingual, but still 5 seconds long |
| Parent settings (2 dead switches) | **IMPROVE** | remove dead controls, add real ones (reset path, second child, gallery export) |
| Onboarding (4 steps) | **IMPROVE** | good flow; needs landscape layout and the world as its last step |
| Learn (letters/numbers tracing) | **IMPROVE** | keep; becomes a "Writing Nook" location on Colour Kingdom or Inventors |
| Gallery (grid + show-off viewer) | **IMPROVE** | viewer is the emotional peak; keep the frame idea, add a wall/album metaphor and export |
| Home (list of cards) | **REBUILD** | becomes the world map |
| Global chrome (AppBar + bottom bar) | **REBUILD** | world has no app bar; studios have their own top rail |
| Test suite (107) | **KEEP**, extend | good engineering culture; add golden tests for the design system |

---

## 6. Proposed screen architecture

Legend: **[E]** exists · **[E+]** exists, improved · **[N]** new · Every screen lists purpose, layout,
hierarchy, components, interactions, states.

### 6.0 App shell

```
AppShell
├── WorldRoot            (the only "home"; no bottom tab bar)
│   ├── WorldMap         [E→N]  painted map + camera
│   ├── IslandScene      [N]    island ground + level path + guide character
│   ├── LevelPreview     [N]    bottom sheet over the island
│   └── ActivityHost     [N]    full-screen activity, returns to island
├── StudioRoot           [E+]   one entry: Drawing / Painting / Colouring studios
├── GalleryRoot          [E+]   wall → viewer → export
└── ParentRoot (gated)   [E+]   dashboard, settings, profiles, safety
```

Persistent furniture: **none** in the world (immersive); a paper "tab rail" (3 destinations: World,
Studio, Gallery) appears only on tablet ≥600 dp and after the child has entered a studio once, so the
first-ever experience is purely the world.

### 6.1 World map — `WorldMapScreen` [REPLACE of Home]

* **Purpose:** be the place; show 7 islands, their states, and today's adventure.
* **Layout (16:9):** painted map fills the frame. `SafeArea` insets only. Islands laid out on a
  hand-placed constellation (not a grid). Character guide stands bottom-left with a 2-line bubble.
  Top-left: child name + stars on a small paper ribbon. Top-right: language tag, parent lock.
  Bottom-centre: a single wide "Continue adventure" paper button (deep-links to the current step).
* **Hierarchy:** 1) islands, 2) guide bubble, 3) continue button, 4) ribbons.
* **Components:** `WorldMap` (layers + hit regions), `IslandMarker` (landmark silhouette + focus ring +
  lock), `GuideCharacter`, `PaperRibbon`, `DailyMissionPill`.
* **Interactions:** tap island → camera dolly (§8); tap-and-hold island → name spoken; drag map edge →
  gentle parallax pan (max 24 dp, springs back); two-finger pinch disabled (children pinch by accident).
* **States:** new child (only Colour Kingdom + free Studio lit, others dimmed with "soon"); returning
  (current island pulses); all-done (fireflies + a "make anything you like" invitation); loading (guide
  waves while art warms); error (missing art → painted placeholder hill, never a blank screen).

### 6.2 Island scene — `IslandSceneScreen` [N]

* **Purpose:** choose a level inside a world.
* **Layout:** island ground occupies lower 65 %; the level path winds upward in 2.5D with 6–10 nodes;
  landmark sits top-right with the guide; back paper-arrow top-left; a slim "free drawing" door always in
  the lower-right of the island (never locked).
* **Hierarchy:** current node > next node > completed > locked; landmark + guide secondary.
* **Components:** `LevelPath`, `LevelNode` (64 dp, 3 states), `Landmark`, `GuideCharacter`, `FreeDrawDoor`,
  `IslandTitle3D`.
* **Interactions:** tap node → `LevelPreview` sheet; drag path → scroll nodes (no free camera inside the
  island; predictable); back → camera zoom-out to map (reverse of entry).
* **States:** intro (first visit plays a 1.2 s camera settle + guide line), mid, complete (landmark
  celebrates, new node unlocks with a light streak), locked node tapped → guide explains what to do next
  (never a dead "locked" dialog).

### 6.3 Level preview — `LevelPreviewSheet` [N]

* **Purpose:** let the child say yes.
* **Layout:** paper sheet, 38 % screen height, slides from bottom 260 ms; left: preview (page thumbnail or
  3-frame mini animation); right: title (bilingual), objective in one child sentence, 3 difficulty pips,
  reward (1–3 stars), big `Button3D` "Let's make it".
* **Interactions:** swipe down / tap scrim to dismiss (never punishes); start → `ActivityHost`.
* **States:** unplayed, best-score, replay, "needs a colouring page" fallback.

### 6.4 Activity host — `ActivityHostScreen` [N]

* **Purpose:** one consistent frame for 27 different activities so a child always knows where they are.
* **Layout:** immersive; top-left back paper-arrow; top-right star/exit; a thin paper progress ribbon;
  content area; the owning character peeks in from a corner during transitions only.
* **Interactions:** back = exit with "keep going?" only if progress exists; system back mirrors it.
* **States:** intro (objective spoken), playing, success (character celebrates, stars fly to the ribbon),
  paused (only for stories), error.

### 6.5 Drawing Studio [E+]

Full spec in `studios.md` §2. Summary: paper-first canvas, left tool rail (pencil, crayon, marker, eraser,
stamp), right palette rail, top rail (back, undo, redo, save), bottom hint strip. Landscape two-rail layout;
tablet adds zoom + shapes.

### 6.6 Painting Studio [N]

`studios.md` §3. Adds brush family, size, opacity, blend-lite, wet-edge strokes, 3 paper surfaces.

### 6.7 Colouring Studio [E+]

`studios.md` §4. Region fills (vector-exact), curated palettes, guided ribbon, "fill the rest" helper,
no eraser. Used by every colouring activity and both raster and vector page families.

### 6.8 Art Library — `ArtLibraryScreen` [E+ = Designs + Vector Library merged]

* **Purpose:** browse colouring content by *world* not by file folder.
* **Layout:** landscape: left vertical category rail (island-coloured chips with counts), right 4–6 column
  grid (breakpoint-driven), top search paper field, bottom-right continue-where-you-left-off card.
* **Components:** `CategoryRail`, `PageCard` (line-art thumbnail, title bilingual, guided-step dots,
  favourite pin), `SearchField`, `EmptyState`.
* **States:** default, searching (instant filter, no network), no results (guide suggests a category), all
  done (invitation to vector library).

### 6.9 Guided Drawing Lessons [E+ = Art Lab 50 skills]

* **Purpose:** teach a real drawing skill through 3 gentle steps.
* **Layout:** split 40/60 on tablets (lesson illustration | canvas), stacked on phones landscape (canvas
  keeps 65 % width).
* **Components:** `StepRibbon`, `LessonCard`, `ReferenceArt`, `StarStrip`.
* **States:** unplayed, in-progress (step n/3), complete (star + guide praise), mastered (3 stars).

### 6.10 Creative learning — `LearningNookScreen` [E+ = Learn]

Letters and numbers tracing; adds stroke-order hints and a "your name" mode using the child's profile name.

### 6.11 Games arcade [E+ = Games]

* **Purpose:** keep the ten games but make them a place.
* **Layout:** island arcade shelf: 2 rows of 5 illustrated cabinets, each showing its character; not a
  vertical list. Landscape-first, scrolls horizontally on tablets.
* Games themselves keep their current screens (they are complete and tested) but adopt the new chrome
  (`ActivityHost`) and token palette.

### 6.12 Stories — `StoryLibraryScreen` + `StoryReaderScreen` [E+]

* **Layout:** library = 4 book covers standing on a shelf; reader = full-bleed page art, narration text in
  a paper ribbon, page-turn curl transition, character reading in the corner.
* **States:** unread, in-progress (bookmark), finished (ribbon); missing audio → text-only, never wrong
  voice (fixes the story-4 mismatch).

### 6.13 Art Gallery — `GalleryWallScreen` + `ArtworkViewerScreen` [E+]

* **Layout:** a wall of pinned pictures (3–5 per row by width), newest first; viewer = framed art with the
  child's name, swipe between pictures, buttons: save to device, print/share (parent gate), delete (gate).
* **States:** empty (a framed blank paper with a pencil invitation), full, viewer, deleting.

### 6.14 Saved projects — `ProjectsScreen` [N]

Unfinished canvases (autosaved every 20 s while in a studio). Prevents the #1 child frustration: losing a
drawing mid-way.

### 6.15 Achievements — `BadgeShelfScreen` [E+ = badges_screen]

12 trophies on a wooden shelf, earned ones cast a warm glow; tapping a badge makes the owning character
explain what earned it. Progress bars stay.

### 6.16 Child profile — `ProfileScreen` [E+ = part of onboarding]

Name, age, friend, favourite colour; used across the world (name on gallery frames, friend as guide).
Second child support (see §12 risk R9).

### 6.17 Parent dashboard — `ParentDashboardScreen` [E+ = parent report + settings]

Behind the redesigned gate. Sections: this week (what was finished), creations (count + export all),
progress (path, stars, skills), controls (voices, music, talk amount, text size, language, age mode *that
works*), data (reset path, delete art, second child), about (offline promise, no data leaves device).

### 6.18 Help & onboarding — `OnboardingFlow` + `HelpScreen` [E+]

Onboarding: language → name → age → friend → *world reveal* (first camera dolly doubles as the tutorial).
Help: 4 illustrated cards (draw, colour, choose a world, ask a grown-up), readable by a parent.

### 6.19 Settings — merged into the dashboard, no separate child-facing settings.

---

## 7. Navigation and user flows

### 7.1 Hierarchy

```mermaid
graph TD
  O[Onboarding] --> W[World Map]
  W -->|tap island| I[Island Scene]
  I -->|tap node| P[Level Preview]
  P -->|start| A[Activity Host]
  A -->|success| R[Reward moment]
  R --> I
  I -->|reverse camera| W
  W -->|studio door| S[Studio picker]
  S --> D[Drawing Studio]
  S --> PA[Painting Studio]
  S --> C[Colouring Studio]
  W -->|gallery door| G[Gallery Wall]
  G --> V[Artwork Viewer]
  W -->|parent lock| PD[Parent Dashboard]
  A -.->|allocate content| LIB[(Art Library / Stories / Games / Lessons)]
```

### 7.2 Back behaviour (one rule, no surprises)

`Back` always reverses the *last spatial move*: activity → island, island → map, map → "want to leave?"
paper prompt (only place with a confirm). Studios: back → studio picker, with **autosave**, never a
"discard?" dialog.

### 7.3 First-run flow (target 45 seconds to first colour)

```mermaid
sequenceDiagram
  child->>Onboarding: opens app
  Onboarding->>child: language (2 big cards)
  Onboarding->>child: name (optional, skip allowed)
  Onboarding->>child: age band (2 cards) → sets Little/Big
  Onboarding->>child: pick a friend (5 characters, each waves+says hello)
  Onboarding->>World: camera dolly reveals Colour Kingdom
  World->>child: guide: "Yeh rangon ki duniya hai — chalo!" (bilingual)
  child->>Activity: taps the first glowing node
```

### 7.4 Session loop (returning child, ≤3 taps to anything)

Map → island → node → activity = 3 taps. Studio = 2 taps from map. Gallery = 2 taps.

---

## 8. World map and 2.5D camera specification

### 8.1 Authoring space

* World authored at **2400 × 1350 logical units** (16:9). All island positions and hit paths are in this
  space, so any screen aspect just changes the camera framing, never the layout constants.
* Islands occupy a hand-placed constellation: Colour Kingdom centre-left (first), Animal Forest upper
  right, Nature Garden lower left, Shape & Pattern mid-right, Space Galaxy far upper right, Storybook Land
  lower right, Inventors Lab far lower left.

### 8.2 Layers per world view (5 max, this is a budget)

| Layer | Parallax | Blur | Content |
| --- | --- | --- | --- |
| L0 sky | 0.05 | 0 | painted sky, sun/moon, distant clouds |
| L1 far | 0.18 | 2.0 | mountain/sea silhouettes, 12 % desaturated |
| L2 mid | 0.42 | 0.8 | neighbouring hills, trees, distant island edges |
| L3 island | 1.00 | 0 | islands, paths, landmarks, interactive art |
| L4 fore | 1.22 | 3.0 | foreground grass/leaves at the frame edges (12 % of height, vignette) |

**Art budget:** each layer ≤ 2048 px wide, WebP q85 (≈120–260 kB each) → **≈1.0–1.4 MB per world view**;
7 islands ≈ 8–10 MB total. Cache 1 world view in memory at a time (decoded ≈ 6 MB at 2048×1152 RGBA).

### 8.3 Camera model

```dart
class WorldCamera {            // conceptual contract, not code to copy
  final Offset focus;          // world-space point at screen centre
  final double scale;          // 0.55 overview … 2.60 island focus
  final String? focusIslandId; // drives ring, label, hit-test priority
}
```

| Moment | From → To | Duration | Curve | Layer behaviour |
| --- | --- | --- | --- | --- |
| App open / map reveal | 0.55 → 0.72 | 900 ms | `easeOutCubic` | L0–L4 drift in from 1.06× |
| Island focus | current → 1.00 centred on island | 620 ms | `easeInOutCubic` | parallax differential = (scale−1) × factor → sells depth |
| Island enter (portal) | 1.00 → 2.60 toward landmark | 720 ms | `easeInOutQuart` | L4 fades to 0, L3 gains contrast |
| Island exit | reverse of enter | 560 ms | `easeInOutCubic` | — |
| Nudge | ±12 dp | 260 ms | `easeOutBack` (overshoot 1.02) | whole world shifts, never the UI |
| Locked island tap | 0 → 0.97 ×1 tap | 140 ms | `easeOut` | island shakes 3 dp + guide line |

**Depth cues used (all cheap):** parallax differential, focus blur by layer, contrast ramp, tap ripple
that *originates on the island plane*, and a 90 ms staggered guide reaction. No perspective matrices.

### 8.4 Hit-testing and focus

* Each island has an **invisible `Path`** in world space (hand-drawn, ~10 % larger than the art) plus a
  minimum 88 × 88 dp touch box so a small island is still easy.
* Focus ring: painted halo + 3 dp accent outline + the island name in cut-paper letters rising 8 dp.
* Only the focused island animates ambient motion (smoke, birds) to save frames.
* Islands behind the foreground layer are still tappable (hit test ignores L4 except in its 12 % band).

### 8.5 Responsive framing

| Shortest side | Camera default scale | Islands visible | Notes |
| --- | --- | --- | --- |
| < 360 dp (small phone landscape) | 0.62 | 4–5 | ribbons compress to icons |
| 360–599 dp (phone) | 0.66 | 5–6 | default |
| 600–899 dp (small tablet) | 0.72 | all 7 | tab rail appears |
| ≥ 900 dp (large tablet) | 0.78 | all 7 + labels always on | guide at 22 % height |

### 8.6 Performance contract

* Target **60 fps** during camera moves on a 4-year-old mid-range Android; 30 fps floor on Android Go.
* Camera animation must be a single `AnimationController` → `AnimatedBuilder` rebuilding **transform only**;
  layers are `RepaintBoundary` + `Image` widgets, so a camera move costs one transform and no relayout.
* No image decode on the camera path: the focused island's layers are preloaded before the dolly starts
  (a 120 ms "warming up" beat the guide covers with a line).
* Memory ceiling: ≤ 40 MB graphics for the world view + studios; the studio is a separate route so world
  layers are released on entry.

---

## 9. Level and activity experience

### 9.1 Progression model

* **Islands** unlock one at a time (Colour Kingdom → Animal Forest → Nature Garden → Pattern Island →
  Storybook Land → Space Galaxy → Inventors Lab), but **every island's first two levels are open the
  moment the island is**, and **Studio, Gallery, Art Library, Stories and all ten games are never locked**.
  Progression guides; it never withholds creativity. (This deliberately reverses the current gate that
  hides tabs, which is what caused the shipped deadlock.)
* **Levels** per island: 6–10 nodes. States: `locked` (needs previous node), `available`, `current`
  (pulsing), `completed 1–3★`, `mastered` (all stars + a bonus node).
* A level is one activity instance: colouring page, lesson, mini-game, story page, tracing set.
* Stars: 1 for finishing, 2 for finishing the guided steps, 3 for finishing without hints. **Never lost.**

### 9.2 Level node anatomy (64 dp)

```
   ╭───────────╮        ring colour = island accent
   │  ★★☆      │        progress dots
   │  [thumb]  │        page/lesson/game thumbnail (line art tinted)
   │  Colour   │        bilingual 2-word title
   ╰───────────╯
      ▾ stem            2.5D path stem, painted
```

### 9.3 Activity preview contract (what the sheet must always contain)

1. What it is (one line, child language, both languages).
2. What I will do (verb first: "Colour the tiger", "Draw a snail").
3. How long it feels (3 pips, never minutes).
4. What I get (1–3 stars, and the badge if it is the one that completes it).
5. One big button. No secondary button except close.

### 9.4 Reward moment (single, reusable)

0 ms success → character enters from the edge, 180 ms hop, praise line plays; 220 ms stars fly along a
curve into the ribbon; 400 ms node stamps; 900 ms new node glows; 1.6 s the guide asks "phir se?" or
"naya?" (two paper buttons). **No confetti storms, no sound stacking, no auto-advance.**

### 9.5 Never punish

* No timers, no countdowns, no "wrong", no losing, no streak loss, no locked-out-of-studio.
* A wrong answer in a game is reframed: the character says the encouraging line and the wrong option
  gently fades but stays.

---

## 10. Studio direction (summary — full spec in `studios.md`)

Three genuinely different experiences, not one canvas with different chips:

| | Drawing Studio | Painting Studio | Colouring Studio |
| --- | --- | --- | --- |
| Feeling | sketchbook, dry media | easel, wet media | colouring book, one tap |
| Primary tool | pencil/crayon, stamps | brush + opacity + wet edge | bucket + curated palette |
| Canvas share | 72 % | 76 % | 70 % (page art centred) |
| Chrome | left rail 5 tools, right palette 12 | left rail 8 tools, right brush panel | bottom palette tray, top ribbon |
| Undo | 20 steps | 20 steps | paint ops |
| Eraser | real eraser (destination-out) | soft eraser | none (region re-fill instead) |
| Zoom | tablet only | yes, 0.5–4× | pinch 0.8–3× (page art) |
| Signature | paper grain + stamp plop | texture-tipped wet strokes | exact region fill + guided ribbon |

Technical honesty: no GPU shaders exist in Flutter's `Canvas` API, so "watercolour" is a **texture-tipped,
two-pass stroke with slight jitter and a lighter edge** — beautiful on 60 fps paths, not a simulation. It
must be authored as brush-tip PNG/vector tips (5–9 tips), not invented per-frame noise.

---

## 11. Implementation roadmap (independently testable phases)

Each phase ships, is verified by CI, and leaves the app usable. **No phase depends on a new runtime
dependency** except the font assets noted.

| Phase | Scope | Proof it works | Est. |
| --- | --- | --- | --- |
| **A. Foundations (landscape + tokens)** | orientation lock (manifest `sensorLandscape` + `SystemChrome`), `WorldScaffold` with safe-area + breakpoint policy, replace fixed 2-col grids with responsive column count, token extraction from `theme3d.dart` → `design_system.dart` (colours/spacing/radius/shadow as consts), text scale up to 1.5 | golden tests at 4 sizes (640×360, 800×480, 1024×600, 1280×800) in both languages; no overflow warnings | 3–4 d |
| **B. Component library** | `Button3D` v2 (4 sizes, states), `PaperSheet`, `PaperRibbon`, `LevelNode`, `IslandMarker`, `CategoryRail`, `SearchField`, `EmptyState`, `LoadingState`, `ErrorState`, `PaperTag`, icon set (12 glyphs) replacing emoji in chrome | component gallery screen + golden tests; emoji audit shows chrome emoji at 0 | 4–5 d |
| **C. Art pipeline for worlds** | extend `tool/artwork` to bake layered island art (SVG → WebP), asset pipeline extension (`.b64` for WebP), size budget check in CI, art spec written for the illustrator | CI fails if a world view exceeds 1.5 MB or if a layer's aspect drifts; sample island (Colour Kingdom) renders in the app | 5–7 d |
| **D. World map + camera** | `WorldMap` renderer, `WorldCamera`, parallax, focus ring, hit-testing, locked/nudge behaviour, guide presence, "continue adventure" pill | widget tests for camera targets + golden at 3 breakpoints; 60 fps check on device | 6–8 d |
| **E. Island + level system** | `IslandScene`, `LevelPath`, `LevelNode` states, `LevelPreviewSheet`, `ActivityHost`, reward moment, progress persistence (reuses `ProgressStore`) | tests: unlock logic, star maths, back-stack reversal; end-to-end flow test | 6–8 d |
| **F. Studios** | `StudioPicker`, Drawing Studio rail layout, Painting Studio (brush tips, opacity, blend-lite), Colouring Studio on the vector engine, autosave + Projects, real eraser + fill-aware undo | pixel tests for stroke/erase/fill/save; undo/redo stack tests; frame-time budget test | 10–14 d |
| **G. Artwork quality programme** | hero-species redesign (horse, cat, deer, owl first), anatomy gates (silhouette-at-64 px test, proportion ranges, part-count minimums), palette harmonisation of the 32 raster pages | new automated gates in `test/vector_*`; visual review checklist per page | 8–12 d (art-bound) |
| **H. Content placement** | map the 32 pages / 50 skills / 10 games / 4 stories into islands; build the remaining 5 island scenes | every island has ≥ 6 levels from existing content; content map in `islands.md` matches code | 5–7 d |
| **I. Gallery, rewards, parent** | gallery wall + viewer + export, badge shelf ceremony, redesigned gate, real dashboard (remove dead switches, add reset/second child) | gate tests (child cannot pass), export test, a11y labels | 4–6 d |
| **J. i18n + a11y hardening** | single string registry + coverage test, parent area localised, semantic labels on every interactive component, contrast pass, reduced-motion support | coverage test fails on a missing Urdu key; a11y checklist | 4–5 d |
| **K. Polish & perf** | transitions, sound feedback vocabulary, empty/loading/error everywhere, `shouldRepaint` correctness, lazy world layers, startup budget, store-readiness (signing, icons, iOS decision) | perf logs, golden sweep, release checklist | 6–8 d |

**Critical path:** A → B → C → D → E. Studios (F) can run in parallel with D/E once B is stable.

---

## 12. Technical risks and dependencies

| # | Risk | Impact | Mitigation |
| --- | --- | --- | --- |
| R1 | **Art production is the bottleneck**, not code: 7 world views + hero species rework = the largest single cost | roadmap stalls waiting on art | phase C locks a written art spec + budget; ship islands with 1 fully painted island first, others in "painted placeholder" style |
| R2 | 2.5D camera cannot keep 60 fps if layers are large or decoded lazily | jank on low-end | one controller + transform-only rebuild; preload before dolly; hard size budget in CI; 30 fps floor fallback (drop L1 blur) |
| R3 | App size grows from 10.3 MB assets → ~20 MB with worlds + fonts | store listing, install friction | WebP q85, ≤1.4 MB/world, bundle one Latin + one Urdu font subset only, measure APK in CI |
| R4 | Fonts: bundling Urdu (Noto Nastaliq) adds ~1–1.5 MB; a display face adds ~200–400 kB | size vs identity | bundle Fredoka (Latin display, OFL) + Noto Nastaliq Urdu (subset to Urdu+Latin digits); verify OFL licensing |
| R5 | RTL layouts break painted art placement (mirroring art is wrong) | bilingual quality | mirror UI only; keep art anchored by *world* coordinates; golden tests in `ur` for every screen |
| R6 | Painting Studio expectations ("real watercolour") exceed what Canvas can do | disappointment | publish the technique honestly in-product ("texture brushes"), no fake promises; keep tool set small but perfect |
| R7 | Existing raster canvas is single-layer; fills bake into a bitmap | blocks real undo | adopted fix: move to vector edit-stack model in F (already prototyped in `vector_art_state.dart`) |
| R8 | Grey-market/low-RAM devices (Android Go, 1 GB) | OOM in world + studio | one world view decoded at a time, studio on its own route, image cache caps, `cacheWidth` on all world layers |
| R9 | Single child profile only | siblings share progress | Phase I adds a second profile slot (schema-versioned prefs) — data model change, needs care |
| R10 | 13 silent `catch (_)` sites hide missing art/audio | invisible breakage | new phases add `MissingAsset` placeholder + a debug counter; CI asset-existence test |
| R11 | Urdu string sprawl (3 mechanisms today) | untranslated leaks | Phase J registry + coverage test; block merge on missing key |
| R12 | Scope creep: "premium" invites infinite polish | never ships | every phase has a checklist and a golden-test gate; the blueprint is the contract |

**Dependencies to add (minimal, all offline):** none for runtime except **font assets** (bundled files,
not a package). Optional dev-only: `flutter_launcher_icons`. Explicitly **not** adding: 3D engine, Rive,
Lottie (would need `.json` animations — possible later, but adds a renderer dependency), any analytics, any
network package.

---

## 13. Open questions (answer before Phase A)

1. **Art**: who authors the 7 world views — commissioned illustrator, in-house, or generated by extending
   `tool/artwork`? The answer changes Phase C's duration by weeks.
2. **Landscape lock**: force landscape always, or keep a portrait fallback for phones? (Recommendation:
   force `sensorLandscape`; add a "turn me sideways" illustration for the first launch.)
3. **Progression**: confirm the blueprint's rule that Studio/Gallery/Games/Stories/Art Library are **never
   locked** (it reverses today's gating).
4. **Fonts**: approve bundling Fredoka + Noto Nastaliq Urdu (~1.4–1.9 MB) for identity?
5. **Painting Studio**: is "texture-brush painting" acceptable, or is the intent real media simulation
   (which would need a different engine and is out of scope for this app)?
6. **iOS**: scaffold iOS in this programme, or declare Android-only and revisit? (The target is currently
   a 4-file stub.)
7. **Second child profile**: in scope for this programme (Phase I) or later?
8. **Web**: keep the web build alive through the redesign (it constrains file-based artwork), or drop it?
