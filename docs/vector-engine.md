# Vector Art Engine — audit, plan and first prototype

This document is the architecture audit and implementation plan for the
programmatic SVG illustration system, plus the record of what the first
prototype (the baby elephant) actually ships.

Status of this change: **prototype only**. One illustration exists, the
existing raster colouring pages are untouched, and nothing bulk-generated was
added.

![Line art](images/vector-baby-elephant-line.png)
![Coloured with the engine](images/vector-baby-elephant-coloured.png)

---

## 1. Audit of what already existed

| Area | What was there | Consequence for the vector work |
| --- | --- | --- |
| Framework | Flutter (stable), `kids_drawing`, no state-management package, `ChangeNotifier` + singletons (`AppSettings`, `PlayerStore`, `ProgressStore`, `AudioService`) | The engine follows the same pattern: one `VectorArtState extends ChangeNotifier`, no new dependency. |
| Drawing canvas | `lib/drawing_canvas.dart` — strokes (`CanvasStroke`), 12 colours, 3 brush sizes, stamps, eraser, undo of last stroke, **raster** bucket fill (`_bucketFill` rasterises the page with `picture.toImage`, flood-fills the pixels, keeps the result as a `ui.Image` base layer) | The raster fill works well for PNG pages but is inherently resolution-bound and can leak between anti-aliased edges. The vector engine replaces it with exact `Path.contains` hit-testing for vector pages; the raster path stays for the existing pages. |
| Colouring pages | 32 PNG pages in `assets/art/pages/` (decoded from `ci-assets/.../*.b64` in CI), `ColouringPage` model, categories, search, guided 3-step colouring | Left exactly as-is. The vector page is offered next to them, not instead of them. |
| Storage | `shared_preferences` only (`skillStars`, `storyPage`, `pageSteps`, `gallery`, profile, settings), defensive JSON parsing everywhere | Vector artwork uses one `SharedPreferences` key per illustration, parsed just as defensively. No `path_provider`, no `dart:io`, no files on disk. |
| Tests | 47 tests (`flutter test`), all widget-level, no goldens | The vector engine adds unit tests (path parser, SVG parser, validation), interaction tests (hit-testing, fill/undo/erase, save/restore) and **pixel-level rendering tests** by rasterising in-test. |
| CI | `.github/workflows/build-apk.yml`: decode base64 assets → `flutter analyze --no-fatal-infos` → `flutter test` → debug APK → release APK → APK content check | Nothing to add: the new code is pure Dart/Flutter, so the existing pipeline validates it. |
| Dependencies | `audioplayers`, `shared_preferences` (`material_ui` has since been removed with the unused design catalogue) | **No new dependency was added.** The SVG parser, path parser, colour picking, PNG export and hit-testing are all written against `dart:ui`. |

### Conclusions that shaped the design

1. **Do not touch the raster pipeline.** It is well tested and children use it;
   replacing it would be a regression risk with no benefit.
2. **A vector page needs its own screen**, because the interaction model is
   different (exact region hit-testing, no rasterisation, per-region state that
   must be saved by stable id).
3. **`dart:ui` is enough.** `Path`, `Canvas`, `PictureRecorder`, `toImage` and
   `Path.contains` cover parsing, painting, hit-testing and export, so the
   "no unnecessary dependencies" restriction is satisfied exactly.
4. **Assets are the thing to remove, not add.** A vector page is text: the
   elephant is ~22 KB of Dart source, zero image files, zero decode step, and it
   is sharp at any zoom.

---

## 2. Engine design

```
lib/vector/
  svg_path.dart          Path-data parser (M L H V C S Q T Z, absolute+relative)
  svg_parser.dart        SVG subset parser + colour parsing + hard validation
  vector_art.dart        VectorArt / VectorRegion model, hit-testing, palette
  vector_validation.dart The quality gate (ids, closure, reachability, curves…)
  vector_parts.dart      Reusable components + VectorPageBuilder (templates)
  vector_stroke.dart     Brush/eraser stroke model (viewBox coordinates)
  vector_painter.dart    Painter + PNG export (renderVectorArtPng)
  vector_store.dart      Save / restore on the device
  vector_art_state.dart  Fills, strokes, tools, undo/redo, save/load
  vector_colour_screen.dart  The interactive screen
  illustrations/elephant.dart  Prototype #1 as authored SVG
  vector_gallery.dart    The library the next illustrations register into
```

### Authoring format

Artwork is authored as SVG that the engine fully understands:

```svg
<svg viewBox="0 0 400 400">
  <path id="head" d="M 196 112 C … Z" fill="#C9C2E4"
        stroke="#2B2B33" stroke-width="5"/>
  <path id="pupil-left" d="M …" fill="#2B2B33" data-locked="true"/>
</svg>
```

