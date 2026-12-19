<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: UIKit/UIScrollView

What the area leaves out. The memo is `docs/spec/UIKit/UIScrollView.md`. `api-docs/UIKit.json` holds every member the page of
`UIScrollView` (https://developer.apple.com/documentation/uikit/uiscrollview) lists, read on 2026-12-19.

## Declared, not implemented

Outside the goal of the area; each traps through `nashiUnimplemented`. The memo does not specify their behavior beyond what it
cites.

- Dragging: `isScrollEnabled`, `isDirectionalLockEnabled`, `isPagingEnabled`, `scrollsToTop`, `isTracking`, `isDragging`,
  `bounces`, `bouncesHorizontally`, `bouncesVertically`, `alwaysBounceVertical`, `alwaysBounceHorizontal`,
  `transfersHorizontalScrollingToParent`, `transfersVerticalScrollingToParent`, `touchesShouldCancel(in:)`,
  `canCancelContentTouches`, `delaysContentTouches`, `keyboardDismissMode`, `allowsKeyboardScrolling`. Bouncing is part of it.
- Deceleration: `isDecelerating`, `decelerationRate`, `DecelerationRate`.
- Zooming: `zoomScale`, `setZoomScale(_:animated:)`, `zoom(to:animated:)`, `minimumZoomScale`, `maximumZoomScale`,
  `isZooming`, `isZoomBouncing`, `isZoomAnimating`, `bouncesZoom`.
- Indicators: `indicatorStyle`, `IndicatorStyle`, `showsHorizontalScrollIndicator`, `showsVerticalScrollIndicator`,
  `horizontalScrollIndicatorInsets`, `verticalScrollIndicatorInsets`, `scrollIndicatorInsets`,
  `automaticallyAdjustsScrollIndicatorInsets`, `flashScrollIndicators()`,
  `withScrollIndicatorsShown(forContentOffsetChanges:)`, `indexDisplayMode`, `IndexDisplayMode`.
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
| `UITouch`, `UIEvent` | `touchesShouldBegin(_:with:in:)` |
| the gesture recognizers | `panGestureRecognizer`, `pinchGestureRecognizer`, `directionalPressGestureRecognizer` |

The conformances that share the compile probe `compile_protocols_UIScrollView` are to protocols that the target does not
declare in full, so that probe fails there too.

## Without a compile probe

- `lookToScrollAxes`: its page gives visionOS only.
- `CLBodyIdentifiable` and `CMBodyIdentifiable`: introduced after the pinned iOS 26.2.
- `NSTouchBarProvider`: not on iOS, as for `UIView`.

## Edge insets

The page of `UIEdgeInsets` also links three members of other types, none of which is entered here:
`CGRect.inset(by:)` (https://developer.apple.com/documentation/corefoundation/cgrect/inset(by:)) and the two conversions
of `NSCoder` to and from a string. `NSDirectionalEdgeInsets` is not part of the area.

## The animated change

`setContentOffset(_:animated:)` ends at once on the virtual clock. The offsets between start and end, and the time
the simulator takes, are not reproduced.
