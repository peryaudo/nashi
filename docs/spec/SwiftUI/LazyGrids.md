<!-- SPDX-License-Identifier: Apache-2.0 -->
# SwiftUI/LazyGrids

Spec memo for `LazyVGrid`, `LazyHGrid` and `GridItem`. Scroll views, lazy mounting, pinned section views and `scrollTo` are
in [ScrollContainers](ScrollContainers.md), size and place in [Layout](Layout.md), identity in [ViewCore](ViewCore.md).
What is left out is in [the gaps file](../../known-gaps/SwiftUI/LazyGrids.md).

"Documented behavior" comes from the cited pages. No golden of this area exists yet, so nothing here is an oracle answer;
where the oracle differs from a page, the oracle decides.

## Sources

Fetched 2026-12-25, one page at a time; the documentation pages in their JSON form under
`https://developer.apple.com/tutorials/data/documentation/...`. S stands for
`https://developer.apple.com/documentation/swiftui`.

| Tag | Page |
|---|---|
| [V] [V.init] | S/lazyvgrid, S/lazyvgrid/init(columns:alignment:spacing:pinnedviews:content:) |
| [H] [H.init] | S/lazyhgrid, S/lazyhgrid/init(rows:alignment:spacing:pinnedviews:content:) |
| [item] [item.init] | S/griditem, S/griditem/init(_:spacing:alignment:) |
| [item.members] | S/griditem/size-swift.property, /spacing, /alignment |
| [size] | S/griditem/size-swift.enum with fixed(_:), flexible(minimum:maximum:), adaptive(minimum:maximum:) |
| [wwdc] | https://developer.apple.com/videos/play/wwdc2020/10031/ (Stacks, Grids, and Outlines in SwiftUI) |

## Scope

Must match: the global frames of the cells, headers and footers and of the grid, for several widths (heights for
`LazyHGrid`); the content size of the scroll view around it; which cells are built, mounted and unmounted while scrolling.
`GridItem` fixed, flexible and adaptive, the spacings, the alignments and section headers are in the goal.

At most 50 public probes; those added to show a rule from a second input of its own do not count toward this (the item's
goal). Single pixels are bounded by PROMPT.md §7.6, "Single pixels in a line of an app". That the cells, headers, footers
and their texts are drawn is held by a unit test on the picture of a session.

## Declarations

- `Sources/SwiftUI/LazyGrids.swift` holds the area. `PinnedScrollableViews` is `SwiftUI/ScrollContainers`'.
- The pages show the builders as `ContentBuilder`; Nashi writes `ViewBuilder`, as elsewhere.
- `GridItem` and `GridItem.Size` are `Equatable` and `Sendable` [item] [size].

## Documented behavior

- D1. A lazy grid arranges its children in two dimensions and creates them only when they are needed for display; a
  `Grid` creates all at once. `LazyVGrid` grows vertically, `LazyHGrid` horizontally, both without bound [V] [H].
- D2. `LazyVGrid` takes its columns from an array of `GridItem` and fills the first row from the leading to the trailing
  edge, then the next [V]. `LazyHGrid` takes rows and fills the first column from top to bottom, then the next [H].
- D3. A `LazyHGrid` makes each column as wide as its widest cell. It does not see all views of a row, so a row's size and
  the spacing after it come from its `GridItem` [item].
- D4. `GridItem.size` is the width of a column or the height of a row; `spacing` is the distance to the next item, and nil
  asks for a platform default [item.members]. The initializer's defaults are `.flexible()`, nil and nil [item.init].
- D5. `GridItem.alignment` places a view so that the same relative point of the view and of its grid space coincide
  [item.members].
- D6. `fixed(length)` is one item of that length [size].
- D7. `flexible(minimum:maximum:)`, by default 10 and infinity, takes the grid's length less spacing and inflexible items,
  divided by the number of flexible items, clamped to the bounds [size].
- D8. `adaptive(minimum:maximum:)`, maximum infinity by default, puts one or more items into the space that one flexible
  item would get. The bounds and spacing decide how many; it prefers as many items of the minimum length as fit and lets
  them grow up to the maximum [size]. The session describes it as as many equally wide columns as keep the minimum, so
  the count follows the width, and default items as equal-width columns that fill the grid [wwdc].
- D9. The grid's `alignment` is `.center` by default (horizontal for `LazyVGrid`, vertical for `LazyHGrid`), `spacing`
  nil, `pinnedViews` empty [V.init] [H.init]. The pages describe `alignment` as the grid's alignment within its parent and
  `spacing` as the distance between the grid and the parent's next item. The example of [item] gives a `LazyHGrid` a
  `spacing` of 5 beside per-row spacings, which reads as the distance between columns (U9 asks).

## Unspecified: confirm with a probe