Rules the parser enforces (each one has a test):

* every `<path>` carries a **stable kebab-case `id`** — saved artwork is keyed
  by it, so ids are permanent;
* ids are unique;
* colours are `#RGB`, `#RRGGBB`, `#RRGGBBAA`, `none`, `white`, `black` —
  anything else is an error, never a silently invisible region;
* no `<image>`, no `href`, no external anything (offline-only artwork);
* arcs (`A`) are rejected: outlines are cubic/quadratic curves so
  `Path.contains` hit-testing stays exact.

`data-locked="true"` marks a printed detail (pupil, eye shine, sun ray, balloon
string, toe line). Locked regions are drawn but never colourable, so a child
tapping the pupil simply colours the eye.

### Colourable regions

A region becomes colourable when it is **closed** (ends in `Z`) and has a fill
and is not locked. Each one is:

* an independently identified region with a stable id,
* large enough for a small finger (validation refuses bounds under 150 sq units),
* reachable — validation samples the interior and requires at least one point
  where the tap resolves back to that region, so nothing is buried alive,
* smooth — at least 60% of colourable regions must be built from curves, and
  a region may not be a 50-triangle mosaic.

### Interaction

* **Tap-to-fill** — `VectorArt.regionAt(point)` walks the paint order backwards
  and returns the first colourable path that contains the point
  (`Path.contains`, exact vectors — no rasterising, no tolerance).
* **Palette + custom colours** — 12 authored colours plus an HSV sheet (hue,
  light, soft) so any colour is reachable.
* **Brush and eraser** — strokes are stored in viewBox coordinates and painted
  on their own `saveLayer`, so the eraser (`BlendMode.clear`) can only rub out
  brush paint, never the illustration.
* **Undo/redo** — every edit is a command object (`fill`, `stroke`, `clear`);
  "clear the page" is undoable too.
* **Zoom and pan** — `InteractiveViewer` with pinch scaling up to 5×; panning is
  bound to the Move tool so drawing gestures never fight the pan.
* **Save / restore** — one `SharedPreferences` JSON key per illustration:
  `{fills: {regionId: argb}, strokes: [...]}`.
* **Export** — `renderVectorArtPng` rasterises the finished page at 1200 px and
  the screen shows it in a preview dialog. (Handing that PNG to the OS share
  sheet is the one piece that needs a platform channel; it is deliberately not
  in the prototype.)
* **Bilingual** — every label and message goes through the existing `ui()` /
  `isUrdu` helpers, with Urdu strings added.

### Reusable components (requirement 6)

`vector_parts.dart` provides the primitives every future page is assembled from
— `smoothClosedPath`, `ellipsePath`, `petalPath`, `leafPath`, `cloudPath`,
`starPath`, `capsulePath` — plus `VectorPageBuilder`, which turns them into a
complete, valid SVG page. The test suite builds a working **fruit page** from
those components and runs the full quality gate over it, which proves the
template path works before any bulk authoring.

Recipe for the themes to come (each is a new `illustrations/<name>.dart` plus
one line in `vector_gallery.dart`):

| Theme | Components to compose | Typical regions |
| --- | --- | --- |
| Animals | body blob + ear ellipses + capsule legs + eye ellipses | 6–10 |
| Birds | body blob + wing blob + beak triangle-curve + tail feathers | 5–8 |
| Fruit | body blob + leaf + capsule stem + shine ellipse | 4–6 |
| Vehicles | rounded rect body + ellipse wheels + capsule windows | 4–8 |
| Flowers | petal ring + centre ellipse + capsule stem + leaf | 4–7 |
| Nature | hill blobs + cloud paths + sun ellipse + tree blobs | 5–9 |

The rule that keeps quality high: **one region = one shape a child would name**
("ear", "trunk", "balloon"), never "shape 37 of 200".

---

## 3. Prototype #1 — the baby elephant

* 37 regions, **30 independently colourable**: sky, sun, two clouds, two hills,
  flower (petals, centre, stem, leaf), elephant (body, two legs, tail, tail
  tuft, trunk, two tusks, two ears, two inner ears, head, two cheeks, two eyes),
  balloon and knot.
* 7 locked printed details: two pupils, two eye shines, sun rays, the two toe
  lines, the balloon string.
* Smooth bezier outlines throughout, one consistent 5-unit ink line, no tiny
  fiddly specks, one big sky and one big head (both verified by pixel counts).
* ~22 KB of Dart source, **zero image assets**, rendered at any size with no
  quality loss.

Previews: [`images/vector-baby-elephant-line.png`](images/vector-baby-elephant-line.png)
and [`images/vector-baby-elephant-coloured.png`](images/vector-baby-elephant-coloured.png).

