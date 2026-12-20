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
of the first review round. The set of probes is closed and holds none.

## Open points

The points under "Not probed" in the memo.

## Remaining public conformance differences

- `modifier_receive_state`: the oracle's first layout log evaluates the leaf before
  the modifier and its environment read. The target evaluates the modifier and its
  environment read before the leaf. The mounted content and modifier state are
  nevertheless updated by publisher delivery.
- `task_started_by_appearance`: the oracle records the main-actor task's state write,
  root and leaf reevaluation, and new frame preference before controller appearance.
  The target records controller appearance before these four events. The task
  still writes state and renders the new frames without an explicit layout call.

- `disappear_multiple_members`: after removing two IDs, the oracle and target
  both report the disappeared members in reverse order. When removing the whole
  remaining collection, the oracle records member IDs 30, 50, 10, followed by
  the collection disappearance. The target records 50, 30, 10, followed by
  the collection disappearance. All actions follow the replacement preference.
  The rule for sibling action order during whole-collection removal remains
  open after the second review.
