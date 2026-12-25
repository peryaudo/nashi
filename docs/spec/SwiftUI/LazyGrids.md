<!-- SPDX-License-Identifier: Apache-2.0 -->
# SwiftUI/LazyGrids

Spec memo for `LazyVGrid`, `LazyHGrid` and `GridItem`. Scroll views, lazy mounting, pinned section views and `scrollTo` are
in [ScrollContainers](ScrollContainers.md), size and place in [Layout](Layout.md), identity in [ViewCore](ViewCore.md).
What is left out is in [the gaps file](../../known-gaps/SwiftUI/LazyGrids.md).

"Documented behavior" comes from the cited pages; "Oracle answers" from the goldens of the public probes named there.
Where the oracle differs from a page, the oracle decides.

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

## Oracle answers

Column wording is for `LazyVGrid`; a `LazyHGrid` does the same with rows and its height. W is the proposed length.

- O1. Columns. The spacings of all items but the last, and the fixed lengths wherever they are listed, come off W
  (`fixed_after_flexible`, `last_item_spacing`). The other items then take their turns in order: each gets what is left
  divided by the number still to come, and takes it within its bounds (`flexible_maximum_bound`, `flexible_bound_order`,
  `flexible_minimum_order`). Lengths are not rounded (`rounding_of_shares`).
- O2. An adaptive item divides its share s into max(1, floor((s + spacing) / (minimum + spacing))) columns of
  min(maximum, (s - gaps) / count), with its own spacing between them and after them; the minimum does not bound a
  single column from below, and the maximum wins over a smaller minimum (`adaptive_count_boundary`,
  `adaptive_below_minimum`, `adaptive_maximum_below_minimum`, `adaptive_with_flexible`, `two_adaptive_items`).
- O3. The grid is as long across as the longer of W and the columns. Where the columns are longer, the same rule runs
  again with that length in place of W, and the columns start at the leading edge; where they are shorter they stand by
  the grid's alignment (`flexible_minimum_order`, `flexible_minimum_overflow`, `fixed_overflow`,
  `narrow_columns_alignment`). A scroll view centers a grid longer than itself across.
- O4. With no W each item that is not fixed gets a share of 10, and the grid is as long as its columns; drawing runs
  the rule again with that length (`grid_without_cross_proposal`).
- O5. A nil item spacing is 8, texts or not (`default_spacing_texts`, `default_spacing_colors`). The grid's spacing
  separates rows of a `LazyVGrid` only, never the grid from its neighbors (`grid_spacing_among_siblings`). Nil is the
  largest distance a stack would put between the two cells of any column of the two rows
  (`default_spacing_texts`, `default_spacing_mixed_contents`).
- O6. A negative item spacing overlaps the columns; a negative grid spacing is 0 (`negative_spacing`).
- O7. A cell is proposed its column's width and nil; the row is as long as its longest cell, and each cell is then
  proposed the column's width and the row's length (`cell_proposal`, `row_length_longest_cell`,
  `wrapping_text_cells`). A `LazyHGrid` column is as wide as its own widest cell (`column_width_own_cells`).
- O8. A cell stands in its column and row by its item's alignment, or, where that is nil, by the grid's alignment
  across and centered along (`item_alignment`, `grid_alignment_inside_cells`, `oversized_cells`).
- O9. An incomplete last row fills from the leading edge; with no cells the grid keeps its width and has no height; with
  no items it is 0 by 0 (`incomplete_single_and_empty`, `empty_item_array_and_zero_lengths`).
- O10. Each element of a `ForEach` or `Group` takes a cell, an `EmptyView` and a false `if` none, a `VStack` one, and a
  modifier on a `ForEach` applies to each element; a `Divider` lies across its column (`content_children`).
- O11. A header or footer is a row of its own across the whole grid, proposed that width and nil, standing by the
  grid's alignment; each section starts a new row, and the grid's spacing applies around headers and footers
  (`section_headers_and_footers`, `section_header_alignment_and_proposal`).
- O12. Headers and footers pin as those of the lazy stacks do (`pinned_headers`, `pinned_footers_and_both`,
  `pinned_in_rows`).
- O13. A row's cells are built, appear and disappear together. The elements of a `ForEach` are built row by row: those
  shown, the rows passed when scrolling on, and one row more while the row before it ends inside what shows
  (`mounting_while_scrolling`). A `ForEach` of sections is evaluated a section at a time, the next one once what shows
  reaches past the last (`content_size_row_steps_two_sections_*`, `..._three_sections_*`).
