<!-- SPDX-License-Identifier: Apache-2.0 -->
# SwiftUI/Animations

Spec memo for animations on the virtual clock of the target: `withAnimation`, `animation(_:value:)`, `Animation` with its curves,
springs and modifiers, `Transaction`, `withTransaction`, and the values that opacity, offset, scale, frame and color take while a
change is under way. What the earlier area [Appearance](Appearance.md) specifies of animations (D16 to D24 there) stays valid; its
probes compare only the state at rest. What is left out is in [the gaps file](../../known-gaps/SwiftUI/Animations.md).

No oracle run has been made for this area. Nothing below is an observation unless it names a probe of another area.

## Sources

Read 2026-12-23, at most one page per second. `S` stands for `https://developer.apple.com/documentation/swiftui`,
`A` for `S/animation`, `Q` for `https://developer.apple.com/documentation/quartzcore`.

| Tag | Page |
|---|---|
| [Animation] | A |
| [default] [linear] [linear.d] | A/default, A/linear, A/linear(duration:) |
| [easeIn] [easeOut] [easeInOut] | A/easein, A/easeout, A/easeinout, and each with `(duration:)` |
| [curve4] | A/timingcurve(_:_:_:_:duration:) |
| [delay] [speed] [count] [forever] | A/delay(_:), A/speed(_:), A/repeatcount(_:autoreverses:), A/repeatforever(autoreverses:) |
| [spring] [spring.r] [spring.d] | A/spring, A/spring(response:dampingfraction:blendduration:), A/spring(duration:bounce:blendduration:) |
| [inter] [inter.r] [inter.d] | A/interactivespring, and with `(response:dampingfraction:blendduration:)`, `(duration:extrabounce:blendduration:)` |
| [interp] [interp.d] [interp.m] | A/interpolatingspring, and with `(duration:bounce:initialvelocity:)`, `(mass:stiffness:damping:initialvelocity:)` |
| [bouncy] [smooth] [snappy] | A/bouncy, A/smooth, A/snappy, and each with `(duration:extrabounce:)` |
| [Spring] [settling] | S/spring, S/spring/settlingduration |
| [uc.in] [uc.out] [uc.io] | S/unitcurve/easein, easeout, easeinout |
| [CA.in] [CA.out] [CA.io] | Q/camediatimingfunctionname/easein, easeout, easeineaseout |
| [with] [animv] [wt] [wtk] | S/withanimation(_:_:), S/view/animation(_:value:), S/withtransaction(_:_:), S/withtransaction(_:_:_:) |
| [Tx] [Tx.init] [Tx.anim] [Tx.dis] | S/transaction, S/transaction/init(animation:), S/transaction/animation, S/transaction/disablesanimations |
| [custom] [animate] [velocity] [merge] | S/customanimation, its animate(value:time:context:), velocity(value:time:context:), shouldmerge(previous:value:time:context:) |
| [a.animate] [a.init] | A/animate(value:time:context:), A/init(_:) |
| [context] [withState] [state] | S/animationcontext, S/animationcontext/withstate(_:), S/animationstate |
| [vector] | S/vectorarithmetic; https://developer.apple.com/documentation/swift/double lists the conformance of `Double` |
| [scale] [scalexy] | S/view/scaleeffect(_:anchor:)-pmi7, S/view/scaleeffect(x:y:anchor:) |
| [W10156] [W10158] | https://developer.apple.com/videos/play/wwdc2023/10156/, https://developer.apple.com/videos/play/wwdc2023/10158/ |

## Documented behavior

### Transactions

- D1. `withAnimation` sets its animation as the `animation` of the thread's current transaction [with]. The talk calls it a thin layer over `withTransaction` [W10156].
- D2. `withTransaction(_:_:)` makes the given transaction current for the closure and returns the closure's result [wt]. The key path form sets one property of the
  transaction to the value for the closure and returns the result [wtk]. Both rethrow.
- D3. A transaction carries values for one update and is discarded at its end; a value not set for an update has its default [W10156].
- D4. `Transaction.init(animation:)` makes a transaction with that animation [Tx.init]; `animation` is the animation of the current state change, if any [Tx.anim].
- D5. `disablesAnimations` says that views should not animate. It is true in the first phase of a two-part transition update, to keep `animation(_:)` from putting new
  animations into the transaction [Tx.dis].

