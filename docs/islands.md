# The Seven Islands — design bible

Companion to [`ui-ux-blueprint.md`](ui-ux-blueprint.md) and [`design-system.md`](design-system.md).

**Rule for this document:** every island states exactly what content exists **today** (verified in the
repo) and what must be **created**. No island may imply content the app does not have.

Content totals available today: **40 colouring pages**, **21 vector animal pages**, **50 Art Lab skills**,
**10 games**, **4 stories (24 pages)**, **8 letters + 10 numbers**, **12 badges**, **5 characters**.

Character roles (from `characters.dart`, verified): **Noor** colours & focus · **Coco** words & colours ·
**Bobo** shapes & numbers · **Zimal** confidence & making · **Haroon** curiosity & letters.

---

## 0. The map layout

**Orientation is landscape.** The app pins `sensorLandscape` in the manifest and
asks for it in `main()` (blueprint §3), so the map is a wide two-row board —
four islands across the top, three across the bottom — not a tall column. The
first implementation was portrait and would have shipped as a column inside a
wide window; `test/islands_test.dart` and `test/release_test.dart` now both hold
the map to the manifest's orientation.

```
                          ☾  SPACE ART GALAXY (far upper right)
        ANIMAL ART FOREST (upper right)
                                            △
              [rocket pad]                 / \
                                          /   \
   COLOUR KINGDOM (centre left) ✅start   SHAPE & PATTERN ISLAND (mid right)
        [castle, bridge]                        [cog towers, woven paths]
                     🏰                        ◇
                          NATURE ART GARDEN (lower left)      STORYBOOK LAND (lower right)
                             [greenhouse]                          [open book hill]
                                        ⚙ LITTLE INVENTORS LAB (far lower left)
```

Islands float on painted sea/cloud bands. The map's focal point is **Colour Kingdom** (the first). Every
other island's landmark silhouette is unique and readable at 48 dp:

| Island | Landmark (silhouette) | Accent |
| --- | --- | --- |
| Colour Kingdom | 3 rounded castle towers + a palette arch bridge | terracotta `#E85F3C` |
| Animal Art Forest | one huge tree with an owl-hole, roots shaped like paws | moss `#3E8E5A` |
| Nature Art Garden | glass greenhouse dome with a giant sunflower inside | leaf `#7FB069` |
| Shape & Pattern Island | cluster of cog/tangram towers, one spinning | cobalt `#4A7BC8` |
| Space Art Galaxy | leaning rocket + a ringed floating rock | indigo `#5B4B8A` |
| Storybook Land | a hill that *is* an open book, pages as terraces | amber `#B7793F` |
| Little Inventors Lab | crooked workshop with a windmill of pencils | teal `#3F8C8C` |

---

## 1. Colour Kingdom — the first hello

| | |
| --- | --- |
| **One-liner** | A warm castle town built from paint pots, where every wall is a colour you can name. |
| **Guide** | **Noor** (colours & focus) — calm, sits on the bridge, names colours as they change. |
| **Unlock** | Available from the first launch. |
| **Purpose in the product** | teach the core loop (tap a thing → a page → colour it → save) in under 90 seconds. |

**Environment (4 layers).** L0 warm sunrise sky with three soft clouds. L1 distant hills of rolled paint.
L2 the town: rounded tower blocks in pastel tints, a bridge of palette-shaped tiles. L3 the castle yard
with paint fountains and floating colour balloons. L4 foreground grass tufts + a paint drip on the frame
edge. **Light:** morning, upper-left; long soft shadows to the lower-right.

**Palette.** Terracotta `#E85F3C` · cream `#FFF6E9` · mango `#FFC24B` · sky `#7FC4F5` · mint `#7FD8A2` ·
grape `#B79CF0` on paper neutrals. (This island may use all five action hues — it is the colour world.)

**Locations (hotspots).** ① Castle door → level path ② Paint fountain → free colouring (Quick pages)
③ Bridge → "colour names" mini-lesson (Coco cameo) ④ Balloon stall → games shelf ⑤ Palette gate → Studio.

**Level path (8 nodes).** 1 quick-apple · 2 quick-flower · 3 quick-fish · 4 quick-house · 5 food-cupcake ·
6 fruits-basket · 7 *colour-naming game: Guess the Colour* · 8 *Memory Colour Match*. Stars as usual.

**Activity categories.** colouring (6 pages), colour vocabulary (6 Art Lab "Colours" skills), 2 games.

