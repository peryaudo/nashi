<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: SwiftUI/LazyGrids

The behavior this area covers is in [the memo](../../spec/SwiftUI/LazyGrids.md). `S` stands for
`https://developer.apple.com/documentation/swiftui`.

## Not declared here

- The eager `Grid` with `GridRow`, `gridCellColumns`, `gridCellAnchor`, `gridColumnAlignment` and `gridCellUnsizedAxes`
  (S/grid): not this area's.
- `ScrollView`, `PinnedScrollableViews`, the lazy stacks and `ScrollViewReader`: `SwiftUI/ScrollContainers`.

## Outside the goal

- A lazy grid inside a `List` or a `Form`, grids in a right-to-left layout, drag and drop or reordering of cells, and
  text-baseline alignments of a grid (which trap) or a `GridItem`.
- A `ForEach` whose element is a view with `id(_:)`, or a custom view of several views or sections, builds all its cells
  at once.

## Failing public probes

The values are the oracle's and the target's. Every frame of a cell, header and footer these probes record matches; the
differences are content sizes, what follows from them, and which cells a long jump builds.

| Probe | Recorded | Target |
|---|---|---|
| `content_size_of_unbuilt_cells`: equal rows, second slide, built cells | 44 | 58 |
| the same: growing rows, content height after the slides | 2873, 3172 | 2615, 3278 |
| the same: growing rows, second slide, mounted and built cells | 8, 56 | 10, 72 |
| the same: growing columns, content width after the slides | 2086, 2616 | 1960, 2392 |
| `pinned_headers`: content height, spacing 0 and 9 | 854, 1151 | 840, 1047 |
| `pinned_footers_and_both`: content height, footers and both | 845, 973 | 840, 978 |
| `pinned_in_rows`: content width, headers, footers and both | 814, 1128, 1035 | 840, 1024, 955 |
| `scroll_to_cell_and_header`: content length, columns and rows | 4577, 4710 | 4670, 4670 |
| the same: offsets reached to `r125`, `h3` and `r7` | 1424, 2445 (columns); 1488.667, 2502.667, 49 (rows) | 1448, 2473; 1510, 2535, 40 |

A SwiftUI grid with rows it has not built does not count each at its own length, and after a long jump it leaves the
rows between unbuilt. The target takes the mean of the rows the first layout showed for each unbuilt row (headers and
footers by their own kind, or the rows' where none showed) and builds every row it passes. Recordings that could settle
it: the content size and the built cells after sliding by one row at a time from rest, for one, two and three sections
of equal rows with a header and a footer of other lengths, and after single jumps from rest of 400, 600, 800, 1000, 1200
and 2000 points.
