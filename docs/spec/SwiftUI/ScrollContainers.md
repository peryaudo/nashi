<!-- SPDX-License-Identifier: Apache-2.0 -->
# SwiftUI/ScrollContainers

Spec memo for `ScrollView`, `LazyVStack` and `LazyHStack` with pinned section views, and `ScrollViewReader` with
`ScrollViewProxy.scrollTo(_:anchor:)`. Evaluation and identity are in [ViewCore](ViewCore.md), size and place in
[Layout](Layout.md), the `UIScrollView` model in [UIScrollView](../UIKit/UIScrollView.md), `List` in [List](List.md). What is
left out is in [the gaps file](../../known-gaps/SwiftUI/ScrollContainers.md).

"Documented behavior" comes from the cited pages; "Oracle answers" from the goldens of the area's public probes, which
decide where the two differ.

## Sources

Fetched 2026-12-24, one page at a time, in their JSON form under `https://developer.apple.com/tutorials/data/documentation/...`.
S stands for `https://developer.apple.com/documentation/swiftui`.

| Tag | Page |
|---|---|
| [views] | S/scroll-views |
| [SV] [SV.init] | S/scrollview, S/scrollview/init(_:content:) with init(_:showsindicators:content:) |
| [SV.members] | S/scrollview/content, /axes, /showsindicators, /body |
| [V] [V.init] | S/lazyvstack, S/lazyvstack/init(alignment:spacing:pinnedviews:content:) |
| [H] [H.init] | S/lazyhstack, S/lazyhstack/init(alignment:spacing:pinnedviews:content:) |
| [perf] | S/creating-performant-scrollable-stacks |
| [group] | S/grouping-data-with-lazy-stack-views |
| [pinned] | S/pinnedscrollableviews, /sectionheaders, /sectionfooters |
| [reader] | S/scrollviewreader, /init(content:), /content |
| [proxy] [scrollTo] | S/scrollviewproxy, S/scrollviewproxy/scrollto(_:anchor:) |
| [indicators] [visibility] | S/view/scrollindicators(_:axes:), S/scrollindicatorvisibility with its four values |
| [axis] | S/axis, S/axis/set, their members |
| [section] | S/section, S/section/init(content:footer:), init(content:header:footer:) |
| [optionset] | https://developer.apple.com/documentation/swift/optionset |

## Scope

Must match: the global frames of the scroll view, of its content and of the children of a stack; the content size and offset;
which children of a lazy stack are built, appear and disappear while scrolling; the place of pinned headers and footers; where
`scrollTo` lands; the effect of a drag through a session; the indicators; the safe area. `List` is a scroll view too [views],
so `scrollTo` reaches its rows.

At most 70 public probes. Single pixels are bounded by PROMPT.md §7.6, "Single pixels in a line of an app": indicator
edges and whatever shows through a translucent header are not owed to the pixel. That the content, the headers, the
footers, their texts and a visible indicator are drawn is held by a unit test on the picture of a session.

## Declarations

- `Sources/SwiftUI/ScrollContainers.swift` holds the area. The `Section` initializers with a footer, and a footer in a
  `List`, are `SwiftUI/ListStyling`'s.
- `Axis` is declared here, being the type of `ScrollView.axes`. `Axis` and `Axis.Set` have `Int8` raw values and
  `PinnedScrollableViews` `UInt32` ones (`compile_axis_and_option_sets`).
- The pages show the builders as `ContentBuilder`; Nashi writes `ViewBuilder`, as elsewhere.

## Documented behavior

Scroll view

- D1. A scroll view shows its content in a scrollable region and follows the platform's scroll gestures. It scrolls
  horizontally, vertically or both, and does not zoom [SV]. The default axis is vertical [SV.init] [SV.members].
- D2. `showsIndicators` is true by default; with false there is no indicator [SV.init] [SV.members]. Indicators show for a
  while and are not permanent [SV]. The initializer with `showsIndicators` is deprecated in 27.3 [SV.init].