**Content inventory.** **Exists:** 4 quick pages, 2 food pages, 6 colour skills, 2 games, Noor's 24 colour
clips. **Needed:** the island's painted layers (5), 3 hotspot props, a paint-fountain ambience loop.

**Locked/unlocked.** Always open. Node 5+ unlock on stars as usual.

**Entry/exit.** Entry = camera dolly + balloons rise + Noor's greeting clip (`noor/greeting`), 1.2 s.
Exit = reverse, balloons fall, 560 ms. **No transition may play twice in a row** (guard on a session flag).

**Ambience.** Warm bells + distant children's laughter (authored, 20–40 s loop, very low); ducks under voice.

---

## 2. Animal Art Forest — the world of creatures

| | |
| --- | --- |
| **One-liner** | A deep green forest where animals walk out of the trees to be drawn and coloured. |
| **Guide** | **Coco** (words & colours) — flits between branches, names the animal and its sound. |
| **Unlock** | Complete 3 nodes in Colour Kingdom. |
| **Purpose** | the flagship illustration world: 10 raster animal pages + **21 vector animal pages**. |

**Environment.** L0 dappled canopy light with god-rays. L1 far pine silhouettes in mist. L2 mid trunks with
hanging vines. L3 the clearing: the great owl-tree, a stream, mushroom rings, animal footprints on the
ground. L4 foreground ferns + a firefly drifting. **Light:** filtered green, upper-left, high contrast on
the clearing only.

**Palette.** Moss `#3E8E5A` · deep forest `#245A3A` · bark brown `#6B4A2F` · sun-through-leaves `#FFE9A8` ·
cream · a single accent per animal page. **No blue-grey.** Animals keep their authored fills.

**Locations.** ① Owl-tree hollow → level path ② Stream bank → vector Art Library (21 animals)
③ Footprint trail → "Animals & People" Art Lab lessons (6) ④ Mushroom ring → games (First Letter,
Odd One Out) ⑤ Log bridge → Studio.

**Level path (9 nodes).** 1 animals-cat · 2 animals-dog · 3 birds-duck · 4 animals-lion · 5 birds-owl ·
6 *vector: elephant* · 7 *vector: tiger* · 8 *vector: panda* · 9 *First Letter* game.
Mastery node: "draw your own animal" (free canvas with 3 animal stamps).

**Activity categories.** raster colouring (10 pages), vector colouring (21 pages), lessons (6), 2 games.

**Content inventory.** **Exists:** 10 animal/bird/jungle pages, 21 vector pages (536 colourable parts), 6
skills, 2 games, Coco's 18 clips. **Needed:** island layers, tree hollow + stream props, bird ambience.

**Locked/unlocked.** Open after Colour Kingdom's third node. Vector pages unlock progressively but at least
3 are always available inside the island.

**Entry/exit.** Entry = camera dolly through canopy (leaves part 320 ms) + an owl hoot + Coco greeting.
Exit = canopy closes. **Careful:** the canopy wipe must not hide the back button; it starts at the edges.

**Ambience.** Birds, a woodpecker, water; volume 0.5 of the Colour Kingdom loop.

**Artwork warning (linked to `studios.md` §6).** The forest is where the parametric `mammal()` composer
shows its limits: 15 of 20 pages share one body. **Horse and cat are the priority re-authoring targets**
before this island is called premium.

---

## 3. Nature Art Garden — calm, growth, patience

| | |
| --- | --- |
| **One-liner** | A sleepy garden in the afternoon where everything grows if you colour it. |
| **Guide** | **Zimal** (confidence & feelings) — waters plants, whispers encouragement. |
| **Unlock** | Complete Animal Forest's third node. |
| **Purpose** | the quiet island: no game loop pressure, long colouring, nature vocabulary. |

**Environment.** L0 long afternoon light, warm haze. L1 rolling garden hedge. L2 the greenhouse dome
(half-transparent painted glass with warm interiors). L3 beds of oversized flowers, a pond, a stone bench,
a birdbath. L4 tall grass swaying in front of the frame bottom. **Light:** golden hour, low upper-left,
longest shadows of any island.

**Palette.** Leaf `#7FB069` · sage `#BFD8A6` · terracotta pots `#C57B52` · pond `#8FC7D9` · sunflower
`#F2B33D` · cream.

**Locations.** ① Greenhouse → level path (5 pages: beach, mountain, playground, fish, turtle)
② Sunflower → "Nature" lessons (6) ③ Pond → free painting (watercolour texture brushes)
④ Bench → story *Zimal and the Fairy Garden* ⑤ Gate → Studio.

