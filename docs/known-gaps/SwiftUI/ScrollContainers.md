<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: SwiftUI/ScrollContainers

The behavior this area covers is in [the memo](../../spec/SwiftUI/ScrollContainers.md). `S` stands for
`https://developer.apple.com/documentation/swiftui`.

## Not declared here

- `ScrollPosition`, `scrollPosition`, `defaultScrollAnchor`, `onScrollGeometryChange`, `onScrollPhaseChange`,
  `scrollTargetBehavior`, `scrollTargetLayout`, `scrollDismissesKeyboard`: `SwiftUI/ScrollPosition`.
- `LazyVGrid`, `LazyHGrid`: `SwiftUI/LazyGrids`. `safeAreaInset`, `safeAreaPadding`: `SwiftUI/SafeAreaInsets`.
- `scrollContentBackground`, `contentMargins`: `SwiftUI/ListStyling`.
- `scrollDisabled` and `EnvironmentValues.isScrollEnabled`, `scrollClipDisabled`, `scrollBounceBehavior`,
  `scrollIndicatorsFlash`, `EnvironmentValues.horizontalScrollIndicatorVisibility` and
  `verticalScrollIndicatorVisibility`, `scrollTransition`, `onScrollVisibilityChange`, `onScrollTargetVisibilityChange`,
  `scrollEdgeEffectStyle`, `scrollEdgeEffectHidden`, `safeAreaBar`, `scrollInputBehavior` (S/scroll-views).
- `Section.init(footer:content:)` and `init(header:footer:content:)`, deprecated, and the collapsible initializers with
  `isExpanded` (S/section).

## Not probed, or not reachable by a probe

- A drag, its distance, deceleration and rubber band (no probe touches); the model is Nashi's.
- Use of a `ScrollViewProxy` while the reader's builder runs, which the page calls a runtime error (S/scrollviewreader).

## Failing public probes

The values are the oracle's and the target's.

Content size of a lazy stack that has not built all its rows. The target sums the built views and takes the mean of its kind
(row, header, footer; a kind with none built, the rows') for each one not built, fixed at the first layout. No single rule found
gives the recordings. The oracle keeps its estimate under small offsets, and estimates headers and footers that are not
built by something other than their own length.

| Probe | Recorded | Target |
|---|---|---|
| `content_size_growing_rows` | 2613, 3174, 4167, 5823, 3963 as it scrolls | 2625, 3000, 3562.5, 4968.75, 4968.75 |
| `pinned_headers_vertical`, `pinned_footers_vertical`, `pinned_both_vertical`, `unpinned_sections_scroll_away` | 1570 until all is built, then 1470 | 1470 |
| `pinned_headers_horizontal` | 1536 | 1542, later 1470 |
| `pinned_footers_horizontal` | 1485 | 1470 |
| `plain_child_is_never_pinned` | 1810 | 1817.05, 1818.53 |
| `scroll_to_inner_element_and_header` | 3241, then 2987 (offsets and frames agree) | 3463.45, then 3218 and 2918 |
| `scroll_to_unbuilt_lazy_row` | 6946 (offset, frames and mounted rows agree) | 6780 |
| `content_size_growing_rows`, rows in runs of ten distinct lengths | 3455 | 3500 |
| `content_size_with_sections_and_single_views`: 3 sections (30, 20), 3 (100, 200), 1, 6, one view either side, plain | 1570, 2309, 1394, 3154, 1810, 1760 | 1470, 2220, 1394, 2940, 1817, 1760 |

`pinned_both_vertical` also records the offset 630 after a slide past the end, where the oracle's content shrank from
1570 to 1470 and took the offset with it; the target's content was 1470 before, so the offset stays 638 as set.

Recordings that could settle it: the content size and built views after each row is built one at a time, with one, two
and three sections of equal rows.

## Choices no recording holds

- A drag, its distance, deceleration and rubber band are those of the `UIScrollView` model. The indicator is drawn
  visible after a finger has scrolled and until the program scrolls; iOS fades it away after a moment.
- A tap reaches only what the scroll view shows, and a pinned view before what it covers.
- A `ForEach` or `Group` under a modifier is one row of a lazy stack, built at once; so is a view in `AnyView` inside
  a custom view's body.
- A form's controls in a scroll view that does not fill the screen are not cut at its bounds.
- A `scrollTo` of a `List` moves once the list has laid out, by the rows' frames.
- `LazyHStack(alignment:)` with a text baseline traps.
- A `Section` with a footer in a `List` traps (`SwiftUI/ListStyling`).