- D3. Where the content starts can be changed with `defaultScrollAnchor` [SV], which belongs to `SwiftUI/ScrollPosition`.
- D4. A frame limit on the scroll view makes content wider than it scroll inside it [perf].

Indicator visibility

- D5. `scrollIndicators(_:axes:)` sets the preference for the scrollable views below it, on both axes by default. A scroll
  view does not hand the setting of the axes it scrolls on to scroll views nested inside; they inherit only the other
  axes [indicators].
- D6. `hidden` asks for no indicators, `visible` for indicators, which may still show only while scrolling on iOS, and
  `automatic` leaves it to the view [indicators] [visibility]. `never` acts as `hidden` and also overrides a view that
  would keep them [visibility]. The pages do not say which wins between this modifier and `showsIndicators`.

Lazy stacks

- D7. A lazy stack creates its items only when it needs them on screen [V] [H], "visible or almost visible" [views]; a plain
  stack builds all of them [views] [perf]. Geometry is known only for what has become visible, which trades some layout
  accuracy for speed [perf]. Lazy stacks do not scroll by themselves [group].
- D8. `LazyVStack` takes a horizontal alignment and `LazyHStack` a vertical one, `.center` by default; `spacing` nil lets
  the stack choose a default distance for each pair of neighbours; `pinnedViews` is empty by default [V.init] [H.init].
- D9. `Section` groups the children of a lazy stack; it draws nothing itself and may hold a header and a footer [group].
  By default these scroll with the content. With `sectionHeaders` headers stick to the top, with `sectionFooters` footers to
  the bottom; in a horizontal stack to the leading and the trailing edge [group] [pinned].

Reader and proxy

- D10. `ScrollViewReader` gives its builder a proxy. The proxy may be used only from actions made there, such as a button
  or `onChange`; using it while the builder runs is a runtime error [reader] [proxy].
- D11. `scrollTo(_:anchor:)` looks through the scroll views the reader contains for the first with a child of that
  identifier and scrolls to it [scrollTo]. Identifiers come from `id(_:)` or from `ForEach` [reader].
- D12. With no anchor it scrolls the least amount that makes the view wholly visible. With an anchor, the point of that
  unit position in the view is brought to the point of the same unit position in the scroll view [scrollTo].
- D13. The reader's example calls it inside `withAnimation` [reader]. Animation is `SwiftUI/Animations`; here the probes
  record the offset at rest only.

Option sets

- D14. `Axis.Set` and `PinnedScrollableViews` are option sets: each member is a bit and sets combine as sets
  [axis] [pinned] [optionset]. The numbers of the bits are on no page.

## Dragging

A probe cannot touch (PROMPT.md §2.3a). A finger in a session scrolls by the model of
[UIScrollView](../UIKit/UIScrollView.md), "Dragging": the 10 point distance, the stop at the ends and the absence of
deceleration and rubber band are Nashi's choices and no recording holds them. A `ScrollView` must move by the same model,
along its own axes only; a drag across its axis leaves it where it is and may move an enclosing scroll view. An offset
the program set across stays during such a drag. An indicator shows only while a finger scrolls (S21). A drag that
starts on a button in the content scrolls and does not run the button's action.

## Drawn parts and landscape

A scroll view draws no background of its own; what is behind it shows. In a session turned to either landscape the
background of the screen that holds a scroll view reaches the edges of the screen on every side, under the side insets too,
while the content keeps its frames: the rule of [List](List.md), "The background in landscape", decided in one place
(`backgroundReach` in `Sources/SwiftUI/SystemParts.swift`). It holds for a screen alone, in a `NavigationStack`, pushed, in a
tab and in a sheet, whose background ends at the sheet's edges. A pinned header over a safe area edge follows S10.

## Probing

- Frames are read with `GeometryReader` in global coordinates; offsets and sizes are within one pixel (PROMPT.md §7.3).
- The container is reached with public API only, by walking `subviews` from the hosting view and testing `as? UIScrollView`
  (as in [List](List.md)). Record how many there are and `frame`, `contentSize`, `contentOffset`, `contentInset`,
  `adjustedContentInset` and `showsVerticalScrollIndicator` / `showsHorizontalScrollIndicator`.