**Level path (7 nodes).** 1 scenery-beach · 2 sea-fish · 3 scenery-mountain · 4 sea-turtle ·
5 scenery-playground · 6 *Nature skill: leaf rubbing* · 7 *Finish the Picture (butterfly wing)*.

**Content inventory.** **Exists:** 5 scenic/sea pages, 6 Nature skills, 1 story, 1 game. **Needed:** island
layers, greenhouse + pond props, garden ambience (bees, water).

**Locked/unlocked.** Open after Animal Forest node 3.

**Entry/exit.** Entry = a watering can tips (light rain of sparkles) + warm light bloom 200 ms. Exit = the
bloom fades. Reduced-motion: a simple crossfade.

**Ambience.** Bees, distant wind chimes, water trickle; lowest energy of all islands.

---

## 4. Shape & Pattern Island — the engineering island

| | |
| --- | --- |
| **One-liner** | A mechanical island of cogs, tangram cliffs and woven paths, where shapes repeat. |
| **Guide** | **Bobo** (shapes & numbers) — sits on a gear, counts shapes out loud. |
| **Unlock** | Complete Nature Garden's third node. |
| **Purpose** | geometry, fine-motor patterns, counting skills; the "brainy" island. |
| **Content** | Closed in code: **four Pattern colouring pages** now exist (`pattern-quilt`, `pattern-cogs`, `pattern-mandala`, `pattern-tiles`), drawn by `tool/pages/make_pattern_pages.py`, so the island is no longer lesson-first. 13 skills + 3 games + 4 pages. |

**Environment.** L0 rotating sky of faint concentric rings. L1 distant cog hills. L2 tangram cliffs in
cobalt/cobalt-tints. L3 the workshop yard: rotating gears, a woven rope bridge, a mosaic floor.
L4 a giant compass arm sweeping slowly at the frame edge. **Light:** crisp, high, cool; shadows shorter.

**Palette.** Cobalt `#4A7BC8` · steel `#8FA6C4` · rope `#D9B382` · brass `#C9A227` · paper · ink.

**Locations.** ① Great gear → level path ② Loom → Pattern lessons (6) ③ Drawing table → Lines & Shapes
lessons (6 of 7) ④ Mosaic floor → games (Shape Hunt, Pattern Path, Count and Tap) ⑤ Compass → Studio
(shape & ruler mode).

**Level path (8 nodes).** 1 *Lines & Shapes: straight lines* · 2 *curves* · 3 *Pattern: AB repeat* ·
4 *Shape Hunt* · 5 *Pattern Path* · 6 *Count and Tap* · 7 *Fine Motor: trace the river* · 8 *Make a
pattern page* (free canvas).

**Content inventory.** **Exists:** 13 skills, 3 games, Bobo's 6 clips + story. **Needed:** island layers,
gear/loom/mosaic props, mechanical ambience; **4 pattern-colouring pages (new art)**.

**Locked/unlocked.** Open after Nature Garden node 3. **Because its pages are lessons, its first three
nodes are always open** once the island is.

**Entry/exit.** Entry = gears spin up, camera settles with a mechanical "clunk" (SFX to author). Exit =
gears slow and stop.

**Ambience.** Ticking, soft ratchets, a low hum; no melody (this island's identity is rhythm).

---

## 5. Storybook Land — the narrative island

| | |
| --- | --- |
| **One-liner** | An open book turned into hills; each terrace is a story you can step into and colour. |
| **Guide** | **Rotating narrator** — whoever told the child's last story stands on the spine (no fixed guide; every friend owns a story here). |
| **Unlock** | Complete Shape Island's third node. |
| **Purpose** | the 4 stories (24 pages), storytelling skills, reading warmth. |

**Environment.** L0 a sky made of faint handwritten marks. L1 floating pages as distant clouds.
L2 the book-hill: terraces of page edges, a ribbon-bridge spine. L3 lantern-lit terraces with quotation
marks as bushes. L4 falling punctuation leaves (sparse, 3–4 on screen). **Light:** dusk, warm lanterns,
the only island with multiple small light sources (justified: lanterns). UI shadows on this island must
match the lantern warm light.

**Palette.** Amber `#B7793F` · parchment `#F6E7D3` · ink `#3A2B20` · lantern glow `#FFCE7A` · plum
`#7A4E6B` · cream.

**Locations.** ① Spine bridge → level path (4 story terraces) ② Lantern alcove → Storytelling lessons (6)
③ Quotation bush → free studio ("make your own story page") ④ Reading nook → Story Library list
⑤ Terrace edge → games (Memory Match, Odd One Out).

**Level path (6 nodes).** 1 *Noor and the Lost Star* (p1–p3) · 2 *lost star* (p4–p6) · 3 *Haroon and the
Rainbow Rocket* · 4 *Zimal and the Fairy Garden* · 5 *Bobo and the Honey Hunt* · 6 *make a page for your own
story* (free canvas + 3 stamps).

**Content inventory.** **Exists:** 24 story pages, 3 narrations recorded (18 clips), 6 skills, 2 games, 2
fairy pages. **Missing:** Bobo's story-4 narration (a product bug today, fixed in code already by
text-fallback; the *recording* is content work).

