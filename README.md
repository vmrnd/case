# Case

3D-printable cases for ortholinear keyboards.

## Layout

| Path | What it is |
| --- | --- |
| `preonic-5x12.scad` | 5×12 (60-key) case — base, keyboard plate and faceplate |
| `preonic-base.stl` · `preonic-plate.stl` · `preonic-face.stl` | Exported parts, in assembly orientation |
| `preonic-plate-print.stl` · `preonic-face-print.stl` | The same two parts already flipped to print flat on the bed |
| `legacy/` | Original shells for a different design, plus `basic.scad` which stretches them |
| `reference/bee-write-back-cad/` | Third-party CAD from the Bee Write Back project, local only |
| `reference/bee-write-back-docs/` | Chinese build reference for the same project, local only |

## 5×12 case (Preonic)

A true 5×12 ortholinear grid: 60 keys at **19.05 mm** pitch, **14 × 14 mm** MX
cutouts, a **228.6 × 95.25 mm** key field and a 5 mm bezel — a 238.6 × 105.25 mm
keyboard plate. Every key is 1u.

It prints in three parts, following the Bee Write Back arrangement:

| Part | Size (mm) | Role |
| --- | --- | --- |
| `base` | 238.6 × 190.65 × 12.25 | Tray; phone rests on its floor, divider wall across the middle |
| `plate` | 238.6 × 105.25 × 4.5 | Keyboard top; 60 switch cutouts, drops into the front of the tray |
| `face` | 238.6 × 85.4 × 9.15 | Faceplate over the phone bay; window overlaps the phone's edges |

Details: a 12 × 6 mm opening in the divider for the keyboard cable, a
**Ø56.4 × 1.6 mm seat** for an adhesive MagSafe ring, and a bay sized for an
iPhone 13 (147.4 × 72.2 × 7.65 mm). Four **M3 × 12 mm button-head** screws
hold the faceplate down.

```sh
openscad -D 'part="base"'  -o base.stl  preonic-5x12.scad
openscad -D 'part="plate"' -o plate.stl preonic-5x12.scad
openscad -D 'part="face"'  -o face.stl  preonic-5x12.scad
```

Leave `part` at `assembled` to preview the three together. Layout, bay, seat
and screw sizes are all parameters at the top of the file.

Known gaps: no relief for the phone's camera bump, no PCB standoffs, and the
keyboard plate is located by its skirt rather than screwed down.

### Printing

Send the shop `preonic-base.stl` (as-is), `preonic-plate-print.stl` and
`preonic-face-print.stl` (already flipped). Printed in assembly orientation the
plate's panel and the face's body would be 200 mm bridges; face-down they are
solid on the bed and everything else is a vertical wall, so **no supports**.

PLA+ or PETG, 0.2 mm layers, 3 perimeters, 15–20 % infill, no scaling. The base
is 238.6 × 190.65 mm, so the bed needs to be at least 250 × 210.

## Legacy shells

`legacy/` holds the original parts: `basic-top`, `basic-bottom` (and a
stretched/modified bottom), `full-top`, `full-bottom` and `anti-rollback-arm`.
They are a different design — 194 × 92.6 mm, no switch cutouts — kept for
reference only.

`legacy/basic.scad` imports `basic-bottom.stl` and stretches it:

- **X:** material outside `±x_cutoff` is stretched by `scale_x`; the central band stays put.
- **Y:** the inner band `|y| < y_cutoff` is stretched by `scale_y`; the outer bands are carried outward so everything stays flush.
- **USB-C:** optional cutout on the `+Y` wall.

```sh
cd legacy && openscad -o out.stl basic.scad
```

## Reference

`reference/bee-write-back-cad/` holds the STEP assembly and print files from
Simon Shimel's Bee Write Back, pinned to commit `dd7a18c`. Its own README
records the provenance and how to refresh them. Upstream publishes no LICENSE,
so the binary files and the docs pack are gitignored and stay local.
