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

## Probes left failing

None: all 80 public probes of the area pass.

## Not reproduced

- Declared and trapping: `Animation.description`, `debugDescription`, `customMirror`.
- `CustomAnimation.velocity` of the built-in animations is not used; a spring takes over position and velocity only from a spring.
- The deprecated `animation(_:)` is followed as the memo says under "Not probed"; only its `nil` form is recorded ([Appearance](Appearance.md)).
- Only the values the memo names move; the frame of a modifier over several views, a sibling's reflow, text and symbol colors, shape paths and strokes' widths move at once.
- A scale that is not 1 traps over UIKit content (controls, lists, navigation, drag and search regions) or a shaped tap area.
- A frame modifier inside a moving one animates the sizes it declares and takes its place from the outer one; with a view between the two it keeps the corner its
  layout gives it.
- A persistent spring whose step of 1/300 s would diverge (a short response with heavy or very strong damping, as `spring(duration: 0.2, bounce: -0.9)`) traps.
- There is no virtual clock for the whole process: the run loop waits in real time, and only the animation clock can be held and advanced.

## Beyond the bound of the item

Negative, infinite and NaN durations, delays and speeds; a speed of 0; a `repeatCount` of 0 or below; springs with a stiffness or mass of 0. They trap when the animation is asked
for a value; the memo lists them under "Not probed".

- Review finding open, not verified against the oracle: `Sources/SwiftUI/AnimationDriver.swift`:462: `View.scaleEffect` with a scale other than 1 applied over content under `View.blur(radius:opaque:)`: the pixels of the scaled blurred content.
