<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: SwiftUI/ScrollPosition

The behavior this area covers is in [the memo](../../spec/SwiftUI/ScrollPosition.md). `S` stands for
`https://developer.apple.com/documentation/swiftui`.

## Not declared

- `ScrollTargetBehavior.properties(context:)`, `Properties`, `PropertiesContext`, `ScrollTargetBehaviorProperties`
  (S/scrolltargetbehavior/properties(context:)).
- `AnyScrollTargetBehavior` (S/anyscrolltargetbehavior).
- `EnvironmentValues.scrollDismissesKeyboardMode` (S/environmentvalues/scrolldismisseskeyboardmode).
- The conformance of `PagingScrollTargetBehavior` to Charts' `ChartScrollTargetBehavior`.
- `onScrollVisibilityChange`, `onScrollTargetVisibilityChange`, `scrollDisabled` and the other scroll modifiers listed in
  [ScrollContainers](ScrollContainers.md).

## Not reachable by a probe

- Anything a finger does: drag phases, deceleration, velocity, ids and `isPositionedByUser` during a drag, target behaviors
  at the end of a gesture, and keyboard dismissal by a drag. The target's choices are N1 to N5 of the memo.
- The limit behaviors of `.viewAligned`: a lifted finger carries no velocity, so the nearest view is taken whatever the
  limit.
- A crash or runtime issue logged for several scroll views (S/view/onscrollgeometrychange(for:of:action:)).
- How often the simulator repeats a call of `updateTarget`, which differs between runs, and the calls with a target at the
  content's start that an earlier recording also held (on content growth, on a set offset, and between the two of a
  program scroll), which the target does not make. The `custom_target_calls_for_*` probes record the distinct calls, and
  `custom_target_calls` only the first layout.

## A lazy stack's estimate

The content size of a lazy stack, and every place that depends on it, comes from the stack's estimate
([ScrollContainers](../../spec/SwiftUI/ScrollContainers.md)), which these recordings do not follow, and no rule found
gives all of them. At first layout, on a screen whose 874 points start 62 below the top:

| Row heights, repeating | Rows | Recorded | Target |
|---|---|---|---|
| 44, 60, 36, 72, 52 | 60 and 200 | 3120 and 10400 | 3135 and 10640 |
| 30, 40, 90, 100, 65 | 60 and 200 | 3808 and 12628 | 3900 and more |
| 96, 84, 40, 36, 44 | 60 and 200 | 3875 and 12975 | 5406 and more |

The last two are the built rows' own heights and, for every other row, the mean, rounded up, of those that start above
the bottom inset. The first is 52 for every row, which that reading does not give. Scrolling changes none of them;
`scrollTo(edge: .bottom)` changes them again. Recordings of further row sets at other view heights, with each row's
appearance logged, could settle which rows the mean is taken over. Failing for this:

