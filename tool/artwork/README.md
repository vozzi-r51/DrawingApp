# Animal authoring scripts

These Python scripts are the **design bench** for the vector animal library.
They are not part of the app (the app is pure Dart, `lib/vector/animals/`); they
exist so the artwork can be iterated quickly — compose, render, look at a
contact sheet, run the quality gate — before a change is ported to Dart.

```bash
cd tool/artwork
python3 species2.py            # compose every page
python3 gate.py                # the quality gate (renders a mask per shape)
```

* `animals.py` — the composer: `Scene` (background, ears, eyes, cheeks) and the
  `mammal` / `bird` / `fish` / `turtle` body plans, mirroring
  `lib/vector/animals/animal_composer.dart` line for line.
* `species2.py` — the twenty recipes and the facts each page teaches.
* `gate.py` — the quality gate, mirrored from
  `lib/vector/vector_validation.dart`, plus a pixel probe that measures how much
  of every region is *actually visible* (nothing buried under a later shape).
* `vsvg.py` — small SVG path helpers.

Requires `pymupdf` and `numpy` for rendering and the pixel probe. Offline; no
image-generation services are used anywhere in this project.
