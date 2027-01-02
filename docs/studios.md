# Studios and Artwork Quality Standard

Companion to [`ui-ux-blueprint.md`](ui-ux-blueprint.md), [`design-system.md`](design-system.md) and
[`islands.md`](islands.md).

**Status:** specification only. The current app has **one** canvas used by every activity
(`drawing_canvas.dart`, raster) plus a separate vector colouring screen (`vector/`). This document splits
that into three deliberately different studios and defines the artwork bar the app must meet.

---

## 1. Shared studio principles

1. **Paper dominates.** Canvas ≥ 70 % of the viewport in every studio; chrome lives in rails that can be
   hidden with one tap.
2. **One screen, one job.** Drawing makes marks, Painting makes colour, Colouring fills regions. Never mix
   tool sets that fight.
3. **Nothing is destructive without an undo.** Every studio has a 20-step undo; the eraser is a proper
   eraser; clearing asks once.
4. **Autosave.** Every 20 s (and on exit) the canvas is written to `Projects`; killing the app must never
   lose a drawing.
5. **The child's art is exportable.** PNG at 1100 px longest side (already implemented), plus "save to
   device" behind the parent gate.
6. **No modal dialogs in a studio** except "clear?" — and that one is a paper sheet with the drawing
   thumbnailed, not a grey alert.

### 1.1 Shared studio chrome (landscape)

```
┌───────────────────────────────────────────────────────────────────────────┐
│ ←   My drawing                                    ↶   ↷      [Save ▸]     │  top rail 56 dp, paper
├──────┬──────────────────────────────────────────────────────┬─────────────┤
│  ✏   │                                                      │  ● ● ● ●    │  left rail 72 dp
│  🖍   │                                                      │  ● ● ● ●    │  right palette
│  🖌   │                    CANVAS (paper)                    │  ● ● ● ●    │  72 dp
│  ⬛  │                                                      │  ● ● ● ●    │
│  ⚡  │                                                      │  size ▭     │
├──────┴──────────────────────────────────────────────────────┴─────────────┤
│  "Pick a colour — Noor will say it."                        [hide chrome] │  hint strip 44 dp
└───────────────────────────────────────────────────────────────────────────┘
```

* Rails 72 dp wide (icons 32), 88 dp on tablets with labels.
* Canvas corner radius 24, 2 dp `paper.edge`, `e1` shadow, white or paper surface.
* `hide chrome` collapses both rails to 3 dots, canvas grows to 92 % (gesture: single tap on the canvas
  edge, plus a persistent 48 dp handle).
* Landscape notch/rounded-corner insets are added as canvas padding, never as a cut tool.

---

## 2. Drawing Studio

**Feeling:** a big sheet of paper and a box of dry media. Fast, forgiving, stampy.

