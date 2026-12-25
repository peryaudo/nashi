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

The values are the oracle's and the target's. In the probes that record frames of cells, headers and footers, those
frames match except where a row says otherwise.

| Probe | Recorded | Target |
|---|---|---|
| `cells_built_by_one_jump_columns`, `..._rows`: cells built after a jump of 1000, 1200 and 2000 | only from the row before the first one seen | every row passed |
| `cells_built_by_one_jump_rows`: mounted cells after a jump of 1000 | from `c26` | the column before too |
| `content_size_of_unbuilt_cells`: equal rows, second slide, built cells | 44 | 58 |
| the same: growing rows, content height after the slides | 2873, 3172 | 2615, 3278 |
| the same: growing rows, second slide, mounted and built cells | 8, 56 | 10, 72 |
| the same: growing columns, content width after the slides | 2086, 2616 | 1960, 2392 |
| `content_size_row_steps_two_sections_*`, spacing 0: content length once section 1 is built | 563 (columns), 566 (rows) | 584 |
| the same, spacing 8 | 744 throughout | 704 once section 1 is built |
| `content_size_row_steps_three_sections_*`: content length once a later section is built, spacing 0 and 8 | 735 and 894 (columns), 739 and 890 (rows) | 784 and 944 |
| the same four probes: built headers and footers | those of the sections reached | those of every section |
| `pinned_headers`: content height, spacing 0 and 9 | 854, 1151 | 840, 1047 |
| `pinned_footers_and_both`: content height, footers and both | 845, 973 | 920 then 840; 1058 then 978 |
| `pinned_in_rows`: content width, headers, footers and both | 814, 1128, 1035 | 904; 1104 then 1024; 955 |
| `scroll_to_cell_and_header`: content length, columns and rows | 4577, 4710 | 4670, 4670 |
| the same: offsets reached to `r125`, `h3` and `r7` | 1424, 2445 (columns); 1488.667, 2502.667, 49 (rows) | 1448, 2473; 1510, 2535, 40 |

After a jump of up to 900 points (800 from rest) the oracle builds every row passed, and after one of 1000 or more it
leaves them unbuilt, in grids 300 points long. No other length is recorded, so what the distance is measured against is
not known. `cells_built_by_one_jump_in_short_*` (150 points) and `cells_built_by_one_jump_in_long_*` (600 points for
columns, 400 for rows) ask it; they have no golden yet.

The content length of a grid of several sections changes when a later section is first built, by amounts that differ
between columns and rows; no rule found gives them. The target builds the header and footer of every section of a
`ForEach` of sections at once.
