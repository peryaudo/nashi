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

The probe set is open: each of these waits for a recording that settles its rule (the memo, "Not probed"). The values are
`content`/target.

Content size of a lazy stack that has not built all its rows. The target sums the built views and takes the mean of its kind
(row, header, footer) for each one not built, fixed at the first layout. No single rule found gives the recordings.

| Probe | Recorded | Target |
|---|---|---|
| `content_size_growing_rows` | 2613, 3174, 4167, 5823, 3963 as it scrolls | 2625, 3000, 3562.5, 4781.25, then its own; the offset after the third slide is 2722.67, not 2938 |
| `pinned_headers_vertical`, `pinned_footers_vertical`, `pinned_both_vertical`, `unpinned_sections_scroll_away` | 1570 until all is built, then 1470 | 1470 |
| `pinned_headers_horizontal` | 1536 | 1537.8, later 1470 |
| `pinned_footers_horizontal` | 1485 | 1470 |
| `plain_child_is_never_pinned` | 1810 | 1817.05, 1818.53 |
| `scroll_to_inner_element_and_header` | 3241, then 2987 (offsets and frames agree) | 3463.45, then 3218 and 2918 |
| `scroll_to_unbuilt_lazy_row` | 6946 (offset, frames and mounted rows agree) | 6780 |

Default spacing of a text in a named font against a view that is no text, in `VStack` and `LazyVStack` alike
(`vertical_default_spacing`): recorded 6.70 points below a 20 point `BIZUDGothic-Regular` text, target 16.44. The rule
is the text spacing of [Text](Text.md) (question L9 of its memo), which rests on system fonts only.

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

