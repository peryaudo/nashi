<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: UIKit/UIScrollView

What the area leaves out. The memo is `docs/spec/UIKit/UIScrollView.md`. `api-docs/UIKit.json` holds every member the page of
`UIScrollView` (https://developer.apple.com/documentation/uikit/uiscrollview) lists, read on 2026-12-19,
and the four members of `UIView` that Nashi's class overrides.

## Declared, not implemented

Outside the goal of the area; each traps through `nashiUnimplemented`. The memo does not specify their behavior beyond what it
cites.

- Archiving: `init(coder:)`, as for `UIView`. The compile probe shows its declaration only.
- Dragging: `isScrollEnabled`, `isDirectionalLockEnabled`, `isPagingEnabled`, `scrollsToTop`, `isTracking`, `isDragging`,
  `bouncesHorizontally`, `bouncesVertically`,
  `transfersHorizontalScrollingToParent`, `transfersVerticalScrollingToParent`, `touchesShouldBegin(_:with:in:)`,
  `directionalPressGestureRecognizer`,
  `canCancelContentTouches`, `delaysContentTouches`, `keyboardDismissMode`, `allowsKeyboardScrolling`. Bouncing is part of it. A finger
  scrolls ([memo](../../spec/UIKit/UIScrollView.md#dragging)) without delay, rubber band or momentum.
- Deceleration: `isDecelerating`, `decelerationRate`.
- Zooming: `zoomScale`, `setZoomScale(_:animated:)`, `zoom(to:animated:)`, `minimumZoomScale`, `maximumZoomScale`,
  `isZooming`, `isZoomBouncing`, `isZoomAnimating`, `bouncesZoom`.
- Indicators: `indicatorStyle`, `showsHorizontalScrollIndicator`, `showsVerticalScrollIndicator`,
  `horizontalScrollIndicatorInsets`, `verticalScrollIndicatorInsets`, `scrollIndicatorInsets`,
  `automaticallyAdjustsScrollIndicatorInsets`, `flashScrollIndicators()`,
  `withScrollIndicatorsShown(forContentOffsetChanges:)`, `indexDisplayMode`.
- Other ways to scroll: `scrollRectToVisible(_:animated:)`, `isScrollAnimating`, `stopScrollingAndZooming()`,
  `contentAlignmentPoint`.
- The delegate: `delegate` traps. `UIScrollViewDelegate` is a name without members, with `membersTranscribed` false under the
  area `UIKit/UIScrollViewDelegate`, which no backlog item owns on 2026-12-19. So `scrollViewDidScroll(_:)` and
  `scrollViewDidEndScrollingAnimation(_:)` do not come.

## Not declared

The target has no declaration of a type in the signature, so the compile probes of these entries fail there.

| Missing type | Members |
|---|---|
| `UILayoutGuide` | `frameLayoutGuide`, `contentLayoutGuide` |
| `UIScrollEdgeEffect` | `topEdgeEffect`, `leftEdgeEffect`, `bottomEdgeEffect`, `rightEdgeEffect` |
| `UIRefreshControl` | `refreshControl` |
| `UIPanGestureRecognizer`, `UIPinchGestureRecognizer` | `panGestureRecognizer`, `pinchGestureRecognizer` |

The conformances that share the compile probe `compile_protocols_UIScrollView` are to protocols that the target does not
declare in full, so that probe fails there too.

## Without a compile probe

- `lookToScrollAxes`: its page gives visionOS only.
- `CLBodyIdentifiable` and `CMBodyIdentifiable`: introduced after the pinned iOS 26.2.
- `NSTouchBarProvider`: not on iOS, as for `UIView`.

## Edge insets

The area has everything the page of `UIEdgeInsets` (https://developer.apple.com/documentation/uikit/uiedgeinsets) lists.
Not declared, because that page does not list them: the members of `NSCoder` that encode and decode insets under a key
(https://developer.apple.com/documentation/foundation/nscoder) and `NSValue`'s `uiEdgeInsetsValue`, which the memo of
`Foundation/NSNumber` names. `NSDirectionalEdgeInsets` is not part of the area.

## The animated change

`setContentOffset(_:animated:)` ends at once on the virtual clock. The offsets between start and end, and the time
the simulator takes, are not reproduced.


## Public probe results

The final target judge reported 334/346 passing. All four override compile probes and all seven opacity probes pass.
The following compile probes wait for types outside this area:
`compile_UIScrollView_bottomEdgeEffect`, `compile_UIScrollView_contentLayoutGuide`,
`compile_UIScrollView_frameLayoutGuide`,
`compile_UIScrollView_leftEdgeEffect`, `compile_UIScrollView_panGestureRecognizer`,
`compile_UIScrollView_pinchGestureRecognizer`, `compile_UIScrollView_refreshControl`,
`compile_UIScrollView_rightEdgeEffect`, `compile_UIScrollView_topEdgeEffect`,
and `compile_protocols_UIScrollView`.

`animated_immediate_window` observes the offset before the simulator's animation finishes.
`animated_interrupt_property` assigns an offset while the simulator is still animating and
records the continued animation's displacement. On the target the animation has already
ended, so the assignment determines the final offset. Both differences follow from the
item's immediate-completion requirement.

The default transparent indicator subtrees are modeled for structural snapshots. Showing
and hiding indicators in response to gestures, flashing, changing their style and explicit
indicator insets remain outside this area's scope.

## `touchesShouldCancel(in:)`

Open, not verified against the oracle. The target answers `!(view is UIControl)`, from the documentation page (D-drag2 of
the [memo](../../spec/UIKit/UIScrollView.md#dragging)); only the compile probe observes the member. A recording would
call it on a detached scroll view with a plain `UIView`, a `UILabel`, a `UIControl`, a `UISwitch`, a `UISlider`, a
`UITextField` and the scroll view itself.

## How far a drag carries the content

The target drags by D-drag4 and D-drag5 of the [memo](../../spec/UIKit/UIScrollView.md#dragging): 10 points and the way up
to the event that reaches them are lost. What is left open is where the simulator's own events fall in a synthesized drag,
which differs between drags of one length (200 points moved a view down by 185.33 and one across by 181.67):

- `Tests/SwipeApp`: the form moves by 290 on the target against 286.33, the view across by 190 against 185.33.
- `Tests/DragDistancesApp`: the recorded distances are under the target's by up to 8.33 points (`across-200`: 181.67
  against 190); the drags of 24 and 40 points differ by 0.67.

A recording of the same drags with every touch event's time and place, at several speeds, could tell where the simulator's
events fall.

Open, not verified against the oracle: the steps `down-200`, `across-200` and `uiscroll-200` of `DragDistancesApp` again at
100 and 400 points a second, from the same start points and with the same rest of half a second before the lift, logging
each touch's time and place, the offset at each change, and the offset at the lift and after settling. The item leaves
other speeds open. The runner and replay use 200 points a second for every `swipe` (`oracle/README.md`), and the app
already uses the item's 24 steps. This recording would need an optional speed in the runner and replay, plus room for six steps here and four for the
sliders ([FormControls](../SwiftUI/FormControls.md#a-dragged-slider-and-the-controls-in-a-forms-rows)).

`UIScrollViewDelegate` declares no callback and `UIScrollView.delegate` traps, so `DragDistancesApp` sets it
on iOS only; the order of `scrollViewWillBeginDragging`, `scrollViewDidScroll`, `scrollViewWillEndDragging` and
`scrollViewDidEndDragging` is in its recording. A swipe action and a move of a list's row
([ListStyling](../../spec/SwiftUI/ListStyling.md)) still begin 10 points away in a straight line; no drag of one is recorded.

- Review finding open, not verified against the oracle: `Sources/UIKit/UIView.swift`:1876: A diagonal drag whose finger is 10 points or more from its start in a straight line but under 10 along each axis: whether a scroll view begins to drag (the target does not).
- Review finding open, not verified against the oracle: `docs/spec/NashiHost/SessionRequests.md`:317: `nashi swipe` without `--duration` moves in ten steps, so content and a slider's thumb lose the whole first step that reaches 10 points (30 of a 300-point swipe); how far iOS carries a drag of that speed.
