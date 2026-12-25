<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: SwiftUI/Transitions

The behavior this area covers is in [the memo](../../spec/SwiftUI/Transitions.md). The members listed first are not covered and have no declaration on the target.
Pages under https://developer.apple.com/documentation/swiftui.

## Left out by the item's goal

- `AnyTransition.identity`, `offset(_:)`, `offset(x:y:)`, `animation(_:)`, `modifier(active:identity:)`, `init(_:)`.
- The `Transition` protocol, the generic `View.transition(_:)` that takes one, `TransitionPhase`, `TransitionProperties`, `AsymmetricTransition`, `OpacityTransition`,
  `MoveTransition`, `SlideTransition`, `ScaleTransition`, `PushTransition`, `OffsetTransition`, `IdentityTransition`, `BlurReplaceTransition`, `SymbolEffectTransition` and their members.
- `ContentTransition` and `contentTransition(_:)`, `matchedGeometryEffect`, `matchedTransitionSource`, `navigationTransition`.
- The replacement of motion by opacity under Reduce Motion (S/transitionproperties/hasmotion).
- The animated presentation and dismissal of sheets, covers, navigation and tabs.

## Not probed

- Whether `task` runs during a held transition (U10): the target declares no `View.task`, so `callbacks_while_held` records `onAppear`, `onDisappear` and `onChange` only.
- A tap on a view that is leaving (U14), and the duration of an insertion against that of a removal (U3).

## Probes left failing: single pixels (PROMPT.md §7.6, "Single pixels in a line of an app")

The probes draw the 3x screen into a 2x picture with `drawHierarchy`, which the oracle resamples: the rectangle found around a color is often half a point wider or
taller there than the view (80.5 by 40.5 for 80 by 40). The target draws straight at 2x. All probes of the area but `compile_transitions` and `replaced_in_stack` differ
from their goldens in this. Outside these two kinds of difference every value matches:

- A rectangle's side differs by 0.5 point; a small scaled one by 0.5 on each side, so 1 point in width, the largest difference (`scale_default` 21 by 10.5 against 20 by
  10, `scale_free_anchor` 31 wide at 162 against 30 at 162.5, `outside_offset_and_opacity` 41 wide at 179.5 against 40 at 180).
- A color sampled on an edge pixel: `if_else_each_moving` (`comeAt50BlueColor` 0.11 of red, `goAt50RedColor` 0.82 of blue; the target gives the pure color) and
  `siblings_while_going` (`comeAt50RedColor`, `goAt50RedColor`: 0.95, 0.47, 0.53; the target 1, 0.5, 0.5).

Left failing: `animation_by_transaction`, `animation_inside_branch`, `animation_on_container`, `animation_over_with`, `asymmetric_in_combined`, `asymmetric_nested`,
`asymmetric_plain`, `at_first_mounting`, `callbacks_while_held`, `child_transition`, `combined_move_scale`, `combined_slide_opacity`, `combined_two_fades`,
`combined_two_moves`, `delayed_both_ways`, `for_each_elements`, `geometry_reader_during`, `identity_change`, `if_else_each_moving`,
`interrupt_removal_while_coming`, `interrupt_return_while_going`, `move_bottom`, `move_leading`, `move_tall_narrow`, `move_top`, `move_trailing`,
`neighbors_over_moving_view`, `opacity_both_ways`, `opacity_over_dimmed`, `outside_offset_and_opacity`, `outside_padding_and_frame`, `push_bottom`, `push_leading`,
`push_top`, `push_trailing`, `scale_default`, `scale_double_top_leading`, `scale_free_anchor`, `scale_half`, `siblings_while_going`, `slide_both_ways`,
`slide_right_to_left`, `state_change_while_going`, `two_transitions`, `with_disabled_animations`, `with_nil_animation`, `without_animation`,
`without_transition_modifier`.

## Behavior chosen without a recording

- A leaving view takes no touch and gives no preference. It stays readable through accessibility until its removal ends.
- Directions of an `asymmetric` that make different kinds of change keep separate values when one interrupts the other.

## Not covered on the target

- Rows of a `List` or `Form` appear and disappear at once.
- A view leaving inside a scroll view or a navigation root with no stack, overlay or background around it is drawn at the back of the window.
- A scale transition of UIKit content traps as `scaleEffect` of it does.
- A leaving view keeps the opacity, scale and blur around it as they were when it was last drawn; a change of them during its removal does not reach it.
- `ignoresSafeArea`, as under a color `background`, takes the screen's edge for the edge of a view moved past it, which shows under a scale around the view.
- Not verified against the oracle (U15): an animated removal of the only view under `overlay` or `background`. The target draws it leaving beneath the content of the stack around, or at the back of the window, and runs `onDisappear` when the removal ends. A view leaving from the layer around such content is not sure to be drawn.
- Review finding open, not verified against the oracle: `Sources/SwiftUI/Transitions.swift`:403: `transition(_:)` on the only child of a ScrollView, lazy stack, grid, custom Layout or Button label that is the root of an `if` branch: whether the branch takes that transition or fades.
- Review finding open, not verified against the oracle: `Sources/SwiftUI/Transitions.swift`:349: A touch on a UIKit-backed control (a Toggle, a text field, a UIViewRepresentable) inside a view that is leaving with an animation.
- Review finding open, not verified against the oracle: `Sources/SwiftUI/Transitions.swift`:428: The drawing order of a view leaving with an animation when its `if` stands directly in a `GeometryReader` closure, with no stack, overlay or background inside the reader, and a sibling of the reader overlaps it.
