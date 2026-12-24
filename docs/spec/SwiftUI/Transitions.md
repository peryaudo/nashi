<!-- SPDX-License-Identifier: Apache-2.0 -->
# SwiftUI/Transitions

Spec memo for `transition(_:)` with `AnyTransition`: what a view that comes and goes shows while it does so, with an animation and without one. The animations themselves,
their curves and transactions are in [Animations](Animations.md). What is left out is in [the gaps file](../../known-gaps/SwiftUI/Transitions.md).

The oracle has not answered any probe of this area. Every statement below is documentation, or an inference marked as one.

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
- D4. `move(edge:)` moves the view away towards the given edge [move]. The page does not say from where it enters, or how far it goes (U4).
- D5. `slide` brings the view in from the leading edge and takes it out towards the trailing edge [slide].
- D6. `push(from:)` moves the view in from the given edge while fading it in, and on removal moves it out towards the opposite edge while fading it out (iOS 16) [push].
- D7. `scale` scales the view [scale]; `scale(scale:anchor:)` scales it by the given amount about the anchor, which is the center by default [scale.a].
- D8. `combined(with:)` applies both transitions [combined].
- D9. `asymmetric(insertion:removal:)` uses the first transition for insertion and the second for removal [asym].
- D10. For the protocol form of transitions (iOS 17): an inserted view is first shown in the appearing state and at once changed to the identity state; a removed one is
  changed from the identity state to the disappeared state. A view removed while still entering turns to leaving, and one added back while leaving returns to identity.
  In the identity state a transition should change nothing; a transition with no animatable change does nothing [phase]. That `AnyTransition` behaves the same is an
  inference (U9).

## Observed

Nothing yet.

## Unspecified: confirm with a probe

Unless said otherwise, the view is a flat rectangle of a size unlike its container's, placed off the container's center, inserted and removed by an `if` with
`withAnimation`, and recorded at the fractions 0, 1/2 and 1 of each direction ("How to observe").

- U1. No animation. The condition changes without `withAnimation` or an animation modifier: is the view there, or gone, in full by the next turn of the run loop, or does it
  take `default` time? Record pixels at once and later, and the order of `onAppear`, `onDisappear` and the neighbors' `body` calls. The same for a transaction whose
  animation is nil, and for `disablesAnimations`.
- U2. No `transition(_:)`. A view without the modifier inserted and removed in `withAnimation`: does it fade (which opacity at 1/2), or appear and vanish at once?
- U3. Which animations drive it: `animation(_:value:)` on the container, on the view inside the `if` before and after `transition(_:)`, `withTransaction`; which of two
  wins. Do delay and duration apply to insertion and removal alike?
- U4. `move(edge:)`, each of the four edges: does insertion start beyond the same edge that removal goes to? Is the distance the view's width or height, the container's,
  or the way to the screen's edge? (With a view 80 wide in a container 300 wide the offset at 1/2 is 40, 150 or another number.) Does a neighbor cover or clip it?
- U5. `slide`: the distance as in U4, and whether leading and trailing swap in a right-to-left layout (also for `move(edge: .leading)`).
- U6. `push(from:)`: the distance; the opacity at 1/4, 1/2 and 3/4 (the animation's own fraction, or another curve); the direction of each of two edges on removal.
- U7. `scale`: the scale at 0 of insertion and at 1 of removal (0, or a small positive number), whether it also fades, and the anchor. `scale(scale: 0.5)` and
  `scale(scale: 2, anchor: .topLeading)`: the drawn frame at the three fractions and the opacity (1, or falling).
- U8. `combined(with:)`: two that fade (opacity at 1/2 is 1/2 or 1/4), two that move (offsets add, or one wins), a move with a scale (which acts first, seen in the
  offset at 1/2). `asymmetric` inside `asymmetric` and inside `combined`: which side each direction takes.
- U9. Interruption: remove while entering, and add back while leaving, at 1/2: the value it goes on from, whether `@State` is kept, whether `onAppear` or
  `onDisappear` runs again, and whether two copies are drawn.
- U10. Callbacks: with the animation held at 1/2, have `onAppear` of the entering and `onDisappear` of the leaving view run, or only when it ends? Do `task` and
  `onChange` differ?
- U11. Layout during removal: do the siblings of a `VStack` move to their new places at once or with the animation, and does the leaving view keep its place? Does the
  leaving view draw above or below the entering one of the same `ZStack`? Does a change of the leaving view's state or environment still reach it?
- U12. Where the modifier counts: on the root of the `if` branch; on a child of it (does the child's transition run when the branch leaves?); inside or outside of
  `frame`, `padding`, `opacity` and `offset` (does the distance of U4 follow the outer or inner size?); on an `if` without a change of condition at the first mounting
  of the window (does anything animate?). Two `transition(_:)` on one view: which wins?
- U13. Other ways of entering and leaving: a change of `id(_:)` (both copies present?), an `if`/`else` with a transition on each side, an element added to or removed
  from a `ForEach`.
- U14. What readers see during a transition: the global frame from a `GeometryReader` or the accessibility frame at 1/2 of a move and a scale (moved, or final), and
  whether a tap at the old place reaches a leaving view.

## How to observe

As under "How to observe" of [Animations](Animations.md): a `CustomAnimation` that returns the value scaled by a fixed fraction forever holds a transition at that
fraction, and `AnyTransition` needs no other clock. Take frames from the edges of a flat color in the pixels and opacity from its color over a known background, since a
geometry reader may see only the final geometry. Whether `CALayer.render(in:)` shows a leaving view is not verified; `drawHierarchy` is the other way. A removal held
this way never ends, so record the end (1) with a short real animation and a wait, or at once without animation. Stay within 50 public probes: one probe holds one
transition at all its fractions and both directions where it can.

## Probes

Public probes under `conformance/probes/SwiftUI/Transitions/`, by question. None has been answered yet.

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