---

## 4. Acceptance tests

| Test file | What it proves |
| --- | --- |
| `test/vector_svg_test.dart` | Path parser (absolute vs relative, real curves, sub-paths, arcs rejected, truncated data rejected); SVG parser (missing/duplicate ids, external images refused, bad colours refused, hex parsing); the elephant parses to 37 regions / 30 colourable; **the full quality gate passes with zero issues**; components build a valid fruit page. |
| `test/vector_region_test.dart` | 24 verified tap points land on the region a child sees; unique stable ids; locked details let taps fall through to the eye; every colourable region is tappable and has an interior point; taps outside the paper fill nothing; all geometry stays inside the viewBox. |
| `test/vector_colour_test.dart` | Fill one region without touching neighbours; locked details never take colour; undo/redo history; brush + eraser strokes and their undo; clear-all is undoable; save/restore round-trip in `SharedPreferences`; a different page never sees these colours; damaged saved data is survived; a **real gesture** on the paper fills the head; tools, palette and counters render. |
| `test/vector_render_test.dart` | The exported PNG is a real PNG at the right size; authored colours land on the right pixels; filling one region changes only that region; outlines are dark and readable; the head is one big area (>8000 px); brush strokes paint on top; the eraser lifts brush paint but never the artwork. |

Run locally with `flutter test test/vector_*`; CI runs `flutter analyze` and the
whole suite on every push.

---

## 5. The animal library — twenty pages from recipes (v1.22)

Step 2 of the plan: prove the engine can produce a *library*, not one drawing.
Twenty animals, one shared body plan, every page a recipe of numbers.

![Twenty animal pages](images/vector-animal-library.png)

### What was added

| File | What it holds |
| --- | --- |
| `lib/vector/animals/animal_shapes.dart` | The geometry kit: Catmull-Rom closed curves, ellipses, capsules, tapered strokes (`taperPath`), scalloped blobs (`scallopPath`), curled tails (`ringPath`), hearts, the shared head silhouette, rounded legs. Everything returns SVG path data. |
| `lib/vector/animals/animal_composer.dart` | `AnimalScene` (background, ears, eyes, cheeks, SVG writer) plus the three body plans: `mammal`, `bird`, `fish`, `turtle`. |
| `lib/vector/animals/animal_recipes.dart` | The twenty recipes and the facts each page teaches (name, habitat, food, sound — English **and** Urdu). |
| `lib/vector/animals/animal_library.dart` | Builds + parses each page once, caches it, groups animals by habitat. |
| `lib/vector/vector_library_screen.dart` | The Art Library: a 2-column grid of live vector previews, opened from Designs. |

### The body plan

One `mammal()` call draws a whole animal. Paint order is the whole trick:

```
back legs → neck → tail → body → belly + markings → front legs + toes
          → mane / horns / antlers → ears → head → face
```

Anything drawn after the body but before the head would show a seam across the
chest — that is what makes procedural cartoons look cheap. The head is also
forced to **overlap** the body (`headCy = max(headCy, bodyTop + 22 - headRy)`),
so two outlines never read as a floating head. Long-necked species (giraffe)
pass their own `neck`, which is drawn behind both.

A recipe is just numbers and colours:

```dart
mammal(sc,
  prefix: 'lion', body: const Color(0xFFF5B24B),
  ear: 'round', earSize: 18, mane: 'ring', maneFill: const Color(0xFFD9822B),
  muzzle: (30, 22), nose: 'heart', tail: 'thin', belly: const Color(0xFFFFD9A0));
```

### Every part is its own colour

The proof, rendered by colouring all 30 colourable regions of the lion with
thirty different colours, one tap each:

![Every part of the lion in its own colour](images/vector-lion-every-part.png)

### The twenty pages

| Page | Regions | Colourable | Bytes |
| --- | --- | --- | --- |
| lion | 38 | 30 | 15.7 KB |
| tiger | 42 | 34 | 15.5 KB |
| cat | 36 | 28 | 14.2 KB |
| rabbit | 38 | 26 | 10.9 KB |
| giraffe | 46 | 38 | 19.3 KB |
| panda | 36 | 28 | 10.6 KB |
| bear | 35 | 27 | 10.3 KB |
| dog | 34 | 26 | 10.5 KB |
| deer | 43 | 31 | 12.0 KB |
| monkey | 36 | 28 | 13.8 KB |
| horse | 36 | 28 | 11.2 KB |
| cow | 38 | 30 | 14.2 KB |
| sheep | 34 | 26 | 11.0 KB |
| pig | 35 | 27 | 13.3 KB |
| frog | 30 | 21 | 9.2 KB |
| duck | 32 | 24 | 9.8 KB |
| penguin | 32 | 22 | 11.8 KB |
| owl | 32 | 21 | 8.5 KB |
| fish | 26 | 15 | 9.5 KB |
| turtle | 35 | 26 | 14.1 KB |
| **total** | **714** | **536** | **240 KB** |