Column wording is for `LazyVGrid`; each point also asks the same of the rows of `LazyHGrid`. W is the proposed length.

- U1. Flexible items with bounds. With W = 300, spacing 8 and items `[flexible(maximum: 50), flexible(), flexible()]`: a
  single equal share clamped gives 50, 94.67, 94.67; handing the rest to the later items gives 50, 117, 117.
- U2. Whether the order of items matters: the same three with the bounded one last (50 at the end after 94.67, 94.67 or
  after 117, 117), and a `flexible(minimum: 200)` in first, middle or last place.
- U3. Fixed items: whether one listed after the flexible items is still taken off first, and whether every spacing is taken
  off, the one after the last item included (give the last item a large spacing).
- U4. Overflow: fixed lengths or minimums plus spacing longer than W. Which columns shrink, what the grid's frame is, and
  whether the columns start at the leading edge, are centered or follow the grid's alignment.
- U5. Columns shorter than W (only fixed, or capped): whether the grid's frame is W or the columns' sum, and where the
  block stands for `.leading`, `.center` and `.trailing`, inside a parent wider than both.
- U6. Adaptive count and length: whether the count is the largest n with n·minimum + (n−1)·spacing ≤ W and the length
  (W − (n−1)·spacing)/n capped at the maximum; what a capped count leaves over and where; the case of W below the
  minimum (one column of which length, or none); maximum below minimum; probes on both sides of a boundary width.
- U7. Adaptive beside others: whether it counts as one flexible share when mixed with fixed and flexible items, how two
  adaptive items share, and which spacing lies between the columns it makes and after its last one (its item's).
- U8. Default spacings (nil): between columns and between rows, for colors, texts and mixed contents, and whether an
  item's nil spacing differs from the grid's nil spacing. An explicit 0 against nil.
- U9. Whether the grid's `spacing` separates rows of a `LazyVGrid` (columns of a `LazyHGrid`) only, or also the grid from
  its neighbors in a parent stack. Probe a grid with spacing 40 between two siblings.
- U10. Cell proposal: the column's length across and nil, the row's height or something else along. Tell apart with a
  `GeometryReader` or a color (10 long if nil), a wrapping text and a fixed frame longer than the column (centered,
  leading or clipped).
- U11. Row length: whether it is the longest cell of the row, and whether the shorter cells are then proposed again.
  For `LazyHGrid`, whether a column's width counts only its own cells (two columns of different widths).
- U12. Alignment in a cell: the default when `GridItem.alignment` is nil (center, or taken from the grid's alignment), each
  component of `.topLeading` and `.bottomTrailing` with a cell smaller than both the column width and the row height, and
  different alignments in two items of one row.
- U13. The last row or column left incomplete: its cells' places; a single child; no child at all (grid frame).
- U14. The grid's size across its scroll axis, a `LazyHGrid` whose rows are shorter or taller than the view (and where the
  rows stand for `.top`, `.center`, `.bottom`), and a grid given no cross proposal (a `LazyVGrid` with flexible or
  adaptive columns in a horizontal scroll view) or placed outside any scroll view.
- U15. Rounding: column widths such as 100/3 in the recorded frames, and positions after several of them.
- U16. Children of the content: whether each element of a `ForEach` or `Group` with several views, a `Divider`, an
  `EmptyView` or a false `if` takes a cell; a modifier on a `ForEach`.
- U17. Sections: whether a header or footer spans the grid's whole length across or one cell, its proposal and alignment,
  the spacing between it and the rows, whether each section starts a new row, and the default spacing around it.
- U18. Pinning with `sectionHeaders`, `sectionFooters` and both, in both directions, against the rules S10 of
  [ScrollContainers](ScrollContainers.md) for stacks.
- U19. Mounting: whether a whole row or column is built, appears and disappears together; whether anything beyond what is
  seen is built; what stays built after leaving (S11, S12 there for stacks). Record counts per cell with offsets.
- U20. The content size while rows are unbuilt, with equal and with growing row lengths (the estimate of stacks has no
  known rule, see S13 there).
- U21. Recomputing on change: columns after the width or the `columns` array changes at run time, and the offset kept.
- U22. `scrollTo` of a cell that is not built, and of a section header.
- U23. An empty `columns` array, and zero or negative lengths and spacing: the frames, or that the process ends.

## Probing

- Frames by `GeometryReader` in global coordinates. Set widths with `frame(width:)` around the grid or the scroll view, so
  that several widths come from one device. A background reader on the grid records its own frame.
- Read the scroll view and its `contentSize` as in [ScrollContainers](ScrollContainers.md), "Probing"; tell mounting by
  counts of row-view `init` and `body`, `onAppear` and `onDisappear` with the offset.
- Choose widths and lengths so that the alternatives of a point differ by more than a pixel.