### `animation(_:value:)`

- D6. It applies the animation to the view when `value`, which is `Equatable`, changes; with `nil` the view does not animate [animv].
- D7. It writes the animation into the transaction only if the value has changed, and so affects the views below it in that update [W10156].

### What is interpolated

- D8. An animatable attribute keeps the new value as its model value and computes a presentation value from the old one over time. Built-in effects need no code of the app;
  a view that conforms to `Animatable` has its `body` run for every frame. `scaleEffect` animates scale and anchor [W10156].
- D9. An animation works on the difference between the old and the new value. Two animations of one value that do not merge run side by side and their results add;
  `shouldMerge` of a custom animation is false by default, and springs answer true and carry the velocity over [W10156] [merge] [spring].

### Curves and durations

- D10. `linear` moves at constant speed; `easeIn` starts slowly, `easeOut` ends slowly, `easeInOut` does both. Without a duration each lasts 0.35 s [linear] [easeIn] [easeOut] [easeInOut].
  With `(duration:)` it lasts that many seconds.
- D11. `timingCurve(p1x, p1y, p2x, p2y, duration:)` follows the cubic Bezier curve from (0, 0) to (1, 1) with these two control points; the duration is 0.35 s by default [curve4].
- D12. The pages of the named `Animation` curves give no control points. The pages of `UnitCurve` and of Core Animation's named timing functions agree on:
  ease in (0.42, 0) (1, 1); ease out (0, 0) (0.58, 1); ease in and out (0.42, 0) (0.58, 1) [uc.in] [uc.out] [uc.io] [CA.in] [CA.out] [CA.io]. That `Animation`'s curves
  are these is an inference (U1).

### Modifiers of an animation

- D13. `delay(d)` starts the animation d seconds later [delay].
- D14. `speed(s)` changes the duration by the factor s: with 2.0 a 1 s animation takes 0.5 s, with 0.25 it takes 4 s [speed].
- D15. `repeatCount(n, autoreverses:)` plays the animation n times; with autoreverses (the default) every second play runs backwards, and a reverse play counts.
  With n = 1 it plays once forward; with n = 2 it goes forward and back. Without autoreverses every play starts at the beginning [count].
- D16. `repeatForever(autoreverses:)` (default true) repeats as long as the view and its identity last [forever].

### Springs

- D17. A spring's parameters are `duration` (a perceived duration, about the settling time, for very bouncy springs the period) and `bounce`, from -1 to 1:
  0 is critically damped, positive overshoots, 1 is undamped, negative is overdamped [spring.d] [W10158].
- D18. For `bounce` >= 0 the physical spring is: mass 1, stiffness (2 pi / duration)^2, damping (1 - bounce) * 4 pi / duration [W10158]. The page of [Spring] gives an example
  that agrees: duration 0.5 and bounce 0.3 answer (1.0, 157.9, 17.6). The talk's formula for negative bounce could not be read reliably from the page (U5).
- D19. The defaults and presets:

  | Animation | Parameters | Source |
  |---|---|---|
  | `default` (iOS 17) | response 0.55, damping fraction 1, blend 0; equal only to itself | [default] |
  | `spring(response:dampingFraction:blendDuration:)` | 0.5, 0.825, 0 | [spring.r] |
  | `spring(duration:bounce:blendDuration:)` | 0.5, 0, 0 | [spring.d] |
  | `interactiveSpring(response:dampingFraction:blendDuration:)` | 0.15, 0.86, 0.25 | [inter.r] |
  | `interactiveSpring(duration:extraBounce:blendDuration:)` | 0.15, 0, 0.25 | [inter.d] |
  | `interpolatingSpring(duration:bounce:initialVelocity:)` | 0.5, 0, 0 | [interp.d] |
  | `interpolatingSpring(mass:stiffness:damping:initialVelocity:)` | mass 1, velocity 0; stiffness and damping given | [interp.m] |
  | `smooth(duration:extraBounce:)` | 0.5, bounce 0 + extra | [smooth] |
  | `snappy(duration:extraBounce:)` | 0.5, bounce 0.15 + extra | [snappy] |
  | `bouncy(duration:extraBounce:)` | 0.5, bounce 0.3 + extra | [bouncy] |

  The properties `spring`, `interactiveSpring` and `interpolatingSpring` use "the default values" [spring] [inter] [interp] (U6).
