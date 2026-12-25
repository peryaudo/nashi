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
  text-baseline alignments of a grid or a `GridItem`.
