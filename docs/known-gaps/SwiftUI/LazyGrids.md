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
| `cells_built_by_one_jump_in_short_rows`: mounted cells after a jump of 500 in a `LazyHGrid` 150 long | `c12` to `c15` | `c12` to `c17` |
| `content_size_of_unbuilt_cells`: growing rows, content height after the two slides | 2873, 3172 | 2615, 2935 |
| the same: growing rows, second slide, mounted cells (8 mounted and 56 built in both) | `c82` to `c89` | `c84` to `c91` |
| the same: growing columns, content width after the slides | 2086, 2616 | 1960, 2392 |
| `content_size_row_steps_two_sections_*`, spacing 0: content length once section 1 is built | 563 (columns), 566 (rows) | 560 |
| the same, spacing 8 | 744 throughout | 680 once section 1 is built |
| `content_size_row_steps_three_sections_*`, spacing 0: content length once section 1 is built | 735 (columns), 739 (rows) | 720 |
| the same, spacing 8 | 894 (columns, section 1), 890 (rows, section 2) | 880 once section 1 is built |
| the same four probes, spacing 8: cells built as a section is reached | one cell of its first row | both a pass later |
| `sectioned_content_size_after_columns_width_change`, `..._rows_height_change`: three sections, content length at breadths 190 and 340 | 1287, 806 | 1329, 884 |
| the same: two sections, content length at breadth 250 | 381 | 374 |
| `pinned_headers`: content height, spacing 0 and 9 | 854, 1151 | 840, 1047 |
| `pinned_footers_and_both`: content height, footers (at rest, scrolled) and both (at 100, further) | 845, 845, 973, 973 | 920, 840, 1058, 978 |
| `pinned_in_rows`: content width, headers, footers (at rest, at 310) and both | 814, 1128, 1128, 1035 | 904, 1104, 1024, 955 |
| `scroll_to_cell_and_header`: content length, columns and rows | 4577, 4710 | 4670, 4670 |
| the same: offsets reached to `r125`, `h3` and `r7` | 1424, 2445 (columns); 1488.667, 2502.667, 49 (rows) | 1448, 2473; 1510, 2535, 40 |
| the same: rows, place of header `h3` | 267.18 | 270 |

The content length of a grid of several sections changes when a later section is first built, by amounts that differ
between columns and rows, and that of rows of growing lengths follows the estimate of a SwiftUI grid; no rule found gives
either. `scroll_to_cell_and_header` follows from it. No rule found gives
the content length that `sectioned_content_size_after_*` record after a change of breadth either; their offsets,
frames and built cells match.

The column a `LazyHGrid` mounts last after a long jump: of the columns cut by the far edge, the recorded ones mount one
with 20 or 30 points showing and leave out one with 10 (150 long, jump of 500). Jumps that cut the far column by 5 to 30
points, at several lengths, could settle it.

- Review finding open, not verified against the oracle: `Sources/SwiftUI/ScrollContainers.swift`:641: ScrollViewReader scrollTo with two scroll views under one reader, the first holding a LazyVGrid of a ForEach of Sections not all reached and the target id in the second.