- Programmatic scrolling is by `scrollTo` from an `onChange`, or by `setContentOffset(_:animated: false)` on that view.
- Which children exist is told by counts of `body`, `init` of the row view, `onAppear` and `onDisappear`, each recorded
  with the offset at which it happened.
- Use children of fixed size large enough that the alternatives below differ by more than a pixel.

## Oracle answers

Probe names are those under `SwiftUI/ScrollContainers`. Lengths are points; the screen is 402 by 874 with insets 62 and 34.

The container

- S6, S7. The scroll view is a `UIScrollView`. It reaches the screen's edge on every side where its region meets the safe
  area, with adjusted insets on the axes it scrolls along only; the content rests at the region's place. A view that meets
  no edge has its region as frame and no inset (`safe_area_at_rest_and_slid`, `padded_view_away_from_edges`,
  `built_at_first_columns`, `nested_readers`). Under a large title the top inset is 168, and 116 once scrolled by 52 or more,
  when the bar is 54 high (`large_title_over_scroll_view`).
- S1. Across its axis the view is as large as its content, even wider than the screen, and along it takes the proposal
  (`content_smaller_and_wider_than_view`). Short content sits at the start of the axis.
- S2. The content is proposed nil along the scroll axis and the view's length across (`color_content_proposal`,
  `unsized_content_proposals`, `geometry_reader_content`, `wrapping_text_content`). A `GeometryReader` there reads no insets
  (S8). An empty content is 10 long (`empty_content`).
- S3. Several children are stacked vertically with default spacing, in a horizontal view too
  (`several_children_without_stack`).
- S4. With both axes the content is proposed nil on both and centered while smaller (`both_axes_small_content`,
  `both_axes_large_content`). With no axis the content's place and content size are the view's region
  (`empty_axis_set`). An offset set by `setContentOffset` stays until a length changes.

Lazy stacks

- S9. A lazy stack takes the whole proposal across and its default spacing is that of the eager stack. Outside a scroll
  view the screen is what shows (`lazy_stack_without_scroll_view`, `vertical_alignments`,
  `horizontal_alignment_and_spacing`).
- S11, S12. The rows that intersect the scroll view's bounds, safe areas included, appear; the others disappear. The first
  two rows are built even when they are not seen. Scrolling on by an offset builds the rows passed; a row keeps its body
  and state after leaving (`built_at_first_short_rows`, `built_at_first_tall_rows`, `rows_appear_and_disappear`,
  `built_row_body_on_scrolling`, `row_state_after_leaving`, `lazy_stacks_after_other_content`).
- S10. Sections are pinned at the edges of what no inset covers, over the rows. A header stays until its section's footer
  pushes it out; a footer stands at the far edge until its section's header pushes it. A pinned view belongs to a section
  that intersects the bounds, a footer only where it is itself seen; a header pushed out of the bounds is placed its own
  length before its section (`pinned_headers_vertical`, `pinned_footers_vertical`, `pinned_both_vertical`,
  `pinned_headers_horizontal`, `pinned_header_drawn_above_rows`). Outside a lazy stack a section does not pin and its
  parts take the enclosing stack's spacing (`sections_outside_lazy_stacks`).
- The stack's spacing, given or default, lies between a pinned header or footer and the part of its section that pushes
  it (the later mounts of `pinned_both_vertical`, a `LazyVStack`).
- S13. Equal rows with no section give the exact content size, and the estimate stays under offsets that build at most a
  row (`content_size_equal_rows`, `content_size_with_sections_and_single_views`). Where the first rows are longer than
  the rest, the size is that of every view at their length, built rows or not (`vertical_alignments`). Otherwise it is an
  estimate that no rule found here gives (`content_size_growing_rows`); see the gaps file.