- O14. While rows are unbuilt, each is taken to be as long as the mean of the rows the first layout showed
  (`content_size_of_unbuilt_cells`, the resting records). A header or footer the first layout did not show counts as a
  row of that length, though it is placed by its own; a grid of one section keeps that content length however far it
  scrolls (`content_size_row_steps_one_section_columns`, `..._rows`; the first records of the two- and three-section
  probes).
- O15. A changed `columns` array rebuilds the rows and keeps the offset within the new content (`columns_change`). A
  changed width or height keeps the first row on screen in its place (`width_change`,
  `offset_kept_when_width_changes_columns`); an offset past the new end is only brought back to it
  (`offset_kept_when_height_changes_rows`). An unscrolled grid of sections stays at its start across a change of
  breadth, its header at its own length (`sectioned_content_size_after_columns_width_change`,
  `sectioned_content_size_after_rows_height_change`).
- O16. An adaptive item that its maximum holds short leaves the rest to the later items
  (`adaptive_capped_before_flexible`). A flexible item whose maximum equals its minimum has that length
  (`flexible_maximum_at_minimum`). A grid beside a color in a stack takes its share of the length across it and only
  its columns' or rows' own along (`grid_beside_color_in_stack`).
- O17. A scroll that leaves two or more of the scroll view's lengths between where its frame ended and where what shows
  now starts leaves the rows between unbuilt; then the row before the first one mounted is built
  (`cells_built_by_one_jump_*`, `..._in_short_*`, `..._in_long_*`, frames of 150 to 600 points;
  `content_size_of_unbuilt_cells`, the equal rows). A `LazyHGrid` then mounts from the column boundary nearest the new
  leading edge, though the column before may show, and builds no column beyond what shows; a `LazyVGrid` mounts from the
  row the edge is in and builds one row more as in O13.

## Not known

The recordings follow no rule found for: the content size after scrolling a grid of several sections or of rows of
growing lengths, or some content sizes of a grid of sections after its breadth changes
(`sectioned_content_size_after_*`); which of two columns cut by an edge a `LazyHGrid` mounts after a long jump, in one record of one
length; and the offsets `scrollTo` reaches to cells not yet built. Nashi takes a header's and footer's own lengths once a
later section than the first layout's is built, takes each section not evaluated as the mean of those that are, and
has `scrollTo` evaluate every section to find its view. See [the gaps file](../../known-gaps/SwiftUI/LazyGrids.md).

## Not probed

Nashi's choice, which no golden holds:

- A right-to-left layout fills a `LazyVGrid` from the right; a `LazyHGrid` keeps its direction, as `LazyHStack` does.

## Ended the process

On the simulator, one run that laid out three grids ended the process. Receiver: a `LazyVGrid` or `LazyHGrid` in a
scroll view, being laid out for the first time, with two `GridItem`s of which one is flexible with a maximum below its
minimum. Inputs: `[flexible(minimum: 80, maximum: 50), flexible()]` columns in 300; `[flexible(), flexible(minimum: 120,
maximum: 60)]` columns in 250; `[flexible(minimum: 90, maximum: 40), flexible()]` rows in 300. The oracle does not say
which of them ended it. Precondition: a flexible item's maximum is not below its minimum. `flexible_maximum_at_minimum`
asks the inputs one step short. An adaptive item with its maximum below its minimum does not end it
(`adaptive_maximum_below_minimum`).

Nashi's preconditions, each trapping by name: a flexible item's maximum below its minimum, as above; a spacing that is
not finite; a negative or non-finite fixed length or minimum; a negative or NaN maximum; an adaptive item that would make more than 10000 columns, or whose minimum and
spacing are not above zero while its share is finite; a text baseline alignment of a `LazyHGrid`.

## Probing

- Frames by `GeometryReader` in global coordinates. Set widths with `frame(width:)` around the grid or the scroll view, so
  that several widths come from one device. A background reader on the grid records its own frame.
- Read the scroll view and its `contentSize` as in [ScrollContainers](ScrollContainers.md), "Probing"; tell mounting by
  counts of row-view `init` and `body`, `onAppear` and `onDisappear` with the offset.
- Choose widths and lengths so that the alternatives of a point differ by more than a pixel.
