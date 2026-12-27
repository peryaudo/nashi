<!-- SPDX-License-Identifier: Apache-2.0 -->
# SwiftUI/ScrollPosition

Spec memo for `ScrollPosition`, `scrollPosition(_:anchor:)`, `scrollPosition(id:anchor:)`, `scrollTargetLayout`,
`defaultScrollAnchor`, `onScrollGeometryChange`, `onScrollPhaseChange`, `scrollTargetBehavior` and
`scrollDismissesKeyboard`. `ScrollView`, lazy stacks and `scrollTo` of a reader are in
[ScrollContainers](ScrollContainers.md), dragging in [UIScrollView](../UIKit/UIScrollView.md), "Dragging". What is left out
is in [the gaps file](../../known-gaps/SwiftUI/ScrollPosition.md).

## Sources

Fetched 2026-12-25, one page at a time, in their JSON form under `https://developer.apple.com/tutorials/data/documentation/...`.
S stands for `https://developer.apple.com/documentation/swiftui`.

| Tag | Page |
|---|---|
| [pos] | S/scrollposition and the pages of its initializers, properties and methods |
| [bind] | S/view/scrollposition(_:anchor:) |
| [bindID] | S/view/scrollposition(id:anchor:) |
| [layout] | S/view/scrolltargetlayout(isenabled:) |
| [anchor] [anchorFor] | S/view/defaultscrollanchor(_:), S/view/defaultscrollanchor(_:for:) |
| [role] | S/scrollanchorrole and its three properties |
| [geoChange] | S/view/onscrollgeometrychange(for:of:action:) |
| [geo] | S/scrollgeometry and its members |
| [phaseChange] | S/view/onscrollphasechange(_:) and S/view/onscrollphasechange(_:)-1k12m |
| [phase] [context] | S/scrollphase and its cases, S/scrollphasechangecontext and its properties |
| [behavior] | S/view/scrolltargetbehavior(_:), S/scrolltargetbehavior and its members |
| [paging] [aligned] | S/pagingscrolltargetbehavior, S/viewalignedscrolltargetbehavior with its limit behaviors |
| [target] | S/scrolltarget, S/scrolltargetbehaviorcontext and their members |
| [keyboard] | S/view/scrolldismisseskeyboard(_:), S/scrolldismisseskeyboardmode and its modes |

## Scope

Must match: content offsets and view frames; the values a `ScrollPosition` or an id binding reports and when it is written;
the values and order of the geometry and phase callbacks; where `scrollTo`, a binding write, an anchor and a target behavior
leave the content; a lazy stack that appends rows at its end while scrolled. At most 70 public probes. A probe cannot
touch, so what only a finger does is held by tests that drag through a session. That the content and its texts are drawn
is held by a unit test on the picture of a session; single pixels are bounded by PROMPT.md §7.6.

## Declarations

- `Sources/SwiftUI/ScrollPosition.swift` holds the area. `View` modifiers are listed under `SwiftUI/View` in the api-docs.
- `ScrollPosition.x` and `.y`, and the anchors of `viewAligned`, are iOS 26.
- `ScrollViewProxy`, `ScrollView` and the indicator settings are `SwiftUI/ScrollContainers`'.

## Documented behavior

Position

- D1. A `ScrollPosition` names where a scroll view is: a view's identity, a point, an x or a y, or an edge [pos] [bind].
  It is made from an id, or from an id type (`Never` by default) with nothing, an edge, a point, x, y or both [pos].
- D2. `edge`, `point`, `x`, `y` and `viewID` are set only while the position is configured that way; `viewID` is also set
  once the user has scrolled past a view with an id of the given type. `viewID(type:)` returns it as that type [pos].
- D3. `isPositionedByUser` tells whether the user positioned the view. It can be written; writing true clears an edge or
  point [pos].
- D4. An edge position is kept when the content size changes (a view at the top stays at the top). A point is not kept
  and not updated when the size changes [pos].