**Locked/unlocked.** Open after Shape Island node 3. Story 4 is visible but says "Bobo is still recording
this one" until audio exists — honest, never the wrong voice.

**Entry/exit.** Entry = the book opens (two page halves rotate away, 620 ms) revealing the terraces.
Exit = the book closes, bookmark slides in. This is the most elaborate transition in the app and the only
one allowed above 720 ms (900 ms, once per entry).

**Ambience.** Paper rustle, a music-box motif (a variant of the main loop), page turns on navigation.

---

## 6. Space Art Galaxy — wonder and scale

| | |
| --- | --- |
| **One-liner** | A floating asteroid garden above a ringed planet, where art is made in zero gravity. |
| **Guide** | **Haroon** (curiosity & letters) — in a little helmet, floating, asking "what if…". |
| **Unlock** | Complete Storybook Land's third node. |
| **Purpose** | imagination, contrast/light-dark colour work, the 3 space pages + imagination skills. |
| **Content** | Closed in code: **four new space pages** (`space-planet`, `space-satellite`, `space-lander`, `space-moon-stars`) from `tool/pages/make_space_pages.py` turn 3 pages into 7. The island is no longer carried by its skills. |

**Environment.** L0 deep indigo sky with authored stars (no random noise). L1 the ringed planet, large,
low contrast. L2 asteroids and a distant moon base. L3 the art platform: a floating deck with easels that
drift slightly, a rocket pad, a saturn-ring swing. L4 a faint nebula wash + 2 drifting dust motes.
**Light:** rim light from the planet, fill from the stars → art here uses **rim-light outlines** (unique to
this island), which is why it must not share the forest's lighting.

**Palette.** Indigo `#5B4B8A` · midnight `#2C2545` · starlight `#F3EBD8` · cyan `#7FD8E8` · magenta
`#E58FB0` · planet ring `#C8B6E2`.

**Locations.** ① Rocket pad → level path (space-rocket, space-astronaut, space-ufo + lessons)
② Drifting easels → free painting with glow brushes ③ Ring swing → Count and Tap ④ Telescope → "look and
count stars" mini lesson ⑤ Platform edge → Studio.

**Level path (7 nodes).** 1 space-rocket · 2 space-astronaut · 3 space-ufo · 4 *Imagination: draw a new
planet* · 5 *Count and Tap* · 6 *Finish the Picture: rocket window* · 7 *make a star map* (free canvas).

**Content inventory.** **Exists:** 3 pages, 6 Imagination skills, 1 game, Haroon 12 clips. **Needed:**
island layers, deck/rocket/easel props, space ambience; **3–4 new space pages**.

**Locked/unlocked.** Open after Storybook Land node 3.

**Entry/exit.** Entry = camera pulls back from the planet (the *only* zoom-out entry), platform rises into
frame, 800 ms. Exit = platform sinks. No sound spike (a soft sub-bass hum instead).

**Ambience.** Very sparse: a hum, a distant beep, no melody. Contrast with Storybook Land is the point.

---

## 7. Little Inventors Lab — make something that works

| | |
| --- | --- |
| **One-liner** | A crooked workshop where drawings become machines: pencils are gears, paper is a conveyor. |
| **Guide** | **Zimal** (confidence & making) — wears goggles, always says "let's try". |
| **Unlock** | Complete Space Galaxy's third node. |
| **Purpose** | the "maker" island: machines + heroes pages, fine-motor skills, design thinking. |

**Environment.** L0 a warm workshop ceiling with hanging bulbs. L1 shelves of jars and springs. L2 the
workshop walls with pinned blueprints (blank paper — the child's own art can be pinned here later, a
personalisation hook). L3 the workbench: a conveyor of half-built toys, a tool wall, a blueprint table.
L4 a swinging bulb + floating blueprint corner. **Light:** interior bulbs, warmest island; vignette on all
four edges.

