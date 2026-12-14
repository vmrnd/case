# Case

3D-printable cases for **Planck-style** (ortholinear 4×12) keyboards.

This is a workspace for building out case options — top and bottom shells, arms and other small parts — around a shared bottom shell. Nothing is redrawn from scratch: the shells are reused and stretched to fit, and `basic.scad` handles resizing the bottom shell.

## Files

| File | What it is |
| --- | --- |
| `basic-top.stl` | Basic top shell |
| `basic-bottom.stl` | Basic bottom shell — also the input the script stretches |
| `basic-bottom-modified.stl` | Bottom shell after the stretch / USB-C modification |
| `full-top.stl` · `full-bottom.stl` | Larger (full-size) top and bottom shells |
| `anti-rollback-arm.stl` | Small anti-rollback arm |
| `basic.scad` | OpenSCAD source that stretches `basic-bottom.stl` in X/Y and cuts a USB-C opening |
| `preonic-5x12.scad` | OpenSCAD source for a 5×12 (60-key) case in three parts — base, keyboard plate, phone faceplate — with a cable route from the keyboard to the phone |

## Resizing with OpenSCAD

`basic.scad` imports `basic-bottom.stl` and stretches it:

- **X:** material outside `±x_cutoff` is stretched by `scale_x`; the central band stays put.
- **Y:** the inner band `|y| < y_cutoff` is stretched by `scale_y`; the outer bands are carried outward so everything stays flush.
- **USB-C:** optional cutout on the `+Y` wall.

Edit the parameters at the top of the file (they also expose a Customizer panel), then run:

```sh
openscad -o out.stl basic.scad
```

Keep `basic-bottom.stl` alongside the `.scad` — it is imported by the script.

## 5×12 case with phone bay

`preonic-5x12.scad` is generated rather than stretched, and follows the Bee
Write Back arrangement: a base tray, a keyboard plate that drops into its
front, and a faceplate over the rear half that holds the phone.

```sh
openscad -D 'part="base"'  -o base.stl  preonic-5x12.scad
openscad -D 'part="plate"' -o plate.stl preonic-5x12.scad
openscad -D 'part="face"'  -o face.stl  preonic-5x12.scad
```

The base has a divider wall between the keyboard and the phone bay with a
12 x 6 mm opening at the phone's port height, so the keyboard cable passes
straight through it. `cable_channel = true` swaps that for a groove across the
faceplate instead.

`ring_seat = true` sinks a 56.4 x 1.6 mm circular seat in the bay floor for an
adhesive MagSafe ring; the phone then rests on the ring, so the tray rim is
computed from floor + ring + phone thickness.

Leave `part` at `assembled` to preview the three together. The phone is
`phone_w` × `phone_h` × `phone_t`; the faceplate's window overlaps its edges by
`phone_lip` so the screen is held in once the screws are in.