- D20. An interpolating spring is a damped spring whose values run from 0 toward 1 and interpolate between the old and new value; overlapping ones add [interp]. `initialVelocity` is in
  units of the whole change [interp.d] [interp.m]. A persistent spring (`spring`, `interactiveSpring`) is replaced by its successor on the same property and keeps the velocity [spring].
- D21. The duration of a spring is not the moment at which it ends; settling may take much longer [W10158]. `Spring.settlingDuration` uses a target of 1, no velocity and
  epsilon 0.001 [settling]; no page says this decides when an `Animation` ends (U7).

### Evaluating an animation

- D22. `Animation.animate(value:time:context:)` returns the value of the animation `time` seconds after its start on the way to `value`, or nil when it has finished [a.animate] [animate].
- D23. `Animation(custom)` wraps a `CustomAnimation` [a.init]; the system calls its `animate` with the elapsed time, and nil ends the animation [custom] [animate].
  `velocity` returns nil and `shouldMerge` false by default [velocity] [merge].
- D24. No documented initializer makes an `AnimationContext`. `withState(_:)` makes from a context another one with the given state, possibly of another vector type [context] [withState].

## Unspecified: confirm with a probe

Each states open answers that a probe can tell apart. D is the duration; "value" is the fraction of the change, `animate(value: 1.0, ...)`.

- U1. Values of `easeIn`, `easeOut`, `easeInOut` (with and without duration) and of `timingCurve` with the control points of D12, at 0, 0.25, 0.5, 0.75, 1 D: equal
  within tolerance, or not. Also `linear` at those times.
- U2. What `animate` returns at exactly D and just after it: the target value then nil, or nil already at D. And below time 0.
- U3. `delay(d)`: value before d (0, or nil), and at d + 0.5 D. `speed(2)` and `speed(0.5)`: value at half of the new duration.
  Order of composition: `delay(d).speed(2)` against `speed(2).delay(d)` at times that separate a delay of d from d / 2.
- U4. `repeatCount(2)`, `repeatCount(3)` and `repeatCount(2, autoreverses: false)` of `linear`: values at 0.25 D, 1.25 D, 1.75 D, and after the last play (nil, and the model value:
  whether a reversed last play ends by jumping to the new value). `repeatForever` at 10.25 D and 11.25 D, with and without autoreverses.
- U5. Springs with negative bounce: values of `spring(duration: 0.5, bounce: -0.5)` at 0.25, 0.5, 1 s.
- U6. Spring values at 0.25, 0.5, 0.75, 1 of the duration or response, for `spring(response:dampingFraction:)`, `spring(duration:bounce:)` with bounce 0 and 0.3, `smooth`,
  `snappy`, `bouncy`, `default`, `interpolatingSpring(mass:stiffness:damping:)` with a velocity, and each no-argument property. Candidates: the damped oscillator with the
  parameters of D18 and, for response and damping fraction, stiffness (2 pi / response)^2 and damping 4 pi fraction / response (an inference). Which of the two
  forms a call `spring()` or `interactiveSpring()` without arguments gets (compare with `==`).
- U7. The first time at which `animate` returns nil, for `linear`, `default`, `bouncy` and an interpolating spring: D, a settling time, or another. The last value before it.
- U8. `timingCurve` with a y control point outside 0...1: whether values leave 0...1.
- U9. Equality: two equal calls of each curve and spring compare equal or not; `easeInOut` against `easeInOut(duration: 0.35)`; `smooth` against `spring(duration: 0.5, bounce: 0)`.
- U10. Under `withAnimation`, a change of opacity, offset, scale, frame width and color: whether each is animated, and the presented state at frozen times (see below).
- U11. Which animation applies: `animation(a, value:)` against `withAnimation(b)` in the same change; `animation(nil, value:)` inside `withAnimation`; a change
  of another state while `value` stays the same; two `animation(_:value:)` on one view (inner or outer wins); the modifier above a subtree.