**Palette.** Teal `#3F8C8C` · brass `#C9A227` · wood `#8A5A3B` · blueprint blue `#3F6FA8` · cream · ink.

**Locations.** ① Blueprint table → level path ② Tool wall → Fine Motor lessons (7) ③ Conveyor → machines
pages (car, tractor, train) ④ Hero stage → superhero pages (flying hero, robot, superhero) ⑤ Bulb →
Studio (stamp mode + shapes).

**Level path (8 nodes).** 1 machines-car · 2 machines-tractor · 3 machines-train · 4 hero-robot ·
5 hero-flying · 6 hero-superhero · 7 *Fine Motor: cut and stick dots* · 8 *invent a machine* (free canvas,
shape tools).

**Content inventory.** **Exists:** 6 pages, 7 Fine Motor skills, Zimal 12 clips. **Needed:** island layers,
workbench/conveyor/tool-wall props, workshop ambience.

**Locked/unlocked.** Open after Space Galaxy node 3.

**Entry/exit.** Entry = a bulb switches on (one 120 ms flash, then settle), conveyor starts, 700 ms.
Exit = bulb dims. Flash must respect reduced-motion (dim only).

**Ambience.** Clanks, a whirring fan, a soft whistle; the busiest ambience — gate it below voice.

---

## 8. Content allocation — every existing item placed, nothing invented

### 8.1 The 32 colouring pages (verified ids)

| Island | Pages | Count |
| --- | --- | --- |
| Colour Kingdom | quick-apple, quick-flower, quick-fish, quick-house, food-cupcake, fruits-basket | 6 |
| Animal Art Forest | animals-cat, animals-dog, animals-lion, animals-panda, jungle-dino, jungle-elephant, jungle-tiger, birds-duck, birds-owl, birds-parrot | 10 |
| Nature Art Garden | scenery-beach, scenery-mountain, scenery-playground, sea-fish, sea-turtle | 5 |
| Shape & Pattern Island | pattern-quilt, pattern-cogs, pattern-mandala, pattern-tiles | 4 |
| Storybook Land | fairies-unicorn, fairy-dress | 2 |
| Space Art Galaxy | space-rocket, space-planet, space-astronaut, space-satellite, space-ufo, space-lander, space-moon-stars | 7 |
| Little Inventors Lab | machines-car, machines-tractor, machines-train, hero-flying, hero-robot, hero-superhero | 6 |
| **Total** | | **40 ✔** |

### 8.2 The 50 skills (8 groups)

| Group | Count | Island |
| --- | --- | --- |
| Colours | 6 | Colour Kingdom |
| Animals & People | 6 | Animal Art Forest |
| Nature | 6 | Nature Art Garden |
| Lines & Shapes | 7 | Shape & Pattern Island |
| Patterns | 6 | Shape & Pattern Island |
| Storytelling | 6 | Storybook Land |
| Imagination | 6 | Space Art Galaxy |
| Fine Motor | 7 | Little Inventors Lab |
| **Total** | **50 ✔** | |

### 8.3 Games, stories, vector pages, learning

| Item | Island | Note |
| --- | --- | --- |
| Guess the Colour, Memory Colour Match | Colour Kingdom | colour identity |
| Bubble Pop | Colour Kingdom (balloon stall) | colour matching |
| First Letter, Odd One Out | Animal Art Forest | animals + letters |
| Shape Hunt, Pattern Path, Count and Tap | Shape & Pattern Island | Bobo's island |
| Finish the Picture | Nature Art Garden (butterfly) + Space (rocket window) | one game, two contexts — implement as two levels |
| *Noor and the Lost Star* | Storybook Land | Noor |
| *Haroon and the Rainbow Rocket* | Storybook Land | Haroon (recording exists) |
| *Zimal and the Fairy Garden* | Storybook Land (also reachable from Nature Garden bench) | Zimal |
| *Bobo and the Honey Hunt* | Storybook Land + Animal Forest | **recording missing** |
| 21 vector animal pages | Animal Art Forest | flagship |
| Letters (8) + Numbers (10) tracing | Little Inventors Lab ("blueprint letters") + Colour Kingdom (numbers on balloons) | split by island tone |

**Orphan check:** all 32 pages, 50 skills, 10 games, 4 stories and 21 vector pages are assigned. Nothing is
left without a place; nothing is claimed that does not exist.

