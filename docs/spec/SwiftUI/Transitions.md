<!-- SPDX-License-Identifier: Apache-2.0 -->
# SwiftUI/Transitions

Spec memo for `transition(_:)` with `AnyTransition`: what a view that comes and goes shows while it does so, with an animation and without one. The animations themselves,
their curves and transactions are in [Animations](Animations.md). What is left out is in [the gaps file](../../known-gaps/SwiftUI/Transitions.md).

Documented statements are under "Documented behavior"; what the oracle answered is under "Observed".

## Sources

Read 2026-12-24, at most one page per second. `S` stands for `https://developer.apple.com/documentation/swiftui`, `T` for `S/anytransition`.

| Tag | Page |
|---|---|
| [AnyTransition] | T |
| [transition] | S/view/transition(_:)-5h5h0 |
| [animations] | S/animations |
| [opacity] [move] [slide] [push] | T/opacity, T/move(edge:), T/slide, T/push(from:) |
| [scale] [scale.a] | T/scale, T/scale(scale:anchor:) |
| [combined] [asym] | T/combined(with:), T/asymmetric(insertion:removal:) |
| [phase] | S/transitionphase |
| [Transition] | S/transition |
| [W10022] | https://developer.apple.com/videos/play/wwdc2021/10022/ |

## Documented behavior

- D1. `transition(_:)` ties an `AnyTransition` to a view; the transition is applied when the view appears or disappears, so that both can be animated [transition].
  The page's example changes the condition inside `withAnimation` [transition] [animations].
- D2. The branches of an `if` or `switch` are views of different identity, so they leave and enter; one view whose values change keeps its identity and moves instead
  [W10022].
- D3. `opacity` goes from transparent to opaque on insertion and back on removal [opacity].
- D4. `move(edge:)` moves the view away towards the given edge [move]. The page does not say from where it enters, or how far it goes (O4).
- D5. `slide` brings the view in from the leading edge and takes it out towards the trailing edge [slide].
- D6. `push(from:)` moves the view in from the given edge while fading it in, and on removal moves it out towards the opposite edge while fading it out (iOS 16) [push].
- D7. `scale` scales the view [scale]; `scale(scale:anchor:)` scales it by the given amount about the anchor, which is the center by default [scale.a].
- D8. `combined(with:)` applies both transitions [combined].
- D9. `asymmetric(insertion:removal:)` uses the first transition for insertion and the second for removal [asym].
- D10. For the protocol form of transitions (iOS 17): an inserted view is first shown in the appearing state and at once changed to the identity state; a removed one is
  changed from the identity state to the disappeared state. A view removed while still entering turns to leaving, and one added back while leaving returns to identity.
  In the identity state a transition should change nothing; a transition with no animatable change does nothing [phase]. That `AnyTransition` behaves the same is an
  inference (O9).

## Observed

Probe names are under `conformance/probes/SwiftUI/Transitions/`. "At p" is the held fraction p of the animation of "How to observe".

- O1 (U1). Without an animation (no `withAnimation`, or `withAnimation(nil)`) the view is there, or gone, at once, and `onDisappear` runs with the change
  (`without_animation`, `with_nil_animation`). A transaction with `disablesAnimations` and an animation still animates the transition (`with_disabled_animations`).
  Removing a view without an animation while its delayed insertion runs removes it at once (`delayed_both_ways`).
- O2 (U2). A view without the modifier fades, as with `opacity` (`without_transition_modifier`).
- O3 (U3). The animation of the transaction drives the transition. An `animation(_:value:)` outside the branch drives it, in place of `withAnimation`'s
  (`animation_on_container`, `animation_over_with`, `animation_by_transaction`). A delay applies to both directions (`delayed_both_ways`). One inside the branch,
  before or after `transition(_:)`, does not drive it (`animation_inside_branch`).
- O4 (U4). `move(edge:)` enters from the edge it leaves towards, over the view's own width or height (`move_leading`, `move_trailing`, `move_top`, `move_bottom`).
  A leaving view draws beneath its siblings and an entering one in its own place among them (`neighbors_over_moving_view`).
- O5 (U5). `slide` moves from the leading edge in and towards the trailing edge out, over the view's width (`slide_both_ways`). In a right-to-left layout `slide` and
  `move(edge: .leading)` mirror, and so do `push(from: .leading)` and a `.topLeading` anchor of `scale(scale:anchor:)`, which is then the top right corner
  (`slide_right_to_left`).
