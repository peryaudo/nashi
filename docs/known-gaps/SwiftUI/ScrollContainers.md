<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: SwiftUI/ScrollContainers

The behavior this area covers is in [the memo](../../spec/SwiftUI/ScrollContainers.md). `S` stands for
`https://developer.apple.com/documentation/swiftui`.

## Not declared here

- `ScrollPosition`, `scrollPosition`, `defaultScrollAnchor`, `onScrollGeometryChange`, `onScrollPhaseChange`,
  `scrollTargetBehavior`, `scrollTargetLayout`, `scrollDismissesKeyboard`: `SwiftUI/ScrollPosition`.
- `LazyVGrid`, `LazyHGrid`: `SwiftUI/LazyGrids`. `safeAreaInset`, `safeAreaPadding`: `SwiftUI/SafeAreaInsets`.
- `scrollContentBackground`, `contentMargins`: `SwiftUI/ListStyling`, which applies margins on a `List` only; a
  `ScrollView` given margins other than zero traps as `ScrollView.contentMargins`.
- `scrollDisabled` and `EnvironmentValues.isScrollEnabled`, `scrollClipDisabled`, `scrollBounceBehavior`,
  `scrollIndicatorsFlash`, `EnvironmentValues.horizontalScrollIndicatorVisibility` and
  `verticalScrollIndicatorVisibility`, `scrollTransition`, `onScrollVisibilityChange`, `onScrollTargetVisibilityChange`,
  `scrollEdgeEffectStyle`, `scrollEdgeEffectHidden`, `safeAreaBar`, `scrollInputBehavior` (S/scroll-views).
- The collapsible `Section` initializers with `isExpanded` (S/section).

## Not probed, or not reachable by a probe

- A drag, its distance, deceleration and rubber band (no probe touches); the model is Nashi's.
- Use of a `ScrollViewProxy` while the reader's builder runs, which the page calls a runtime error (S/scrollviewreader).

## Open, not verified against the oracle

The probe set is closed, so none of these has a recording asked of it.

- Disputed probe finding 552bce8f2c003797: content size of `LazyVStack` and `LazyHStack` while views are unbuilt; no rule
  is known. The oracle records 2613, 3174, 4167, 5823, 3963 as `content_size_growing_rows` scrolls and 2309 for three
  sections in `content_size_with_sections_and_single_views`; the target gives 2625, 3000, 3562.5, 4968.75, 4968.75 and
  2220. Recordings that could settle it: `contentSize`, `contentOffset` and the built and mounted views after each single
  view is built, for one, two and three sections of equal rows with a header and a footer of other lengths, rows that
  alternate between two heights, a horizontal stack of unequal widths, and an explicit non-zero spacing. None of these is
  recorded that way.
- Pinned headers and footers: header and footer frames are not recorded at every offset within one header length before
  and after a section's end, on both axes, with headers only, footers only and both, for three short sections and for one
  section longer than the screen.
- Pinned headers and footers of a `LazyHStack` with non-zero spacing: where they stand during a push-out is not recorded.
- `scrollTo` to a view not yet built: recorded for rows of a `LazyVStack` only. The resting offset, `contentSize`, frames
  and mounted views are not recorded for a `LazyHStack`, for each of the anchors nil, `.top`, `.center` and `.bottom`
  with unequal lengths, for a jump back toward the start, or for the identifier of a section header far from the screen.
- `scrollTo(_:anchor:)` from `onAppear` as the scroll view first shows, for a view in a `Section` of a `LazyVStack`: the
  recordings show the whole-height offset (the memo, S20) where pinned headers of a fixed height span the stack, and
  the ordinary one where they stand at their own height and are narrower; the target goes by the width. Not recorded:
  headers that span the stack at their own height, narrower ones of a fixed height, the anchor
  `UnitPoint(x: 0.5, y: 0.25)`, empty `pinnedViews`, `.sectionFooters`, and sections without headers. The resting
  offset and the target's frame of `scroll_to_section_row_from_on_appear`'s screen under each of these would settle it.
- Modifiers between a lazy stack and its `ForEach` or `Group`: row frames and built views are not recorded for
  `transition(_:)`, `id(_:)`, `tag(_:)`, `badge(_:)`, `onPreferenceChange(_:perform:)`, `focused(_:equals:)`,
  `listStyle(_:)` or a custom `ViewModifier`, nor for `if`/`else` and `switch` content between sections.
- `ScrollView` configurations: the view's frame, `contentSize`, insets and indicator flags are not recorded on a pushed
  screen of a `NavigationStack`, in a tab or in a sheet, for a horizontal view inside a vertical one with a `LazyHStack`
  of rows of different heights, or with `padding` and `frame` applied to the lazy stack itself.

## Failing public probes

The values are the oracle's and the target's.

