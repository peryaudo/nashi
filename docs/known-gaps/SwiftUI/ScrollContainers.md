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

Recordings that could settle it: the content size and built views after each row is built one at a time, with one, two
and three sections of equal rows.

## Choices no recording holds

- A drag, its distance, deceleration and rubber band are those of the `UIScrollView` model. The indicator is drawn
  visible after a finger has scrolled and until the program scrolls; iOS fades it away after a moment.
- A tap reaches only what the scroll view shows, and a pinned view before what it covers.
- A lazy stack looks through the framework's own modifiers to the collection under them. A `ForEach` or `Group` under a
  custom `ViewModifier`, `id(_:)`, `tag(_:)`, `focused(_:equals:)` or a navigation modifier is one row, built at once;
  so is a view in `AnyView` inside a custom view's body.
- A `NavigationStack` screen takes no touches itself, so its scroll views are hit-tested from the hosting view. A `List`
  in one is not reached this way (`SwiftUI/List`).
- A form's controls in a scroll view that does not fill the screen are not cut at its bounds.
- A `scrollTo` of a `List` moves once the list has laid out, by the rows' frames.
- `LazyHStack(alignment:)` with a text baseline traps.
- Review finding open, not verified against the oracle: `Sources/SwiftUI/ScrollContainers.swift`:725: A `ForEach` or `Group` under `badge(_:)`, `onPreferenceChange(_:perform:)`, `refreshable(action:)` or `listStyle(_:)` inside `LazyVStack` or `LazyHStack`: it is taken as one row, built at once without the stack's spacing and alignment.
- Review finding open, not verified against the oracle: `Sources/SwiftUI/ScrollContainers.swift`:725: A `ForEach` or `Group` under `transition(_:)` or `sheet(isPresented:onDismiss:content:)` inside `LazyVStack` or `LazyHStack`: it is taken as one row, built at once without the stack's spacing and alignment.
- Review finding open, not verified against the oracle: `Sources/SwiftUI/ScrollContainers.swift`:1317: The default spacing in a `VStack` beside a `LazyVStack` whose first or last view is an `Image(systemName:)`: the target's lazy stack does not pass that view's zero-spacing edge on to the outer stack.
