<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: SwiftUI/Updates

The behavior this area covers is in [the memo](../../spec/SwiftUI/Updates.md). The following is not covered. Unless marked
"declared", the name has no declaration on the target.

## Left out by the item's goal

- The `task` modifiers of `View`. The [index page](https://developer.apple.com/documentation/swiftui/view-fundamentals), section "Assigning tasks", lists
  four: `task(name:priority:file:line:_:)`, `task(id:name:priority:file:line:_:)`, and one of each with `executorPreference`. A `Task` that an action or the app starts
  is covered.
- The timing of `onDisappear(perform:)` (declared) under navigation: push, pop, covering by a sheet, and changing tabs. Belongs with `SwiftUI/NavigationStack`
  and `SwiftUI/Sheet`.
- Animation of changes: `View.animation(_:)` and `withAnimation(_:_:)` (declared, trapping), `Transaction`, transitions, and the timing of `onDisappear` after a
  removal that is animated.

## Left out beside it

- `SubscriptionView`, the public view type for a publisher and an action
  ([page](https://developer.apple.com/documentation/swiftui/subscriptionview)). `onReceive` returns an opaque type, so nothing shows whether it uses it.
- `onChange` on a `Scene`, which the example of [the deprecated form](https://developer.apple.com/documentation/swiftui/view/onchange(of:perform:)) uses.
- `EmptyModifier`, `ViewModifier.concat(_:)` and `ModifiedContent` as a `ViewModifier`; see [ViewCore](ViewCore.md).
- `StateObject`, `ObservedObject`, `EnvironmentObject` and observable models as a source of changes; see [ViewCore](ViewCore.md).

## Entries filed elsewhere

The modifiers of `View` that this area specifies have their entries under `SwiftUI/View`, because `View` is not transcribed whole. `EquatableView`
and `EnvironmentalModifier` are whole and filed under `SwiftUI/Updates`.

## Probes beyond the bound of the item

Feedback that does not come to rest, such as an `onChange` action that raises the value it watches on every call, and degenerate input. They get at most the probes
of the first review round. None exists yet.

## Open points

The points under "Not probed" in the memo.
