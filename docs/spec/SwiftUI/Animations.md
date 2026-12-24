<!-- SPDX-License-Identifier: Apache-2.0 -->
# SwiftUI/Animations

Spec memo for animations on the virtual clock of the target: `withAnimation`, `animation(_:value:)`, `Animation` with its curves,
springs and modifiers, `Transaction`, `withTransaction`, and the values that opacity, offset, scale, frame and color take while a
change is under way. What the earlier area [Appearance](Appearance.md) specifies of animations (D16 to D24 there) stays valid; its
probes compare only the state at rest. What is left out is in [the gaps file](../../known-gaps/SwiftUI/Animations.md).

The oracle has answered the area's probes. What it recorded is under [Observed](#observed); a probe is named there as `SwiftUI/Animations/<name>`.
A statement elsewhere that names no probe is documentation or an inference.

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
  | `default` (iOS 17) | response 0.55, damping fraction 1, blend 0; equal only to itself. The simulator contradicts the response: see U6 below | [default] |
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

## Observed

The questions the documentation left open (U1 to U14), and what the simulator answers. "Value" is `animate(value: 1.0, time:context:)`; D is the duration.

- U1. `easeIn`, `easeOut`, `easeInOut` are the cubic Bezier curves with the control points of D12, and `linear` moves evenly (`curve_ease_in`, `curve_ease_out`,
  `curve_ease_in_out`, `curve_linear`, `curve_timing_named`, `curve_timing_free`).
- U2. A curve returns the target at D and nil after it, 0 before time 0, and nil at every time when D is 0 (`curve_boundaries`).
- U3. `delay(d)` hands the animation `max(0, t - d)`; `speed(s)` hands it `t * s`. The modifier written last acts on the time first, so `delay(d).speed(s)` delays by d / s
  (`modifier_delay`, `modifier_delay_speed_order`, `modifier_speed`, `custom_time_passthrough`).
- U4. A repetition counts its plays in the context: when a play has ended and more are left, the next one starts at the time at which that is seen and the call returns the
  end of the play that ended. So a context without state answers 1 for any time after the first play. After the last play the value is nil (`modifier_repeat_reversing`,
  `modifier_repeat_restarting`, `modifier_repeat_forever`, `modifier_repeat_of_delay`, `custom_time_repeated`).
- U5. A negative bounce b is the damping fraction 1 / (1 + b) (`spring_duration_bounce`).
- U6. The simulator contradicts D19: `default` moves as `spring(duration: 0.5, bounce: 0)`, not with response 0.55, though it is not equal to
  `spring(response: 0.55, dampingFraction: 1)` (`spring_unargumented`, `equality_springs`). `spring`, `spring()`, `interactiveSpring` and `interactiveSpring()` are the
  duration forms (`equality_springs`); `interactiveSpring(duration:extraBounce:)` has the bounce 0.15 + extraBounce (`spring_interactive_forms`), and
  `interpolatingSpring` is `interpolatingSpring(duration: 0.5, bounce: 0)` (`equality_springs`). The blend duration does not change the value (`spring_response_damping`).
- U7. See "Springs on the target" (`ending_times`).
- U8. Control points outside 0...1 in y give values outside 0...1 (`curve_timing_outside_unit`).
- U9. Equal calls are equal; `easeIn` equals `timingCurve(0.42, 0, 1, 1)` and each curve without a duration equals the one of 0.35 s; `smooth`, `snappy` and `bouncy`
  equal the springs of D19; `delay(0)` and `speed(1)` differ from the plain animation; the order of modifiers matters (`equality_curves`, `equality_springs`,
  `equality_modifiers`, `custom_identity`). `linear` equals `timingCurve(0, 0, 1, 1)`, and `spring(response: 0.5, dampingFraction: 1)` equals
  `spring(duration: 0.5, bounce: 0)` (`equality_curves`, `equality_springs`).
- U10. Opacity, offset, `scaleEffect` with its anchor, the frame and the color of a color view and of a filled shape are animated (`presented_*`). A geometry reader sees
  the new size from the start (`presented_frame`). Colors move through the Oklab space: the recorded colors at a quarter, half and three quarters are those of an even
  step in it (`presented_fill_color`, `presented_view_color`), which names no Apple rule.
- U11. `animation(_:value:)` wins over `withAnimation` when its value changed, with `nil` too; it does nothing when its value did not change; of two on one view the inner
  wins; it reaches the views below it and none of the effects applied to it afterwards (`applies_*`).