- D5. A view identity position is kept visible when the system might scroll it away: data reordered, the scroll view's
  size changed, or first layout with a binding that names another view than the topmost [pos] [bind] [bindID].
- D6. `scrollTo(point:)` and `scrollTo(x:y:)` are clamped to the content. With `scrollTo(x:)` or `(y:)` the other
  coordinate follows from the content insets [pos].
- D7. `scrollTo(id:anchor:)` and a written id scroll to a view in the scroll target layout [pos] [bindID]. With no anchor
  the least scroll is made [pos].

Id binding and target layout

- D8. As the user scrolls, the binding takes the identity of the leading- or top-most view of the target layout; writing
  it scrolls to that view [bind] [bindID]. An anchor changes which view is chosen (`.bottom` prefers the bottom-most) and
  where a view scrolled to is aligned [pos] [bindID].
- D9. `scrollTargetLayout` makes the outermost layout below it a target layout: each of its direct views is a target.
  Layouts nested inside are not. `isEnabled` false turns it off; true is the default [layout].

Default anchor

- D10. `defaultScrollAnchor` sets the part of the content shown first and how size changes are handled: `.bottom` starts
  at the end, `.center` in the middle of a view scrolling on both axes. The user can scroll away [anchor].
- D11. It serves three roles: the initial offset, the adjustment when content or container size changes, and the
  alignment of content smaller than the container [anchorFor] [role]. `defaultScrollAnchor(_:for:)` sets one role; a
  general anchor can be overridden per role by a second modifier [anchorFor]. A nil anchor is allowed [anchor].

Geometry

- D12. `onScrollGeometryChange` computes a value from the `ScrollGeometry` by `of` and runs `action(old, new)` when the
  value changes; `T` is `Equatable` [geoChange].
- D13. With several scroll views below, only the first one calls it and a runtime issue is logged; the same holds for
  `onScrollPhaseChange` [geoChange] [phaseChange].
- D14. `contentOffset` may go past 0 or past the content by the insets or a rubber band; `contentInsets` added to
  `contentSize` is the whole scrollable space; `containerSize` is the overall size of the scroll view; `visibleRect` is
  computed from offset, insets and container size; `bounds`, unlike `visibleRect`, is within the insets [geo].

Phases

- D15. The phases are `idle`, `tracking` (a touch is down, no scroll yet; not all kinds of scroll pass through it),
  `interacting`, `decelerating` (lifted, moving to the target) and `animating` (a programmatic animated scroll).
  `isScrolling` is true for every phase but `idle` [phase].
- D16. The action gets the old and new phase; the second form also a context with the `geometry` at the change and an
  optional `velocity` [phaseChange] [context].

Target behaviors

- D17. A behavior's `updateTarget(_:context:)` changes where a scroll will end. The system calls it when a scroll gesture
  ends, with the target the deceleration would reach, and when the scroll view's size changes [behavior].
- D18. `ScrollTarget` has a `rect` and an optional `anchor`. The context gives `originalTarget` (where the gesture began),
  `velocity`, `contentSize`, `containerSize` (the bounds less the insets), `axes`, and any environment value by key path
  [target].
- D19. `.paging` ends a scroll on a boundary given by the container's size [paging] [behavior].
- D20. `.viewAligned` ends on the geometry of a view of the target layout, by default its top or leading edge; an anchor
  changes that. The limit behavior bounds the views passed per gesture: `automatic` limits in a compact size class along
  the scroll axis and not otherwise; `always`, `alwaysByFew`, `alwaysByOne`, `never` are explicit [aligned].

Keyboard

- D21. `scrollDismissesKeyboard` sets how scrollable content below, `List` and `TextEditor` included, treats the software
  keyboard. `immediately` dismisses it when a scroll drag begins; `interactively` lets the keyboard follow a drag that
  crosses into its area, reversible; `never` does not dismiss. By default a `TextEditor` is interactive and other
  scrollable content dismisses on a scroll [keyboard].

