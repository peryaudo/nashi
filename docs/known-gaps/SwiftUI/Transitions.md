<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: SwiftUI/Transitions

The behavior this area covers is in [the memo](../../spec/SwiftUI/Transitions.md). The following is not covered, and none of these names has a declaration on the target.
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