- U12. `Transaction()` has no animation and does not disable animations. `disablesAnimations` stops `animation(_:value:)` and not the transaction's own animation
  (`transaction_properties`, `applies_disables_*`).
- U13. The innermost `withAnimation` or `withTransaction` around a write decides; each write keeps its own, so one made before a closure, or in an outer closure before a
  nested one, is not moved by it, and neither is one made after a closure has returned (`applies_transaction_inside_with`, `applies_with_inside_transaction`,
  `held_write_outside_closure`, `held_nil_nested_after_write`).
- U14. An animation that does not merge leaves the earlier ones running: each in turn is asked for the change from where the ones before it have got to the sum of all
  changes up to its own. One that merges takes the last one's place and is asked for that whole sum, from where the change began. A change without animation moves the
  end and leaves what is under way (`retarget_further`, `retarget_merging`, `retarget_plain_write`). A spring that follows a delayed or slowed spring or a delayed
  curve comes to rest at the last target (`retarget_held_springs`); by this rule an added animation does so too, so that probe does not tell whether they merge.

## Springs on the target

Both rules below are fitted to the recorded values and agree with all of them (`spring_*`, `ending_times`, `ending_times_parameters`); no source states them.

- A persistent spring (`default`, `spring`, `interactiveSpring`, `smooth`, `snappy`, `bouncy`) is integrated in steps of 1/300 s while the step ends before the time
  asked (velocity first, then position). A gap of more than one second since the context's last call, or since the start with a fresh context,
  counts as one sixtieth of a second: the spring moves by that and the lag it had behind the last time asked, for a context kept over a gap (`gapShared`) as for a
  fresh one just past a second (`edgeFresh`, both of `spring_response_damping`). It answers nil at a time when the squared magnitudes of its velocity and acceleration
  are both at most 0.06 squared and its distance from the value is at most a hundredth of the value's magnitude; a later time may answer a value again. So on the way
  to 1000 no call answers nil: within a second the spring does not bring the acceleration that low, and later fresh calls find it barely started. A spring that follows it on the same value goes on from its position
  and velocity. A fresh spring to the value zero is at rest at once
  (`zeroValues` of `ending_times_parameters`). One whose value becomes zero while it moves, as after a change there and back, has a floor of 1e-6 for the distance,
  which nothing records.
- An interpolating spring is the closed form of the damped oscillator, critical where the damping is above critical, with `initialVelocity` in changes per second. It
  answers nil from the settling duration of the equal `CASpringAnimation` on ([AnimationObjects](../QuartzCore/AnimationObjects.md), "Settling").

## The animations of a mounted view

