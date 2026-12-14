# Bee Write Back — CAD (local only)

STEP assembly and print files for [Simon Shimel's Bee Write Back](https://github.com/shmimel/bee-write-back),
pinned to commit `dd7a18cde28c5528da33616f207a9b87dee6ebb8` (fetched 2026-12-14).

| File | What it is |
| --- | --- |
| `bee-write-back.step` | Full assembly |
| `base.stl` · `base.3mf` | Main shell |
| `keyboard.stl` | AIR40 key plate |
| `screen.stl` · `screen.3mf` | Screen bezel |
| `screen-retainer.stl` | Screen retaining clip |
| `bee-write-back.3mf` | Multi-colour print configuration |

**These binaries are gitignored.** Upstream publishes no LICENSE, so they are kept
locally for building and are not redistributed through this repo. Do not add them
to a published kit without permission from the author.

Refresh a file from the pinned commit:

```sh
gh api "repos/shmimel/bee-write-back/contents/Hardware/CAD/Print/base.stl?ref=dd7a18cde28c5528da33616f207a9b87dee6ebb8" \
  -H "Accept: application/vnd.github.raw" > base.stl
```
