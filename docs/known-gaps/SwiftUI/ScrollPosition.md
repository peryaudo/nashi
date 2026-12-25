<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: SwiftUI/ScrollPosition

The behavior this area covers is in [the memo](../../spec/SwiftUI/ScrollPosition.md). `S` stands for
`https://developer.apple.com/documentation/swiftui`.

## Not declared

- The member `scrollTo(y:)` of `ScrollPosition` (S/scrollposition/scrollto(y:)). It is part of this area and is owed: the
  commit check for private app text refused its full name. Its documented behavior is in the memo (D6).
- `ScrollTargetBehavior.properties(context:)`, `Properties`, `PropertiesContext`, `ScrollTargetBehaviorProperties`
  (S/scrolltargetbehavior/properties(context:)).
- `AnyScrollTargetBehavior` (S/anyscrolltargetbehavior).
- `EnvironmentValues.scrollDismissesKeyboardMode` (S/environmentvalues/scrolldismisseskeyboardmode).
- The conformance of `PagingScrollTargetBehavior` to Charts' `ChartScrollTargetBehavior`.
- `onScrollVisibilityChange`, `onScrollTargetVisibilityChange`, `scrollDisabled` and the other scroll modifiers listed in
  [ScrollContainers](ScrollContainers.md).

## Not reachable by a probe

- Anything a finger does: drag phases, deceleration, velocity, ids and `isPositionedByUser` during a drag, target behaviors
  at the end of a gesture, and keyboard dismissal by a drag. The target's choices are N1 to N5 of the memo.
- A crash or runtime issue logged for several scroll views (S/view/onscrollgeometrychange(for:of:action:)).