- A value of a view (opacity, offset, scale with anchor, the frame modifier's rect without the offsets around it, a color) keeps the new value and runs the animations
  toward it (U14).
- Each change is drawn with its own transaction. Writes are grouped by the transaction they are made in, and the next draws take one group each, in order; while a group is
  drawn, the states written by later groups hold their earlier values, and they are restored before any action runs. No write draws, so no body or action runs inside a
  write. A change that is not of a state (an `@Observable` property) cannot be put back: it is drawn first, unless its group writes a state an earlier one wrote. This is
  the target's own means. A write after a closure is therefore not animated (`held_write_outside_closure`, `held_nil_nested_after_write`).
- The `@Observable` properties that any view's body reads are followed, not only those of a view with a mounted property, so that such a write reaches its view.
- Time is the number of frames since the animation began, at 60 a second, read from one count for all view trees (PROMPT.md, "Determinism"). A `Timer` of the main run
  loop advances it while something moves, by as many frames as its schedule has passed, so a late timer does not slow an animation. A host or test can hold the count and
  advance it (`_NashiHoldAnimationClock`, `_NashiAdvanceAnimationClock`); then nothing moves by itself. The target has no virtual clock for the whole process yet: its
  run loop waits in real time, so a probe's wait is a real one.
- A value that would not be finite on the way is shown as the new value. The content of a moving frame is laid out in the size shown, so that it follows a frame that grows
  from or shrinks to 0 ("Below zero" for sizes and scales past 0).

## Below zero

An animation that passes its target may present a size or a scale below 0 (`presented_overshoot_fraction`, an L shape scaled from 1 to 0 and frames shrinking to 0, held
at 1.5 and 2 times the change).

- A negative scale mirrors the content about the anchor.
- A frame's presented origin goes on past the target's, while its size is the magnitude of the presented one: the frame extends right and down from that origin. Content
  that fills the frame has that size, and content aligned at the top leading corner is at the origin. A `GeometryReader` reads the final size.

## Frames inside frames

A frame modifier inside a moving one whose own size changes too moves evenly from its old rect to its new one: a flat fill in a frame of 20 to 40 inside one of 50 to 100
is, at each held quarter, the quarter of the way in place and size (`presented_frame`, the `Nested` records). The target animates the sizes the inner frame declares and
takes its place from the outer frame's presented rect.

## Not probed

The inputs named would settle each.

- The deprecated `animation(_:)` with an animation: the target applies it to every change drawn below it. With `nil` it stops the animation
  (`Appearance/animation_nil_update`).

- A negative or unbounded delay or duration, a speed of 0 or below, a repeat count below 1, a spring with response, mass or stiffness of 0 or below or a damping below 0,
  a timing curve with x outside 0...1: trapped.
- A change of an `ObservableObject` after a `withAnimation` closure has returned: a view follows one through `ObservedObject`, `StateObject` or `EnvironmentObject`, which
  the target does not declare ([ViewCore gaps](../../known-gaps/SwiftUI/ViewCore.md)), so such a probe would not build. The settling input is the `@Observable` mounting of
  `held_nil_nested_after_write` with a `@Published` property read through `ObservedObject`.
- A persistent spring of a short response and a heavy or very strong damping, where h² ω² + 4 h ζ ω is 4 or more (step h = 1/300, ω = 2π / response, ζ the damping
  fraction; as `spring(duration: 0.2, bounce: -0.9)`): the fitted integration grows without bound there, so the target traps. Record the values of `animate` for that
  input.
- The end of a persistent spring whose value is far below 0.01. Where between 1 and 1.01 s the long gap begins: the target takes more than 1 s.
- Whether a spring takes over one that is delayed or speeded: record the values `animate` returns after a `shouldMerge` of the two.
- A spring that follows a curve that has begun to move; a custom animation under a repetition.
- A spring of a `repeatForever` with autoreverses; a change made in a callback during a pass with another animation.
- `scaleEffect` in a right-to-left layout (the target mirrors the anchor's x, as it does an offset), over UIKit content such as a control or a navigation stack
  (trapped) or a shaped tap area (trapped); the pixels of a shape or text scaled up (the target scales what it drew) and of a negative scale.
- Where content of its own size sits in a frame presented below 0 with any other alignment than top leading: the target aligns it in the rect of the magnitude. A frame of
  `alignment: .center` around a smaller fixed view, shrinking to 0 and held at 2 times the change, would settle it.
- A frame modifier inside a moving one with a view between the two (a padding, a stack), or with a flexible dimension that also changes: the target keeps the corner
  its layout gives it, and a flexible dimension follows the outer frame. Record the nested frames of `presented_frame` with a `padding` between them.
- The frame of a modifier over several views, and views that move because a sibling's size changes: they move at once.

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
for these methods. `scaled(by:)` and `interpolate` are not declared publicly.

Stay within 80 public probes: put the times of one curve into one probe, and several curves of one family into one probe.

On the target, `animate` gets the time of the frame count above, not a clock reading, and a run that waits long enough gets the end (PROMPT.md, "Determinism").
The points between start and end on the target are checked by the unit test `testHostedAnimationsFollowAHeldClock`, which holds the count and advances it.

## Compile probes

The entries of this area name these, one per group: `compile_animation_curves`, `compile_animation_springs`, `compile_animation_modifiers` (also `animation(_:value:)`),
`compile_transaction` (the four members and both `withTransaction`), `compile_custom_animation` (with the context, state and vector types),
`compile_scale_effect` (`scaleEffect`, with the `UnitPoint` of [Gradients](Gradients.md), whose entries name that area's compile probes).

## Declarations

- `Animation`, `Transaction`, `withAnimation` and `withTransaction` are in `Sources/SwiftUI/Animations.swift`; what draws the changes is in `AnimationDriver.swift`.
- The `response:` forms of `spring` and `interactiveSpring` are `@_disfavoredOverload`, so that a call without arguments is the duration form, as the simulator has it (U6).
- `scaleEffect(_:anchor:)` with a `CGFloat` and `scaleEffect(x:y:anchor:)` are declared because the goal names scale; `UnitPoint` is the one of [Gradients](Gradients.md).
  The `scaleEffect` entries are those of the unlanded item `SwiftUI/ViewEffects`, which declares the same; whichever lands second keeps one declaration and one entry.
- A member of a type that is not transcribed whole is filed under that type's area (`SwiftUI/Animation`, `SwiftUI/AnimationContext`, `SwiftUI/AnimationState`,
  `SwiftUI/VectorArithmetic`), which are not target areas; its behavior stays with this memo.