Content size of a lazy stack that has not built all its rows. The target sums the built views and takes the mean of its kind
(row, header, footer; a kind with none built, the rows') for each one not built, fixed at the first layout; while a view
is unbuilt the size is no shorter than the first view followed by, for each other view, the mean of the rows among the
first two. No single rule found gives the recordings. The oracle keeps its estimate under small offsets, and estimates
headers and footers that are not built by something other than their own length.

| Probe | Recorded | Target |
|---|---|---|
| `content_size_growing_rows` | 2613, 3174, 4167, 5823, 3963 as it scrolls | 2625, 3000, 3562.5, 4968.75, 4968.75 |
| `pinned_footers_vertical` | 1570 after the last slide | 1470 |
| `pinned_headers_horizontal` | 1536 | 1570 |
| `pinned_footers_horizontal` | 1485 | 1570 |
| `plain_child_is_never_pinned` | 1810 | 1817.05, 1818.53 |
| `scroll_to_inner_element_and_header` | 3241, then 2987 (offsets and frames agree) | 3922 |
| `scroll_to_unbuilt_lazy_row` | 6946 (offset, frames and mounted rows agree) | 6780 |
| `content_size_with_sections_and_single_views`: 3 sections (100, 200), plain with a view either side | 2309, 1810 | 2220, 1817.05 |
| `scroll_to_section_rows_of_different_widths`, `scroll_to_section_text_rows_of_different_widths` | 2486 (offset and frames agree) | 2503 |

Recordings that could settle it: the content size and built views after each row is built one at a time, with one, two
and three sections of equal rows.

## Choices no recording holds

- A drag, its distance, deceleration and rubber band are those of the `UIScrollView` model. The indicator is drawn
  while a finger scrolls and is gone when it lifts, as the settled tree of `Tests/SwipeApp` has alpha 0 after a drag.
  iOS fades it after a moment, which no recording times.
- A tap reaches only what the scroll view shows, and a pinned view before what it covers.
- A lazy stack looks through modifiers, the app's own among them, to the collection under them and applies each to
  every element, `tag(_:)`, `badge(_:)`, `onPreferenceChange(_:perform:)`, `transition(_:)`, `refreshable(action:)` and
  `listStyle(_:)` too. A `ForEach` or `Group` under `id(_:)`, `focused(_:equals:)`, `sheet` or a navigation modifier is
  one row, built at once; so is a view in `AnyView` inside a custom view's body.
- A `NavigationStack` screen takes no touches itself, so its scroll views are hit-tested from the hosting view. A `List`
  in one is not reached this way (`SwiftUI/List`).
- A form's controls in a scroll view that does not fill the screen are not cut at its bounds.
- A `scrollTo` of a `List` moves once the list has laid out, by the rows' frames.
- `LazyHStack(alignment:)` with a text baseline traps.
- Review finding open, not verified against the oracle: `Sources/SwiftUI/ScrollContainers.swift`:725: A `ForEach` or `Group` under `sheet(isPresented:onDismiss:content:)` inside `LazyVStack` or `LazyHStack`: it is taken as one row, built at once without the stack's spacing and alignment.
- Review finding open, not verified against the oracle: `Sources/SwiftUI/ScrollContainers.swift`:1317: The default spacing in a `VStack` beside a `LazyVStack` whose first or last view is an `Image(systemName:)`: the target's lazy stack does not pass that view's zero-spacing edge on to the outer stack.
- Indicators, not recorded (the memo, S21, has what is): the track down of a view that ends between 0 and 101 points
  short of the screen's side, or in a navigation stack away from the sides; the track across of a view away from the
  screen's sides at its bottom; a list row whose card is at another distance than 16 points; content longer than the view
  with the offset beyond its ends; both axes with a vertical indicator hidden. A public probe that records the window's
  tree would settle each.
- Review finding open, not verified against the oracle: `Sources/SwiftUI/ScrollContainers.swift`:473: ScrollView content wider than the proposal across the scroll axis: the width proposed to a flexible view beside a fixed child wider than the scroll view, in a vertical ScrollView (and the height in a horizontal one).
- Review finding open, not verified against the oracle: `Sources/SwiftUI/ScrollContainers.swift`:232: `scrollTo(_:anchor:)` called during the first showing of a scroll view but after `onAppear` (from an `onChange` of state that `onAppear` set), for a row in a section of a `LazyVStack` with full-width pinned headers: the resting offset is not verified against the oracle.
- Review finding open, not verified against the oracle: `Sources/SwiftUI/ScrollContainers.swift`:1388: `scrollTo(_:anchor:)` with anchor `.center` from `onAppear`, for a row in a section of a `LazyVStack` whose pinned headers differ in width (some span the stack, others are narrower): the resting offset is not verified against the oracle.
- Review finding open, not verified against the oracle: `Sources/SwiftUI/ScrollContainers.swift`:750: `ScrollViewProxy.scrollTo(_:anchor:)` for a view inside a horizontal `ScrollView` in a `List` row that is outside the list's visible area: whether the `List` also scrolls to show that row.

## A scroll view across in an app's tree

`SwiftUI/ScrollAcrossTree`. In `Tests/SwipeApp/recorded-trees.json` a horizontal `ScrollView` shows one public indicator view on
the simulator, 7 by 3 points at its trailing end while hidden. The target shows its content view (1048 by 44 and 1200 by 100
points) and two indicator views, 84 (or 73.67) by 3.

The centered texts of the rows' tiles and pages stand up to 2 points apart from the simulator's, since their widths follow the
system font, which the target does not have; the pages themselves rest where the simulator's do.