- A modifier on a `Group` or a `ForEach` in a lazy stack applies to each element, and each element stays a row under the
  stack's spacing and alignment (`vertical_alignments`). A `Toggle` or a horizontal `ScrollView` is one row, directly or
  as a view's body (`built_at_first_short_rows`). The target applies the same to the app's own modifiers and to the
  others named in the gaps file, which no probe records.
- A lazy stack in a horizontal view that stands wholly below what a vertical view shows builds and mounts the columns its
  own scroll view holds (`built_at_first_columns`).
- A horizontal `ScrollView` under a large navigation title leaves the bar's large title as it is, slid or not
  (`large_title_over_scroll_view`, the label's origin and height; its width, which is the system font's, is
  `SystemFont/scroll_view_large_title_width`).

`scrollTo`

- S15, S16. The reference region is the view inside its insets. An anchor brings the point of the target to the same
  unit point of the region; no anchor moves the least, a target longer than the region going to its far end. The offset
  stops at the ends, anchors outside 0...1 included (`scroll_to_top_anchor`, `scroll_to_center_anchor`,
  `scroll_to_bottom_anchor`, `scroll_to_without_anchor`, `scroll_to_near_the_ends`, `anchor_outside_unit_range`,
  `scroll_to_horizontal_anchors`, `scroll_to_on_both_axes`).
- S17. A far row of a lazy stack is reached by estimate; only the rows about the target are built, and those above it
  that show move it before it rests (`scroll_to_unbuilt_lazy_row`).
- S18. A missing identifier does nothing, a doubled one finds the first; `ForEach` elements, views with `id(_:)` inside a
  row, a section header and rows of a `List` are found. A modifier around a `ForEach` is part of its elements
  (`scroll_to_missing_and_duplicate_identifiers`, `scroll_to_inner_element_and_header`, `scroll_to_list_row`).
- S19. The first scroll view in the reader that has the identifier scrolls; a reader with none in it scrolls the one around
  it (`reader_with_two_scroll_views`, `nested_readers`, `reader_inside_scroll_view`).
- S20. The offset changes after the call returns. A call from `onAppear` works; a row inserted in the same step is not
  found (`offset_when_scroll_to_returns`, `scroll_to_from_on_appear`, `scroll_to_row_inserted_in_same_step`).
  Called from `onAppear` as the scroll view first shows, anchor `.center` in a `LazyVStack` of sections with pinned
  headers is recorded two ways. With headers of a fixed height that span the stack, the view's middle comes half the
  scroll view's whole height below the top inset, 48 points further on than S15
  (`scroll_to_section_row_from_on_appear`, `scroll_to_second_section_row`). With headers at their own height, only as
  wide as their text, it comes to the middle of the region of S15 (`scroll_to_section_rows_of_different_widths`,
  `scroll_to_section_text_rows_of_different_widths`). No rule found says which of the differences decides. The target
  takes the whole height when the pinned headers are as wide as the stack and the anchor is `.center`, and follows S15 otherwise: with `.bottom`, headers of a fixed height that span the stack
  give the offset of S15 (`SwiftUI/OverlaysAndBackgrounds/scrolled_bottom_edge_after_scroll_to`, `pinned830`).
  The same stack called again at rest, and a nested `ForEach` without sections, follow S15
  (`scroll_to_again_after_resting_in_sections`, `scroll_to_nested_row_without_sections`); no anchor follows S15
  (`scroll_to_section_row_without_anchor`), and a missing identifier does nothing
  (`scroll_to_absent_identifier_in_sections`).

Indicators and updates

- S21, D6. The flag is true on the axes scrolled, false with the initializer's flag off or with `hidden` or `never`;
  `visible` wins over the initializer. The thumbs are those of the `UIScrollView` memo, with 62 cleared at the screen's
  bottom for both (`indicators_by_default`, `indicators_with_each_visibility`,
  `indicators_initializer_off_modifier_visible`, `indicator_setting_in_nested_views`).
