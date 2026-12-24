<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: SwiftUI/Animations

The behavior this area covers is in [the memo](../../spec/SwiftUI/Animations.md). The following is not covered. Unless marked "declared", the name has no declaration
on the target; "declared" means it traps when used. Pages under https://developer.apple.com/documentation/swiftui.

## Left out by the item's goal

- `transition(_:)`, `AnyTransition`, insertion and removal of views under animation, and the moment of `onDisappear` after an animated removal (`SwiftUI/Transitions`).
- `withAnimation(_:completionCriteria:_:completion:)`, `Transaction.addAnimationCompletion(criteria:_:)`, `Animation.logicallyComplete(after:)`, `AnimationContext.isLogicallyComplete`.
- `View.animation(_:body:)`, `View.transaction(_:)`, `transaction(value:_:)` and its scoped form, `Binding.animation(_:)`, `Binding.transaction(_:)`, `ViewModifier.animation(_:)`.
  The deprecated `animation(_:)` (declared, implemented at rest) stays with [Appearance](Appearance.md).
- `TransactionKey` and `Transaction.subscript(_:)`; the other properties of `Transaction`: `isContinuous`, `tracksVelocity`, `scrollTargetAnchor`, `dismissBehavior`,
  `scrollPositionUpdatePreservesVelocity`, `scrollContentOffsetAdjustmentBehavior`.
- `Spring` and its members, `Animation.spring(_:blendDuration:)`, `interpolatingSpring(_:initialVelocity:)`; `UnitCurve` and `timingCurve(_:duration:)`.
- `Animation.base`, `velocity` and `shouldMerge` of `Animation`, the `systemOverlay…` animations; `description`, `debugDescription`, `customMirror` (declared).
- `Animatable.animatableData`, `AnimatablePair`, `EmptyAnimatableData`, `AnimatableValues`, `Animatable()`; custom `Animatable` views and shapes are not interpolated.
- `AnimationContext.state` and `environment`, `AnimationStateKey`, `AnimationState.subscript`, `VectorArithmetic.scaled(by:)` and `interpolate`, the conformances of `CGFloat` and `Float`.
- `scaleEffect` with a `CGSize` (`SwiftUI/ViewEffects`), the members of `UnitPoint` beyond the ones declared, `rotationEffect`, `contentTransition`, `matchedGeometryEffect`,
  `geometryGroup()`, `phaseAnimator`, `keyframeAnimator`, `symbolEffect`, `TimelineView`, gestures that drive animations, UIKit's `UIView.animate`.

## Declared and needed by the probes

`CustomAnimation` (`animate`, and the defaults of `velocity` and `shouldMerge`), `Animation.init(_:)`, `Animation.animate(value:time:context:)`, `AnimationContext.withState(_:)`,
`AnimationState.init()`, `VectorArithmetic` with `Double`: the probes read curve values through them, so they are to be implemented, not left trapping.

## Beyond the bound of the item

Negative, infinite and NaN durations, delays and speeds; a speed of 0; a `repeatCount` of 0 or below; springs with a stiffness or mass of 0. They get at most the probes of the
first review round.

## Not verified against the oracle

The memo's U1 to U14, and the observation methods of its "How to observe".