- U12. `Transaction()`: `animation` nil and `disablesAnimations` false, or not. With `disablesAnimations` true, set on the transaction or by the key path:
  whether an `animation(_:value:)` still applies, and whether the animation of the transaction itself (`withTransaction(\.animation, ...)` or an outer `withAnimation`)
  still does.
- U13. Nesting: `withAnimation` inside `withTransaction` and the reverse; `withAnimation(nil)` inside `withAnimation(a)` before and after a write (Appearance records
  `with_animation_nested`, not explained). Which animation a write after the closure gets.
- U14. A second change while the first is under way: the presented value right after it (no jump, or a jump), and at later frozen times, for `linear` (adding) and `spring` (merging).

## How to observe

The oracle runs in real time and a probe has no way to move the framework's clock. Do not record anything by the moment at which it is read.

1. **Curve values.** Trigger one animation in a mounted window with `withAnimation(Animation(Sampler(...)))`, where `Sampler` is a `CustomAnimation` of the probe. In its
   `animate`, on the first call, call `base.animate(value: 1.0, time: t, context: &c)` for each wanted t, with a fresh
   `var c = context.withState(AnimationState<Double>())` for each, store the results (nil is an answer) in a lock-protected box, and return nil. Turn the run loop until the box is filled,
   with a bound, and record the box. This gives the numbers of D10 to D21 without any dependence on timing. Whether SwiftUI calls `animate` of a custom animation for each built-in effect
   in a hosted window is not verified.
2. **Presented state at a fraction.** `Freeze(base, t)`: `animate` computes `f` as in 1 (nil counts as 1) and returns a copy of `value` after `scale(by: f)`, forever. The view then
   stays at time t; turn the run loop for a few tenths of a second and sample. Use `r.samples` for opacity and color (flat fills of a few hundred points), and for offset, scale and
   frame also pixels at points that tell the positions apart. A `GeometryReader` may see only the final geometry; record it beside the pixels, not instead of them. Whether
   `CALayer.render(in:)` shows the presented state on the oracle is not verified; `drawHierarchy` is the other way.
3. **At rest.** Run real animations of 0.2 to 0.4 s and wait 0.6 to 0.9 s (ProbeKit allows at most 1 s), then record frames and pixels. Do not record counts of closures that run per frame.
4. Give `Sampler` and `Freeze` a plain id, so that their `Hashable` conformance is defined.

A probe uses only what the target declares: `CustomAnimation`, `AnimationContext.withState`, `AnimationState.init`, `VectorArithmetic.scale(by:)` and the conformance of `Double` exist
for these methods. `scaled(by:)` and `interpolate` are not declared.

Stay within 80 public probes: put the times of one curve into one probe, and several curves of one family into one probe.

On the target, time is that of the virtual clock: `animate` gets the virtual time elapsed, and a run that waits advances the clock until the animation has ended (PROMPT.md, "Determinism").
The points between start and end on the target are also a matter for unit tests.

## Compile probes

The entries of this area name these, one per group: `compile_animation_curves`, `compile_animation_springs`, `compile_animation_modifiers` (also `animation(_:value:)`),
`compile_transaction` (the four members and both `withTransaction`), `compile_custom_animation` (with the context, state and vector types),
`compile_scale_effect` (`scaleEffect` and `UnitPoint`).

## Declarations

- `Animation`, `Transaction` and `withAnimation` moved from `SwiftUI.swift` into `Sources/SwiftUI/Animations.swift` with their existing behavior; everything new traps.
- The `duration:` forms of `spring` and `interactiveSpring` are `@_disfavoredOverload`, since a call without arguments would be ambiguous; this is a choice (U6).
- `scaleEffect(_:anchor:)` with a `CGFloat`, `scaleEffect(x:y:anchor:)` and `UnitPoint` are declared because the goal names scale. Their entries are those of the unlanded item
  `SwiftUI/ViewEffects`, which declares the same; whichever lands second keeps one declaration and one entry.