| Aspect | Spec |
| --- | --- |
| Tools (left rail, top→bottom) | Pencil · Crayon · Marker · Eraser · Stamp · (Shapes on tablet) |
| Palette (right rail) | 12 authored colours (the current `kColours`, renamed bilingually) + "more" opens a 24-swatch paper tray |
| Brush sizes | 4 / 10 / 18 dp (current `kBrushSizes`) shown as three dots, not a slider |
| Opacity | **not exposed** (children don't reason in %); material implies it (crayon 85 %, marker 100 %) |
| Undo/redo | 20 steps, **includes fills and stamps** (the current undo only pops strokes) |
| Eraser | true erase (`BlendMode.dstOut` on the stroke layer), radius = 2× brush |
| Stamps | 6 authored stamps first; emoji stamps kept until the art pass replaces them |
| Shapes | circle, square, triangle, line — drag to size, tap to place default size |
| Zoom | tablet only (0.5–4×, two-finger), pan with two fingers; children who accidentally zoom get a "reset view" pill for 4 s |
| Save | flattens to PNG (implemented), autosaves a project copy |
| Exit | autosave, no confirmation |

**Stroke rendering rules (to feel premium, not be a debug canvas):**

* Minimum distance filter: do not add a point < 1.5 dp from the last (kills jitter without visible lag).
* Quadratic smoothing between last three points (Catmull-Rom → cubic), so lines are silky at any speed.
* Round caps and joins; a single tap (one point) draws a dot of the brush diameter — today the painter
  already handles this, keep it.
* Crayon = 2 overlapping strokes at 70 % with a tiny jitter (±0.6 dp, deterministic per stroke id — not
  random per frame).
* Marker = 1 stroke, 100 %, slightly wider flat cap.
* No live shadow/blur on strokes (costs frames and looks cheap).

**States:** empty (paper + faint guide "start anywhere" + Noor line), drawing, saved (thumbnail flies to
the gallery ribbon), error (paper "couldn't save" sheet with retry — never silent).

**Performance budget:** 60 fps with 2,000 points on screen; repaint only the active stroke layer
(`RepaintBoundary` + `shouldRepaint` comparing stroke revision, **not** `=> true` as today).

---

## 3. Painting Studio

**Feeling:** an easel. Wet, blendy, expressive. This is the studio that justifies the word "premium".

| Aspect | Spec |
| --- | --- |
| Tools | Round brush · Flat brush · Sponge · Watercolour · Glow (Space only) · Eraser (soft) · Fill · Smudge (tablet) |
| Brush size | slider 4–64 dp (a slider here is fine — a 6-year-old understands "thin/thick" visually via a live tip preview) |
| Opacity | 30 / 60 / 100 % as three paper chips (not a raw slider) |
| Colour | 24-swatch tray + 12 recent + a "mix" tray (two swatches → one blended colour, a real mixing lesson) |
| Blend | `srcOver` + limited `multiply` for the watercolour brush; no other modes exposed |
| Paper | 3 surfaces: smooth, grain, watercolour tooth (authored texture, baked as a 512 px tile) |
| Undo | 20 steps, stroke-level |
| Zoom | yes, 0.5–4×, pan two fingers, always with a visible zoom pill on entry |
| Save/export | PNG 1100 px + optional "art paper" frame |

**How "wet" is achieved without shaders (honest technique):**

1. Every brush has **5–9 authored tips** (PNG or vector, 64–256 px) — soft edges, absorbent texture.
2. A stroke is stamped along the path at 18–30 % of tip diameter spacing, with per-stamp rotation and
   scale jitter (deterministic seed per stroke).
3. The watercolour brush is **two passes**: a 22 % opacity wide body pass + a 70 % narrow core pass, both
   with `BlendMode.srcOver`, then one pass of `dstOut`-free edge softening via a baked soft tip.
4. Wet-edge illusion comes from the tip itself (darker rim baked into the tip art), not from pixel maths.
5. **Not delivered:** real pigment diffusion, fluid simulation, per-pixel wetness. This is stated in the
   product's parent notes and in code comments — no fake promises.

**Cost:** a 1,200-point watercolour stroke = ~4,000 stamps worst case; must be rasterised into the layer as
soon as the finger lifts (path recording → one `Image` per completed stroke), so live cost stays one
active stroke.

**States:** as Drawing Studio, plus "brush loading" (a 120 ms tip swap) and "zoom" affordance.

---

## 4. Colouring Studio

**Feeling:** a colouring book that fills *exactly*. Uses the vector engine's hit-testing; the raster pages
keep their flood fill until they are migrated.

| Aspect | Spec |
| --- | --- |
| Canvas | page art centred, letterboxed with paper margins; page never resizes between fills (no jump/jitter) |
| Tool | bucket only, plus "fill all remaining with a shade" helper (long-press the bucket → 3 shades offered) |
| Palette | curated per page (5–7 swatches that actually suit the drawing) + full palette behind "more" |
| Undo | per-fill undo (already in `VectorArtState`) — **the current raster canvas cannot do this, which is why the migration matters** |
| Eraser | none. Instead: tap a filled region with the *page's original* swatch slot ("unfill") |
| Guides | the 3-step ribbon (fill big shapes → small bits → your own touch), lamp toggle to hide |
| Zoom | pinch 0.8–3× on vector pages; disabled on raster pages until migration |
| Save | flattened PNG + the fill map (so a page can be re-opened and re-coloured) |
| Never | a timer, a "you missed a spot" nag, or a score |

**Region quality requirement** (ties to §6): every region must be reachable and ≥ 18 × 18 px at 400 units,
and adjacent regions must differ by ≥ 18 % luminance once filled, or the page looks unfinished when done.

---

## 5. Projects, save, export

| Concern | Spec |
| --- | --- |
| Autosave | every 20 s and on exit, to `Projects` (unfinished canvases) |
| Save to gallery | flattened PNG (implemented in Phase 2.2) + a project copy |
| Export | parent-gated "Save to device" (PNG, 1100 px) — no share sheet to external apps in the child area |
| Delete | parent-gated from the viewer, with the drawing thumbnailed in the confirm sheet |
| Storage growth | one picture = one PNG under its own key today; Phase F moves to files + thumbnails so a 200-picture gallery stays fast |
| Migration | old stroke-based gallery entries stay readable (implemented) |

---

## 6. Artwork and character quality standard

This section separates **art quality** from **technical colourability**. A page must pass both, judged
separately, because the current engine can produce perfectly colourable but weakly drawn animals.

### 6.1 What is true today (verified)

* 21 vector pages; 20 animals built from a **parametric composer**: 15 use `mammal()` (ellipse body +
  ellipse head + back legs + optional ear/muzzle/nose/tail/mane/horn/antler/spot/stripe), 5 use
  `bird()` / `fish()` / `turtle()`.
* The gates that exist are **technical**: geometry parity, closed regions, SVG validation, pixel rendering,
  exact hit-testing. There is **no anatomical or aesthetic gate**.
* Consequence, stated plainly: **the cat and the horse are the same cartoon body with different
  attachments.** The horse has no long neck, no deep chest, no hooves and no long legs; the cat has a large
  head ellipse with a short muzzle and a thin tail. Colourability is excellent; identity is weak.
* The 32 raster pages are hand-drawn PNGs with a thick ink outline — a **different** line and palette
  family from the vector pages. Two art styles currently sit side by side.

### 6.2 The standard (measurable)

| # | Gate | Measurement | Pass |
| --- | --- | --- | --- |
| A1 | **Species silhouette** | render the line art filled black at 64 px, greyscale; a 5-person panel (3 adults, 2 children) names the species | ≥ 4/5 correct, no two species confusable |
| A2 | **Proportion** | ratios per family (see 6.3) | within ±8 % of the reference table |
| A3 | **Anatomy features** | required feature list per species present as separate colourable parts (e.g. horse: hooves, mane, tail root, muzzle, ear pair, chest) | 100 % present |
| A4 | **Expression readability** | eyes + brows + mouth readable at 96 px | 3 expressions (calm, happy, surprised) distinguishable |
| A5 | **Part count** | colourable regions: hero page 30–45, standard page 22–32, background page 14–22 | in range |
| A6 | **Region usability** | every region ≥ 18 × 18 px at a 400-unit page | 0 violations |
| A7 | **Region separation** | adjacent regions ≥ 18 % luminance difference when filled with the page palette | 0 violations |
| A8 | **Line discipline** | ink 5 units at 400 units; no line < 3; taper only on fur/feathers; rounded caps | visual review + automated min-width check |
| A9 | **Palette** | ≤ 7 hues + 2 tints per page; ≤ 2 hue families per character | automated count |
| A10 | **Closed boundaries** | flood-fill leak test on the rendered page: filling a region must not cross an outline | 0 leaks (automated) |
| A11 | **Scale behaviour** | crisp at 48 px (map thumbnail) and 1200 px (colouring) | no detail collapse at 48 px |
| A12 | **Education** | 3 bilingual facts per animal (habitat, food, sound — already in `AnimalRecipe`) surfaced in UI | present and shown |

### 6.3 Proportion reference table (excerpt)

| Family | Head : body length | Leg length : total height | Ear length : head height | Notes |
| --- | --- | --- | --- | --- |
| Feline (cat) | 1 : 2.2 head+body ellipse, head ≈ 24 % of body length | 28–32 % | 55–70 % (large, upright) | short muzzle, long flexible tail ≈ 90 % of body |
| Equine (horse) | head length ≈ 38 % of body length; body length ≈ height at withers | 52–58 % | 18–22 % | neck ≈ 40 % of body length, arched; hooves; high tail root; deep chest |
| Canine (dog) | head ≈ 30 % | 38–44 % | 40–55 % (breed-dependent) | muzzle longer than cat |
| Bovine | head ≈ 28 % | 44–50 % | small | dewlap, horns optional |
| Bird | body ellipse + separate wing + tail fan | legs thin, 20–30 % | — | beak shape is the identity |
| Fish | body + tail fin + dorsal + pectoral | — | — | lateral line, gill |

### 6.4 Hero re-authoring plan (art programme, Phase G)

| Species | Why | Action |
| --- | --- | --- |
| **Horse** | worst offender: no neck, no hooves, stub legs | **REPLACE** with a dedicated `equine()` composer or hand-authored page; keep the same `AnimalScene` API so the gate/parity tests still apply |
| **Cat** | generic body, short tail | **REBUILD** body path: smaller head ratio, longer tail with curl, paw shapes |
| Deer | antlers on a generic body | **IMPROVE** (add neck + slimmer legs) |
| Owl | specialised but flat | **IMPROVE** (disc face, ear tufts, wing coverts) |
| Dog, lion, tiger, panda, giraffe, elephant, monkey, bear, cow, sheep, pig, rabbit, frog, duck, penguin, fish, turtle | acceptable to good | **KEEP**, harmonise palettes only |

**Architecture guidance (do not throw away the engine):** the vector engine already gives independent
regions, exact hit-testing, undo/redo, save/restore and pixel tests. What is missing is *anatomy*, not
*tooling*. Add species composers (`equine()`, `feline()`, `cervine()`) beside `mammal()`, each producing
the same `AnimalScene` parts; the existing gates and parity tests then apply unchanged. `mammal()` stays for
background/simple species.

### 6.5 Unifying the two art styles

The 32 raster pages must not be re-drawn in this programme (they are good content). Instead:

1. Define **one ink colour** (`#2B2B33`) and one stroke weight band (4.5–5.5 at 400 units) and apply it to
   **new** vector pages so new art matches the raster pages' weight.
2. Re-tint the raster pages' fills (not their lines) into the island palettes where a page is dominated by
   one hue.
3. Review side-by-side: raster page vs vector page in the same grid cell at the same size — the line weight
   and ink colour must read as one family.

### 6.6 Review checklist (per page, human, 3 minutes)

1. Name the species from the silhouette alone — pass?
2. Does the face have an expression, or is it blank?
3. Are the two front limbs and two back limbs each readable as limbs?
4. Is every region fillable in one tap, with no sliver regions?
5. Do filled neighbouring regions stay visually distinct?
6. Is the ink weight the same as the page next to it in the grid?
7. Does it look like the app's family at 48 px?
8. Are the 3 facts correct and bilingual (for animals)?
9. Is there anything a child could mistake for a different animal?
10. Would it print well at A4?

**Rule:** a page that fails A1, A3, A6 or A10 does not ship, regardless of how nice it looks in isolation.

---

## 7. Studio acceptance tests (implementation gates)

| Test | Type | Gate |
| --- | --- | --- |
| Stroke → undo → redo round-trip preserves pixels | unit + pixel | exact |
| Fill → undo removes only that fill | unit | exact |
| Erase removes stroke pixels, not paper | pixel | exact |
| Save flattens paper + art + strokes + stamps | pixel | already implemented (Phase 2.2) |
| Autosave restores the canvas after a simulated kill | integration | ≥ 95 % of strokes |
| 2,000-point canvas holds 60 fps (reference device) | perf | frame budget |
| Zoom does not shift content between fills | pixel | 0 px drift |
| Every tool reachable with ≥ 56 dp target | widget | 100 % |
| Colouring: filling a region cannot leak | pixel | 0 leaks |
| Colouring: unfill restores the exact original swatch | pixel | exact |
| Export produces a valid PNG ≤ 1.5 MB at 1100 px | unit | pass |
| RTL studio: rails swap sides, tools unchanged | widget | visual |