Every page is 400 × 400, one 5-unit ink outline (`#2B2B33`), one closed path
per region, ids of the form `<species>-<part>`.

### Generation speed

Measured on the authoring machine (`artwork/species2.py`, same algorithms):

| Step | Time |
| --- | --- |
| Compose + write SVG, all 20 pages | **0.28 s** (14 ms per page) |
| SVG → PNG preview, all 20 pages | 0.55 s |
| Dart: compose + parse, all 20 pages | **32 ms** (1.6 ms per page, measured on CI) |
| Dart: compose + parse all 20 pages | asserted `< 4000 ms` in `test/animal_library_test.dart`, printed on every run (bucket: 2–4 ms per page) |

Measured from the app itself (`test/animal_library_test.dart`, printed on every
CI run): **32 ms to compose and parse all twenty pages, 1.6 ms per page**, and
**252 KB of SVG for the twenty pages (12.3 KB per page)**.

So a 500-page library is roughly one second of one-off work, ~6 MB of SVG text
and no assets at all — and it is cached after the first build, so opening a page
again is free.

### Quality gate, ported to Python

`artwork/gate.py` mirrors `lib/vector/vector_validation.dart` so a page can be
checked in 3 seconds while it is being drawn, with one addition the Dart gate
cannot do cheaply: it renders **one mask per shape** and subtracts everything
painted later, so it knows how much of each region is actually *visible*. That
is how the small faults in the first drafts were caught:

* a bush berry 6 units across (132 px² visible) — too small for a finger;
* the horse's neck entirely hidden under its head (0 px² visible);
* bird tail feathers buried in the body (12 px² visible);
* seaweed poking 3 units below the viewBox.

All fixed; the current gate reports **0 issues across 20 pages**.

![Lion page](images/vector-animal-lion.png)
![Turtle page](images/vector-animal-turtle.png)
![Panda page](images/vector-animal-panda.png)

### The Dart port is the artwork, not a redraw

The pages are authored in Python and shipped in Dart. To prove the two agree,
`test/animal_library_test.dart` counts **every coordinate number in every path
data** of each page and compares it with the number the authoring scripts
produce:

| Page | Numbers | Page | Numbers |
| --- | --- | --- | --- |
| lion | 1750 | horse | 1146 |
| tiger | 1610 | cow | 1518 |
| cat | 1566 | sheep | 1166 |
| rabbit | 1072 | pig | 1442 |
| giraffe | 2090 | frog | 978 |
| panda | 1034 | duck | 988 |
| bear | 1020 | penguin | 1254 |
| dog | 1100 | owl | 820 |
| deer | 1178 | fish | 1064 |
| monkey | 1454 | turtle | 1588 |

All twenty pages match exactly, so the reviewed artwork *is* what ships. (The
byte sizes above are from the Python writer, which trims trailing zeros a little
more aggressively; the Dart pages are ~5% larger with identical geometry.)

### Tests

`test/animal_library_test.dart`:

| Test | What it proves |
| --- | --- |
| twenty animals, full lesson | 20 recipes, unique kebab-case ids and titles, all 8 fact fields present, Urdu really Urdu |
| quality gate | `validateVectorArt` passes for all twenty pages |
| artwork parity | region and colourable counts match the reviewed Python artwork, page by page |
| determinism | building a page twice gives byte-identical SVG |
| reachability | every one of the 536 colourable regions has a point that hit-tests back to itself |
| library ids | ids unique across all 21 pages and prefixed with their page id |
| tap parity | tap points measured in Python land on the same regions in Dart |
| printed details | pupils/shines/mouths exist and are locked on every page |
| variety | backgrounds are not stamped out |
| weight | the whole library stays under 300 KB |
| speed | 20 pages compose + parse in under 4 s |
| screen | the Art Library lists 21 pages and opens a page |

---

## 6. Deliberately not done (next steps, in order)

1. OS share/save hookup for the exported PNG (needs a platform channel or a
   dependency — excluded by the "no unnecessary dependencies" rule for now).
2. The rest of the 500-page library: birds (parrot, hen, flamingo), fruit,
   vehicles, flowers, nature — same recipes, same gate, ~10 minutes each.
3. Region names in Urdu for a "tap the trunk" mini-lesson.
4. Golden-image tests per illustration now that twenty pages exist.
5. A habitat filter (Farm / Jungle / Sea) on the Art Library — the data is
   already grouped by `kAnimalsByHabitat`.
