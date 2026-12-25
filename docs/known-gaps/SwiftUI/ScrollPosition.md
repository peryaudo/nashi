<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: SwiftUI/ScrollPosition

The behavior this area covers is in [the memo](../../spec/SwiftUI/ScrollPosition.md). `S` stands for
`https://developer.apple.com/documentation/swiftui`.

## Not declared

- The member `scrollTo(y:)` of `ScrollPosition` (S/scrollposition/scrollto(y:)). It is part of this area and is owed: the
  commit check for private app text refused its full name. Its documented behavior is in the memo (D6).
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

## A lazy stack's estimate

The content size of a lazy stack, and every place that depends on it, comes from the stack's estimate
([ScrollContainers](../../spec/SwiftUI/ScrollContainers.md)), which these recordings do not follow: the oracle's content
of 60 rows of 44, 60, 36, 72 and 52 points is 3120 (60 times the mean of the first two) where the target has 3135, and
of 200 such rows 10400 against 10640. Taking the first two rows' mean for every unbuilt row in the content's length
made no failing probe of this area or of ScrollContainers pass. Recordings of the content size and offset of lazy stacks with other first two heights,
read before and after a scroll builds further rows, could settle it. Failing for this:

| Probe | Recorded | Target |
|---|---|---|
| `default_anchor_first_rows_of_lazy_stack` | centered offset 4749, content 10400 | 4869, 10640 |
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

## A lazy stack that changes before what shows

- `rows_inserted_before_visible` and `rows_removed_and_reordered`: the oracle keeps the first visible row of a lazy stack
  in place when rows before it are inserted or removed, moving the offset by 168 for three inserted rows and -156 for
  three removed, whatever their heights. The target keeps the offset. Recordings with rows of one height, and with one,
  three and ten rows inserted or removed, could settle what a row not built counts.
- `rows_appended_to_lazy_stack`: besides the estimate (1570 against 1536 at the bottom), a point position is at offset
  510, its y without the top inset, after rows are appended, where the target keeps 448. An eager stack keeps 448. A
  second point, and a view without a top inset, could settle it.

## Other failing probes

- `compile_target_behaviors` waits for the type `DynamicTypeSize` and its environment value, and `custom_target_calls`
  for `EnvironmentValues.displayScale`, which the target does not declare. The second also records calls of
  `updateTarget` the target does not make: three for one program scroll to a point where the target makes one, and none
  when a horizontal view's content grows where the target makes one.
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
start. On a loaded machine `phase_of_animated_position_write`, `phase_of_animated_binding_write` and
`phase_without_animation_and_plain_action`, which wait 0.35 s, have been seen to miss the `idle` that ends one; they
pass on a quieter one.