| Probe | Recorded | Target |
|---|---|---|
| `lazy_content_size_with_short_leading_rows` | content 3808, 3888 after the end is shown | 3900, 3960 |
| `lazy_content_size_with_tall_leading_rows` | content 3875, 3732 after the end is shown | 5406 |
| `lazy_content_size_while_building_short_leading_rows` | content 3808 | 3900 |
| `lazy_content_size_while_building_tall_leading_rows` | content 3875 | 5406 |
| `lazy_rows_inserted_before_with_mixed_heights` | offset 1006 after three rows | 994.333 |
| `lazy_rows_removed_before_with_mixed_heights` | offset 802 after one row | 742 |
| `lazy_point_position_after_appending_rows` | content 1560 at point 430 | 1582 |
| `lazy_point_position_after_inserting_rows_before`, `lazy_y_position_after_inserting_rows_before` | offset 744 before, 910 after | 738, 901 |
| `lazy_point_position_after_removing_rows_before`, `lazy_y_position_after_removing_rows_before` | offset 610 after removing at 690 | 604 |
| `lazy_y_position_after_appending_rows` | offset 744 before rows are appended at 910 | 738 |
| `rows_appended_to_lazy_stack` | offset at the end 1570 | 1536 |
| `rows_inserted_before_visible` (lazy) | 946 and 406 | 901 and 394.333 |
| `rows_removed_and_reordered` (lazy) | 622 and 82 | 604 and 98 |
| `default_anchor_first_rows_of_lazy_stack` | centered offset 4749 | 4869 |
| `default_anchor_growth_of_lazy_stack` | offset at the end 752 | 771 |
| `geometry_action_at_appearance` (lazy) | content 3120 | 3135 |
| `id_binding_value_at_first` (center, lazy) | 843 | 891 |
| `position_initial_value_places_content` (ids, lazy) | 994 and 692 | 1003.667 and 788 |
| `position_set_early_and_with_insertion` (lazy) | 2390 and 1514 | 2347 and 1525 |
| `rows_appended_from_last_row_appearance` | 838 after the first slide | 720 |
| `scroll_to_edges_vertical` (lazy bottom) | 2328 | another end of the estimate |
| `scroll_to_id_not_yet_built` (back) | row at 127.01 | 62 |
| `scroll_to_on_horizontal_view` (ids, lazy) | 1226, 623.333, 1814 | 1191.667, 606, 1792.667 |
| `scroll_to_points_and_coordinates` (lazy end) | 2328 | 2292 |
| `view_aligned_with_program_scroll` (id, lazy) | 246 | 306 |

## A lazy stack's coordinate positions after other changes

- `lazy_x_position_across_row_changes`: after rows are inserted before those showing, a horizontal stack's x position is
  at its x plus the inserted widths (570 for 430), and the cross offset becomes 34 after rows are appended. The target
  takes x itself, as a vertical stack's recordings give for y, and keeps the cross offset.
- `lazy_y_position_across_successive_changes`: after rows are removed following an insertion and an append, the offset
  is y less 156 and less 140 (234 for 390, 820 for 960). The target takes y. Recordings of each removal alone on both
  axes, with rows of one height, could settle both.

## Other failing probes

- `keyboard_focus_while_program_scrolls` (lazy): the oracle's field stays first responder after its row has left the
  view, while its `FocusState` turns false. The target resigns the field with the row.
- `geometry_of_list` (four rows): a `List` whose rows do not fill it keeps an offset set by `setContentOffset`; the
  target's `List` returns it to the top on its next layout ([List](List.md)'s behavior), so the third call is missing.

## On a `List`

`onScrollGeometryChange`, `onScrollPhaseChange` and keyboard dismissal work. `scrollPosition`, `defaultScrollAnchor`
and `scrollTargetBehavior` stop the process.

## Timing

The end of an animated scroll is reported by a timer of the animation's length (0.25 s for
`setContentOffset(_:animated:)`), counted from the layout that moved the content. The content is at its end from the
start. On a loaded machine an animated scroll's `idle` can come after a probe has stopped waiting for it, as
`phase_of_animated_binding_write` and `phase_of_animated_position_write` have shown.

- Review finding open, not verified against the oracle: `Sources/SwiftUI/ScrollPosition.swift`:937: `ScrollPosition.scrollTo(y:)` on content shorter than the scroll view, and on a scroll view that scrolls horizontally only: the offset and the reported position are not recorded.
- Review finding open, not verified against the oracle: `Sources/SwiftUI/ScrollPosition.swift`:598: The phases onScrollPhaseChange reports when a finger comes down on a resting ScrollView and either rests before it drags or lifts without dragging; the target reports no tracking phase.
- Review finding open, not verified against the oracle: `Sources/SwiftUI/ScrollPosition.swift`:959: A vertical ScrollView with a non-bottom defaultScrollAnchor for the alignment role (for example .center), whose short content grows past the viewport: the resulting content offset.
- Review finding open, not verified against the oracle: `Sources/SwiftUI/ScrollContainers.swift`:693: ScrollGeometry (contentInsets, bounds, containerSize) reported by onScrollGeometryChange for a vertical ScrollView with short content and a defaultScrollAnchor for the alignment role.