## Drags on the target

No probe drags. What `Tests/DragDistancesApp/recorded-trees.json` records is said; the rest are Nashi's choices on top of the
pages. Unit tests through a session hold them.

- N1. A drag moves the content by the model of [UIScrollView](../UIKit/UIScrollView.md) (10 points to start, stop at the
  ends, no deceleration, no rubber band).
- N2. Phases: a finger that moves at once gives `idle` to `interacting` when the drag begins, and `idle` when it lifts
  (recorded). A finger that comes down and lifts without a drag reports nothing; one that comes down on a scroll view that
  is moving gives `tracking`. With no deceleration, `decelerating` is not reported.
- N3. While dragging, a position or id binding is written when the view it reports changes; `isPositionedByUser` becomes
  true and `edge`, `point`, `x`, `y` become nil. A position is marked so with no target layout too, with no view, once.
  Only the views of a target layout are reported (D8, D9).
- N4. A target behavior is applied when the finger lifts, and the content is put there at once. With no velocity, the
  nearest page or target view is chosen, and a custom behavior gets a zero velocity.
- N5. `immediately` and the default dismiss the keyboard when a drag of the scroll view starts; `never` keeps it.
  `interactively` dismisses when the finger reaches the keyboard's area.

## Probing

- Read offsets and insets from the `UIScrollView` (as in [ScrollContainers](ScrollContainers.md)) and frames with
  `GeometryReader` in global coordinates. Record callbacks as an ordered log with their arguments, mixed with
  `onAppear` and `onChange` entries where order matters.
- Change the position from `onChange` or after the first layout; wait for rest before recording. A binding built with
  `Binding(get:set:)` records each write.
- Use rows of fixed, unequal heights so that neighbouring answers differ by more than a pixel, a screen with safe areas,
  and offsets just either side of a half row.
- The simulator does not repeat a call of `updateTarget` the same number of times in every run (one call in one
  recording and two in another for one height change; oracle observation). Record the distinct calls, not their count.

## Observed

