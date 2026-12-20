<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: UIKit/UIScrollView

What the area leaves out. The memo is `docs/spec/UIKit/UIScrollView.md`. `api-docs/UIKit.json` holds every member the page of
`UIScrollView` (https://developer.apple.com/documentation/uikit/uiscrollview) lists, read on 2026-12-19.

## Declared, not implemented

Outside the goal of the area; each traps through `nashiUnimplemented`. The memo does not specify their behavior beyond what it
cites.

- Dragging: `isScrollEnabled`, `isDirectionalLockEnabled`, `isPagingEnabled`, `scrollsToTop`, `isTracking`, `isDragging`,
  `bouncesHorizontally`, `bouncesVertically`,
  `transfersHorizontalScrollingToParent`, `transfersVerticalScrollingToParent`, `touchesShouldCancel(in:)`,
  `canCancelContentTouches`, `delaysContentTouches`, `keyboardDismissMode`, `allowsKeyboardScrolling`. Bouncing is part of it.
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


## Public probe results

The two target judges each reported 123/186 passing. The following compile probes wait for types
outside this area: `compile_UIScrollView_bottomEdgeEffect`, `compile_UIScrollView_contentLayoutGuide`,
`compile_UIScrollView_directionalPressGestureRecognizer`, `compile_UIScrollView_frameLayoutGuide`,
`compile_UIScrollView_leftEdgeEffect`, `compile_UIScrollView_panGestureRecognizer`,
`compile_UIScrollView_pinchGestureRecognizer`, `compile_UIScrollView_refreshControl`,
`compile_UIScrollView_rightEdgeEffect`, `compile_UIScrollView_topEdgeEffect`,
`compile_UIScrollView_touchesShouldBegin_with_in`, and `compile_protocols_UIScrollView`.

`animated_immediate_window` observes the offset before the simulator's animation finishes,
which differs from the target's immediate completion.

`snapshot_offset` and `snapshot_nested` contain transient indicator subtrees. Additional
oracle geometry is needed to determine indicator layout over the content and viewport domain.
`edge_insets_description` records the imported struct's Swift module name (`__C`) in its
reflection; the target struct is defined in UIKit.

The following probes ended in the geometry recorder on the target. The implementation
cannot determine the value comparison from these runs:

- `adjusted_entry_offset`
- `animated_beyond`, `animated_final`, `animated_immediate_detached`, `animated_interrupt_method`,
  `animated_interrupt_property`, `animated_replace`, `animated_same`
- `bounds_origin`, `bounds_resize`, `bounds_whole`
- `defaults_frame`, `defaults_init`, `frame_resize`
- `inset_offset_empty`, `inset_offset_nonzero`, `inset_offset_zero`, `layer_bounds`, `nonanimated_final`
- `offset_bounds`, `offset_conversion`, `offset_finite_neighbor`, `offset_large_finite`,
  `offset_method_beyond`, `offset_method_empty`, `offset_method_negative`,
  `offset_no_bounce_beyond`, `offset_no_bounce_empty`, `offset_no_bounce_negative`,
  `offset_nonfinite_precondition`, `offset_property_beyond`, `offset_property_empty`,
  `offset_property_negative`
- `size_precision`, `size_shrink`, `size_shrink_layout`, `size_storage`

The second run also reported compiler failures without a source diagnostic for
`ContentInsetAdjustmentBehavior_raw_values`, `IndexDisplayMode_raw_values`,
`IndicatorStyle_raw_values`, `KeyboardDismissMode_raw_values`,
`compile_UIScrollView_IndexDisplayMode_alwaysHidden`, `compile_UIScrollView_IndexDisplayMode_automatic`,
`compile_UIScrollView_IndicatorStyle_black`, `compile_UIScrollView_IndicatorStyle_default`,
`edge_insets_coding`, `edge_insets_description`, and `edge_insets_equality`.
The fixed-layout representations are now explicitly frozen, consistent with their bitwise-copyable value semantics.
