<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: SwiftUI/ViewTask

The behavior this area covers is in [the memo](../../spec/SwiftUI/ViewTask.md). The members listed first are not covered
and have no declaration on the target. Pages under https://developer.apple.com/documentation/swiftui.

## Left out by the item's goal

- `task(name:executorPreference:priority:file:line:action:)` and `task(id:name:executorPreference:priority:file:line:_:)`
  (S/view/task(name:executorpreference:priority:file:line:action:),
  S/view/task(id:name:executorpreference:priority:file:line:_:)). Both take a task executor and are listed from iOS 26.4,
  later than the pinned iOS.

- A name for the task. The pages give `task(name:priority:file:line:_:)` and `task(id:name:priority:file:line:_:)`
  (S/view/task(name:priority:file:line:_:), S/view/task(id:name:priority:file:line:_:)), but the pinned SDK accepts
  `name:` only together with `executorPreference:` (compile diagnostics of the oracle).

## Entries filed elsewhere

The two declared modifiers have their entries under `SwiftUI/View`, because `View` is not transcribed whole.

## Not covered on the target

- `task` on the content of a `Menu` or on the content of a dialog.
- Under `clock mode manual` no frame passes until the clock is advanced, so a third change of `id` that an action
  writes since the last advance starts no action.
- A hosting controller outside a window draws nothing again after a later change of state, unless it is laid out again.