Answers to what the pages leave open, each with the probe that shows it. The simulator contradicts D4 (a point is not
kept when the size changes: an eager stack keeps its offset, but so does an edge, and a lazy stack moves to the point
again), D5 (a view's size or rows changing moved no eager stack), D7 (the anchor of `scrollTo(id:anchor:)` places
nothing) and D8 (a program's change of offset writes no binding).

- A position is equal to another made the same way from the same id type; after any `scrollTo` it equals only its copies
  (`position_equality_pairs`). A program's scroll or `setContentOffset` changes none of its values
  (`position_values_after_scroll_and_offset`). Writing `isPositionedByUser` true clears them; writing false after it
  changes nothing (`position_positioned_by_user_writes`, `position_values_without_view`).
- `point` is measured from below the top inset and clamped; `scrollTo(x:)` leaves the offset's y at zero, not at the
  inset; an edge puts the other axis at its start (`scroll_to_points_and_coordinates`, `scroll_to_on_two_axis_view`,
  `scroll_to_on_horizontal_view`).
- `scrollTo(y:)` (S/scrollposition/scrollto(y:)) measures y from below the top inset, clamps the offset and leaves its x
  at zero, whatever x a point left. The position reports y as given, past either end too, and no edge, point, x or id
  (`scroll_to_y_alone`).
- A scroll to an id uses the modifier's anchor. With none it shows the view's start and then its end, so a view longer
  than the scroll view ends at its end (`scroll_to_id_with_anchors`, `scroll_to_id_without_anchor`,
  `scroll_to_id_longer_than_view`, `scroll_to_id_modifier_anchor_against_call`). Of an element's several views the first
  is meant (`id_binding_implicit_and_several_views`), of duplicates the first (`scroll_to_unreachable_ids`), and a view
  outside the target layout is found too (`scroll_to_unreachable_ids`, `bindings_without_target_layout`).
- On first layout an edge other than top or leading, a point and x or y place the content, over a default anchor; an id
  does so only in a lazy stack, top-aligned without an anchor (`position_initial_value_places_content`,
  `default_anchor_against_bound_position`, `id_binding_value_at_first`).
- A default anchor puts the offset at the anchor's part of the content past the region; with the alignment role it
  holds short content the same way, with a negative offset. A role's anchor wins over a general one in either order,
  an inner general one over an outer one, and nil sets nothing
  (`default_anchor_first_offsets`, `default_anchor_places_short_content_and_single_roles`,
  `default_anchor_general_and_role_order`). Content that grows is followed only from exactly the anchor's place
  (`default_anchor_growth_at_and_near_end`, `default_anchor_growth_per_role`).
- `onScrollGeometryChange` first computes from the geometry with a zero offset (for a `List` all zero) and calls the
  action with that value twice over, then with the value at rest if it differs, after `onAppear`; later it computes once
  per change and calls only for a new value (`geometry_action_at_appearance`, `geometry_run_counts_and_changes`,
  `geometry_of_list`). Only the first scroll view calls (`geometry_with_several_nested_or_no_scroll_views`).
- `bounds` is the offset with the container size, within the insets, and `visibleRect` reaches over the insets: the
  reverse of the whole size. A geometry made from values has both of the container size
  (`geometry_members_full_screen`, `geometry_built_from_values`).
- `onScrollPhaseChange` calls `idle` to `idle` at appearance with a zero offset. A program's scroll reports phases only
  when animated: `animating` with the offset it starts from, then `idle` with the offset it ends at, both with a zero
  velocity (the `phase_*` probes).
- `.paging` and `.viewAligned` move a position's scroll, not `setContentOffset`. On first layout only `.viewAligned`
  moves the content (`paging_with_program_scroll`, `view_aligned_with_program_scroll`,
  `paging_and_aligned_initial_place`). A custom behavior is not called on first layout, for `setContentOffset` or for a
  content change; it is called for a scroll to a point with that target, and, when a vertical view's size changes, with a
  target at the content's start and no anchor (the `custom_target_calls_for_*` probes, which record each distinct call
  once: how often one repeats differs between runs).
- When rows are inserted or removed before the ones showing, a lazy stack keeps those where they were
  (`lazy_rows_inserted_before_with_one_height`, `lazy_rows_removed_before_with_one_height`); an eager stack keeps the
  offset (`rows_inserted_before_visible`). When a lazy stack's rows change, a point, x or y position is taken again as
  the offset itself, without the inset (`lazy_point_position_after_appending_rows`,
  `lazy_y_position_after_appending_rows`, `lazy_y_position_after_inserting_rows_before`); a change of the size estimate
  alone moves nothing (`view_aligned_with_program_scroll`). On the target a `ScrollViewReader`'s scroll asked for in the
  same update wins over keeping the rows, and an anchor the content was at decides alone (Nashi's choices).
- A program's scroll keeps the keyboard in every mode (`keyboard_focus_while_program_scrolls`).
- The modes, the roles and the phases are equal only to themselves (`value_equality_and_phase_descriptions`).

The `pushed_inset_*` probes put a vertical `ScrollView` in a pushed destination with an inline title and a 50-point bottom `safeAreaInset`. With no anchor or with only a bottom `.initialOffset` anchor, three rows start just below the navigation bar and stay there when the content grows to 30 rows. With a bottom `.alignment` anchor, the three rows end at the bottom of the available region. The unused space extends the backing scroll view and its adjusted top inset by the same amount. On growth, the frame and adjusted top inset return to their unextended sizes, and the last row stays at the bottom of the available region. The adjusted bottom inset is unchanged and the vertical indicator insets are zero in all three recordings.

## Not probed

- Everything a finger does: the drag phases, ids reported during a drag, target behaviors at the end of a gesture, the
  keyboard modes and `decelerating`. XCUITest drag recordings that log each callback with offsets would settle them.
