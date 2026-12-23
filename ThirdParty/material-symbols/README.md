# Material Symbols, Rounded style

Icons of [google/material-design-icons](https://github.com/google/material-design-icons) at commit
`10ecc14790612ca8fd164e3f4ffe9c16fc50d5b7` (2026-10-23; the repository tags no Material Symbols
release). Apache License, Version 2.0, in `LICENSE`, the file at the root of that repository.

`rounded-24px.svgs` holds the static SVG drawings at 24 px and grade 0, in the weights 100 to 700,
unfilled or filled as needed, of the icons that the table
`Sources/UIKit/SystemIcons/SystemIconTable.swift` names, and no others. No icon that is named for an
Apple platform or device (`ios_share`, `phone_iphone` and the like) is taken
(`docs/spec/UIKit/icon-set-trial.md`).

## The bundle, version 1

UTF-8 text. The first line is `nashi-icon-bundle 1`. Each further line holds an upstream file: its
path in the repository, a tab, and the bytes of the file, which hold neither a tab nor a line break
and are unchanged. Every line, the last one too, ends with a line feed. No two lines have the same
file name, and lines are in the order of their paths.

A drawing added to the table needs its line in every weight, its bytes fetched at the same commit
from `https://raw.githubusercontent.com/google/material-design-icons/<commit>/<path>`.
`Sources/UIKit/build-module` copies the bundle beside the UIKit library, which reads it from there.