- O6 (U6). `push(from:)` moves in over the view's size from the edge and out towards the opposite one, with the opacity at the animation's own fraction (`push_*`).
- O7 (U7). `scale` scales from and to nothing about the center, without fading; `scale(scale:anchor:)` scales from and to that amount about that point of the view
  (`scale_default`, `scale_half`, `scale_double_top_leading`, `scale_free_anchor`).
- O8 (U8). Two fades multiply (opacity 1/4 at 1/2); two moves add. Of a move and a scale the first is applied inside the second: `move.combined(with: scale)` scales the
  distance too, `scale.combined(with: move)` does not (`combined_move_scale`). `asymmetric` takes the matching side of each part, also nested and inside `combined`
  (`combined_two_fades`, `combined_two_moves`, `asymmetric_nested`, `asymmetric_in_combined`).
- O9 (U9). A removal during the insertion, or the reverse, goes on from the values shown: the second animation is added to the first, as for any animated value. A view that
  returns while leaving keeps its state and runs neither `onAppear` nor `onDisappear` again. A move's distance is the view's size when the change is made
  (`interrupt_removal_while_coming`, `interrupt_return_while_going`).
- O10 (U10). `onAppear` runs as the view enters, `onDisappear` only when its removal ends (`callbacks_while_held`).
- O11 (U11). The other views move to their new places with the animation, the leaving view stays where it was, beneath them, and takes no change of state
  (`siblings_while_going`, `state_change_while_going`). Of two views that replace each other the entering one is above (`replaced_in_stack`, `identity_change`,
  `if_else_each_moving`).
- O12 (U12). Only a transition of the branch's root counts: one on a view inside a stack that is the root does nothing, and the stack fades unless it has its own
  (`child_transition`). A transition written inside the body of a custom view counts when that view is the branch's root (`child_transition`). Modifiers around the root's transition (`padding`, `frame`, `offset`) are part of what moves and scales, over the branch as laid out
  (`outside_padding_and_frame`, `outside_offset_and_opacity`). Of two transitions on one view the inner one counts (`two_transitions`). At the first mounting nothing
  moves; a change made by `onAppear` in `withAnimation` does (`at_first_mounting`).
- O13 (U13). A change of `id(_:)` and an element added to or removed from a `ForEach` come and go the same way (`identity_change`, `for_each_elements`).
- O14 (U14). A geometry reader inside a moving view finds it where the move ends: in place while it comes, at the removed position while it goes. Inside a scaling
  view it finds the size it is drawn at (`geometry_reader_during`).

## Transitions on the target

`Sources/SwiftUI/Transitions.swift`. Views come and go in an `if`, an `if`/`else`, a `switch`, `AnyView` of another type, `id(_:)` and `ForEach`, outside lists. The values of
each effect (offset, scale, opacity) are animated as any other value of a view is (O9). The two directions share them where both make the same kinds of change in the same
order, and each has its own where they differ, which no recording shows. A leaving view is drawn from its last layout, without being evaluated again, under the opacity, scale,
blur and offset of the modifiers that were around it, by the animation of the change that removed it (O3), beneath the content
of the stack, overlay or background around it (O4, O11). An overlay or background whose content has nothing left to draw leaves the leaving
view to what is around it, so that the removal ends (U15). A transition reaches through modifiers and custom views (O12) and stops at `VStack`, `HStack` and `ZStack`; the one nearest to the view counts (O12).

## Questions put to the probes

The answers are under "Observed", which names each question.

- U1. Removal and insertion without an animation, with a nil one and with animations disabled.
- U2. A view without `transition(_:)`.
- U3. Which animation drives a transition, and delay and duration.
- U4. `move(edge:)`: the side it enters from, the distance, and the drawing order among siblings.
- U5. `slide`: the distance and a right-to-left layout.
- U6. `push(from:)`: distance, opacity and directions.
- U7. `scale`: the amount, fading and anchor.
- U8. `combined(with:)` and nested `asymmetric`.
- U9. Interruption of one direction by the other.
- U10. When `onAppear` and `onDisappear` run.
- U11. Layout and drawing order during a removal, and changes of state.
- U12. Where on a view the modifier counts, and the first mounting.
- U13. `id(_:)`, `if`/`else` and `ForEach`.
- U14. What a geometry reader or a touch finds during a transition.