- S21, the views. A `ScrollView` holds the content view and then its indicators, the vertical before the horizontal, all
  of private classes; the one public view of an indicator is a `UIView` of its size (`both_axes_tree`, and the recording
  of `Tests/SwipeApp` in `harness/scenario-swipe`). The content view has the content's size, at the place the content has
  at offset zero. Every shown axis has an indicator, content that fits included; `hidden`, `never` and the initializer's
  flag leave it out (`across_tree_long_and_short`, `indicator_settings_tree_across`, `indicator_settings_tree_down`).
  Its alpha is 0 in every settled tree, so the target shows it only while a finger scrolls.
- S21, the indicators' frames. Before the offset has changed, the mark is 7 by 3 points at the end of its track
  (`down_tree_in_fixed_frames`, `sheet_tree_across`). A change of the offset gives the `UIScrollView` length; a change
  of the content alone keeps the frame (`across_tree_long_and_short`, `down_tree_filling_screen`). Content that fits
  gives the content's length with the insets less 6, less how far the offset is from its rest, ending at the track's end.
  With both axes, the track across ends 3 points earlier where the content runs on downward, though not at rest
  (`both_axes_tree`). A view that ends 101 points short of the screen's trailing side takes none of the insets into the
  track down (`down_tree_filling_screen`). In a row of a `List` or `Form`, 16 points inside the card's sides, the track
  across ends 10 points short of the view's ends (`list_and_form_row_tree`); the target takes the card's 26-point radius
  less the distance to the card's side, the screen's 62 in the same way for the track down.
- S21, offsets. An offset set across the axis by `setContentOffset` stays, and moves the content and the indicator
  (`cross_axis_offset_tree`). `scrollTo` reaches a `ScrollView` in a row of a `List`, and the list does not take the
  identifier for one of its rows (`list_and_form_row_tree`).
- S22. The offset stays under outside changes and is clamped when content no longer reaches it. No body of the owner or
  the reader runs for scrolling (`offset_after_outside_state_change`, `offset_after_row_inserted_above`,
  `offset_after_rows_removed`, `bodies_run_while_scrolling`).
- S23. The raw values are 0 and 1 for `Axis`, 1 and 2 for both option sets, and the four visibilities are unequal
  (`compile_axis_and_option_sets`, `compile_reader_indicators_and_footers`).

## A layout that does not rest

A rule of the target, not of iOS, which no recording holds. A pass of layout asks for another where a layout measured
something that changes what it was laid out from: a `ScrollView` whose content size changed while its content was drawn,
a lazy stack outside a scroll view whose length changed, a `List` that waits for its search field. After 16 passes in a
row that only such a request asked for, with no change of state, input or environment and the root in the same frame,
the program ends with a message naming the view and what kept asking. Any other request starts the count again, so an
app whose own code changes state in every pass keeps the rule of [ViewCore](ViewCore.md) F2.

A lazy stack in a scroll view answers its widest view's width when that is more than it is offered, and is offered that
width next. So a `VStack` or `HStack` whose views leave nothing of the offer answers the offer itself: added up again,
their lengths can exceed it by a rounding, which each pass would then add to without end.

In `wrapping_text_width_by_proposal`, a vertical scroll view takes its
wrapping text stack's measured width at each of five proposals. The outer
container still takes the proposed width, and the indicator starts six points
from the scroll view's trailing edge. The probe uses the strict test font.

## Not probed

- The case of S20 with an anchor other than `.center`, `.top`, `.bottom` and nil (`.top` gives the same offset by either
  rule), with unpinned or no headers but sections, with pinned footers, in a `LazyHStack`, and with headers that
  span the stack at their own height, or narrower ones of a fixed height. The last two would tell whether the width or
  the height of a header decides.
- The estimate of a lazy stack's content size has no rule yet: none found gives `content_size_growing_rows` and
  `content_size_with_sections_and_single_views`. The size and built views after each single row is built would settle it.
- A pinned footer pushed out of the bounds, a pinned header of a vertical view pushed wholly out: positions at offsets
  within one header length of a section's end.
- A non-finite anchor leaves the offset where it is.