---

## 9. Cross-island rules

1. **One guide at a time**, and an island's guide is fixed except Storybook Land (rotating narrator).
2. **Accent discipline:** an island's accent never appears on another island's level path.
3. **Never lock creativity:** the Studio door (and Gallery) is present on every island and is never locked.
4. **Unlock chain:** Colour → Animal → Nature → Shape → Storybook → Space → Inventors. Each new island
   unlocks on the previous island's third node, so a child always has two worlds available.
5. **Return path:** every island exit is the exact reverse of its entry (same duration, same direction) so
   the world stays spatially believable.
6. **Content beats decoration:** if an island's level count would drop below 6, it ships with lessons and
   games rather than filler pages.
7. **One new page family per island maximum** in the first art pass — Colour Kingdom, Animal Forest and
   Inventors ship with existing art; Shape, Space and Storybook need new pages (listed above).

---

## 10. What is implemented (and what is not)

The rules of this document now live in code. This section is the honest
scoreboard, kept next to the plan so the gaps are not lost.

**Implemented**

| Piece | Where |
| --- | --- |
| The seven islands, their names, accents, landmarks, guides, unlock chain | `lib/islands.dart` |
| Every path node's content ids, looked up in the real registries | `lib/islands.dart`, checked by `test/islands_test.dart` |
| The map screen: seven islands on a painted sea, lock explanations, progress badges | `lib/world_map_screen.dart` |
| One island's screen: header, guide, path with a "next" mark, doors | `lib/island_screen.dart` |
| Landmark silhouettes (procedural vector, one per island) | `lib/island_art.dart` |
| Studio door always open, on the map and on every island | `lib/world_map_screen.dart`, tested |
| Bilingual: island names, taglines, every new sentence | `lib/l10n.dart`, 16 keys |
| Four Pattern colouring pages for Shape Island | `tool/pages/make_pattern_pages.py` → `ci-assets/art/pages/pattern-*.png.b64`, registered in `lib/art_library.dart` |
| Four Space colouring pages for Space Art Galaxy (the last page-light island) | `tool/pages/make_space_pages.py` → `ci-assets/art/pages/space-*.png.b64` |

**Not implemented, and why**

| Gap | Reason |
| --- | --- |
| The painted multi-layer environments (L0–L4 per island) | Needs an illustrator. The map uses flat procedural silhouettes so it never pretends to be a painted scene. |
| Per-island entry/exit transitions, ambience loops | Need audio and motion work; the map opens with the standard route push. |
| Hotspot props (paint fountain, owl-tree hollow, greenhouse dome interior) | Tied to the painted layers above. |
| Games tracked per island | `games.dart` has no per-game ids, so an island's games door opens the shelf; no island path node counts a game as a step. |
| Space's 3 extra pages | Content work listed in §6; the galaxy still ships page-light (3 pages, 6 skills, 1 game). |
| The linear adventure path retired | The map is additive for now — both entry points work, so nothing a child already learned disappears. |

**The generated pages (eight).** Four Pattern pages for Shape Island and four
Space pages for the galaxy, drawn at 4x and downsampled to the same 1024x1024
1-bit line art as the hand-drawn 32, then despeckled: thresholding leaves
one-pixel holes where two strokes cross, which a child cannot fill and which
read as dirt. Each page has 16-49 closed regions (a quilt triangle, a cog tooth,
a mandala petal, a window tile, a solar cell, a comet tail band), so a small
hand can fill one thing and stop. Shared house rules live in
`tool/pages/line_art.py`. `test/art_test.dart` checks every page - old and new -
has a 1024x1024 PNG in `ci-assets`.

Three rules the Space drafts taught, now encoded in the tool: a ring must be
occluded by the planet it circles (two full ellipses read as a laser beam); a
dish must be a closed cup, not an arc with a bar near it; and a five-point star
smaller than about 46 px has a waist narrower than the stroke, so it blackens
into a blob.

**Verified in CI**

`test/islands_test.dart` proves: seven islands with unique ids, accents and
silhouettes; every path node names content that exists and maps to a screen;
the chain walks from a fresh install to all seven islands; an island never
re-locks; doors never count as steps; no two islands overlap at the map's
design size (390×820) and the closest pair is 191 dp apart; the map speaks
Urdu in Urdu mode.

**Not verifiable without a device**

How the silhouettes read at phone size, whether two lines of Urdu island names
fit under a 78 dp circle, and how the map scrolls on a short screen. All three
are on `docs/device-checklist.md`.
