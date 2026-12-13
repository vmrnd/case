# Case

3D-printable case parts plus an OpenSCAD script for resizing the bottom shell.

## Files

| File | What it is |
| --- | --- |
| `basic-top.stl` | Basic top shell |
| `basic-bottom.stl` | Basic bottom shell — also the input the script stretches |
| `basic-bottom-modified.stl` | Bottom shell after the stretch / USB-C modification |
| `full-top.stl` · `full-bottom.stl` | Larger (full-size) top and bottom shells |
| `anti-rollback-arm.stl` | Small anti-rollback arm |
| `basic.scad` | OpenSCAD source that stretches `basic-bottom.stl` in X/Y and cuts a USB-C opening |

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
