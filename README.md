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
| `preonic-5x12.scad` | OpenSCAD source for a 5×12 (60-key) case in two parts (base + faceplate): switch cutouts, USB-C slot, recessed phone bay, cable route |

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