## Open points

No documentation page settles these and no golden records them.

- U15. Unspecified: confirm with a probe. The only view under an `overlay` is removed with an animation, the overlay being on the conditional itself or on a `Group`
  around it. Held at 0.5, is the view still drawn at its place at half opacity, or already gone; and does its `onDisappear` run with the change or when the removal ends?
- U16. Unspecified: confirm with a probe. An `if` branch's root is a `ScrollView`, lazy stack, grid, custom `Layout` or `Button` label with one child that carries
  `transition(.move(edge: .leading))`. Held at 0.5, is the child shifted by half its width in its full color (the child's transition counts), or in place at half opacity
  (the root fades)? Each container may answer differently.
- U17. Unspecified: confirm with a probe. While a view holding a UIKit-backed control (a `Toggle`, a text field, a `UIViewRepresentable`) leaves in a held animation,
  does `hitTest(_:with:)` at the control's center give the control or one of its descendants, or a view that is not inside it?

## How to observe

As under "How to observe" of [Animations](Animations.md): a `CustomAnimation` that returns the value scaled by a fixed fraction forever holds a transition at that
fraction, and `AnyTransition` needs no other clock. Take frames from the edges of a flat color in the pixels and opacity from its color over a known background, since a
geometry reader may see only the final geometry. Whether `CALayer.render(in:)` shows a leaving view is not verified; `drawHierarchy` is the other way. A removal held
this way never ends, so record the end (1) with a short real animation and a wait, or at once without animation. Stay within 50 public probes: one probe holds one
transition at all its fractions and both directions where it can.

## Probes

Public probes under `conformance/probes/SwiftUI/Transitions/`, by question.

| Question | Probes |
|---|---|
| U1 | `without_animation`, `with_nil_animation`, `with_disabled_animations` |
| U2 | `without_transition_modifier` |
| U3 | `animation_on_container`, `animation_inside_branch`, `animation_over_with`, `animation_by_transaction`, `delayed_both_ways` |
| U4 | `move_leading`, `move_trailing`, `move_top`, `move_bottom`, `move_tall_narrow`, `neighbors_over_moving_view` |
| U5 | `slide_both_ways`, `slide_right_to_left` |
| U6 | `push_leading`, `push_trailing`, `push_top`, `push_bottom` |
| U7 | `scale_default`, `scale_half`, `scale_double_top_leading`, `scale_free_anchor` |
| U8 | `combined_two_fades`, `combined_two_moves`, `combined_move_scale`, `combined_slide_opacity`, `asymmetric_nested`, `asymmetric_in_combined` |
| U9 | `interrupt_removal_while_coming`, `interrupt_return_while_going` |
| U10 | `callbacks_while_held` |
| U11 | `siblings_while_going`, `neighbors_over_moving_view`, `replaced_in_stack`, `state_change_while_going` |
| U12 | `child_transition`, `two_transitions`, `outside_padding_and_frame`, `outside_offset_and_opacity`, `opacity_over_dimmed`, `at_first_mounting` |
| U13 | `identity_change`, `if_else_each_moving`, `replaced_in_stack`, `for_each_elements` |
| U14 | `geometry_reader_during` |

`opacity_both_ways` and `asymmetric_plain` record D3 and D9. Each probe holds its transition with the animation of "How to observe" and takes the rectangle of each flat
color from the pixels, with the color at its middle. A tap on a leaving view (U14) is not probed, since a probe has no public way to send a touch. Of U3, the duration
of insertion against removal is not probed. The holdout set repeats a part of these behaviors with other inputs.

## Compile probes

The entries of this area name `SwiftUI/Transitions/compile_transitions`.

## Declarations

`AnyTransition` and `View.transition(_:)` are in `Sources/SwiftUI/Transitions.swift`. `Edge` and `UnitPoint` are declared already. The entries of the members of
`AnyTransition` are filed under `SwiftUI/AnyTransition`, the type not being transcribed whole; their behavior stays with this memo. `AnyTransition` is marked not
`Sendable`: its page lists no conformance and declares `opacity` as `nonisolated(unsafe)`.
