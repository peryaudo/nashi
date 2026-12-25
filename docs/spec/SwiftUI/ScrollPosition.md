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

No probe or recording drags, so these are Nashi's choices on top of the pages; unit tests through a session hold them.

- N1. A drag moves the content by the model of [UIScrollView](../UIKit/UIScrollView.md) (10 points to start, stop at the
  ends, no deceleration, no rubber band).
- N2. Phases: `idle` to `tracking` when a finger comes down on the scroll view, to `interacting` when it starts to scroll,
  to `idle` when it lifts; a finger lifted before scrolling gives `tracking` then `idle`. With no deceleration,
  `decelerating` is not reported.
- N3. While dragging, a position or id binding is written when the view it reports changes; `isPositionedByUser` becomes
  true and `edge`, `point`, `x`, `y` become nil.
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

## Unspecified: confirm with a probe

Initial values and equality

- U1. `edge`, `point`, `x`, `y`, `viewID`, `isPositionedByUser` of each initializer, before any layout and after it, with
  no, a `.top` and a `.bottom` anchor, and when the binding is used with no target layout.
- U2. Equality of two positions built alike, built differently for the same place, and before and after a `scrollTo`.

Writing the position

- U3. Which of the values stay after each `scrollTo` once the scroll is done, after `setContentOffset` moves the view, and
  after `isPositionedByUser` is set true or false.
- U4. Whether `point` (0, 0) means the content's start under the top inset or offset (0, 0); where negative and too large
  points, x alone, y alone and every edge end, on a vertical, a horizontal and a two-axis view, with content shorter than
  the view too.
- U5. `scrollTo(id:)` with nil, `.top`, `.center`, `.bottom` and another anchor; a target longer than the view; an id that
  is missing, duplicated, outside a target layout, or in a lazy stack and not yet built; the anchor of the modifier
  against that of the call.
- U6. A position set from `onAppear`, before the first layout, or in the same step that inserts its row.

Reported ids

- U7. Which view is reported: the first that intersects, the first mostly or wholly visible, or the one nearest the
  anchor; measured against the bounds or the inset region; with spacing gaps at the edge; per anchor.
- U8. Whether and how often the binding is written on first layout, on a program's offset change, and when nothing
  changes; its value without `scrollTargetLayout`, with a plain `ForEach` in a `VStack`, with several views per element,
  with a header or footer, and for an id of another type than the position's.
- U9. The id binding's anchor of nil against `.top`; the value and offset when nil is written.

Stability and growth

- U10. Offset and reported values after rows are appended at the end, inserted before the visible ones, removed or
  reordered, for edge `.bottom`, edge `.top`, a point, an id, and no position; in a lazy stack that appends from the last
  row's `onAppear`, with the order of callbacks.
- U11. The same after the view's size changes.

Default anchor

- U12. Initial offset for `.top`, `.center`, `.bottom`, `.trailing`, a fractional point and nil, on lazy and eager stacks,
  with insets; the rows a lazy stack builds first.
- U13. Where short content sits under each anchor, and under `.alignment` alone.
- U14. Offset after content grows while at the end, away from it, and near it (how near counts), per anchor and role.
- U15. Which anchor wins between a general and a role one in either order, between two general ones, and between
  `defaultScrollAnchor` and a bound position that names a place; nil for a role.

Geometry

- U16. Whether the action runs on appearance, with which old and new values, and its order to `onAppear`.
- U17. Every member's value under safe areas and `padding`, at rest, scrolled and with content shorter than the view,
  including `bounds` against `visibleRect`.
- U18. How many times `of` and the action run for one change of offset, content size and view size; a value that stays
  equal; two modifiers on one view; which of two scroll views is first, and nested ones; a `List`; none below.

Phases

- U19. Whether the action runs at appearance; the phases, their order, the context geometry and velocity for a `scrollTo`
  with and without `withAnimation`, `setContentOffset(_:animated:)` both ways, a binding write and a reader's `scrollTo`.
- U20. `isScrolling`, `description` and `debugDescription` of each phase and the description of a geometry.

Target behaviors

- U21. Whether a custom `updateTarget` is called, with which target and context values, on first layout, on a size
  change, and on a program's scroll; whether `.paging` or `.viewAligned` move a position that a program sets between two
  boundaries, or the initial one.

Keyboard

- U22. Whether a focused field keeps its focus and keyboard when the program scrolls, per mode, and when the field leaves
  the view.
- U23. Whether two `ScrollDismissesKeyboardMode` values or two `ScrollAnchorRole` values compare equal, pair by pair.

## Not probed

- Everything a finger does: the drag phases, ids reported during a drag, target behaviors at the end of a gesture, the
  keyboard modes and `decelerating`. XCUITest drag recordings that log each callback with offsets would settle them.
