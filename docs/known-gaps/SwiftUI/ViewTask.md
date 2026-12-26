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

## Public probes left failing

- `removal_held_in_move`: the oracle records both cancellations with `onDisappear` in the step that lets the removal
  end. The target ends a held removal two frames later, and with frames as slow as this view's the probe's 0.1 s can be
  over when it does: `onDisappear` is recorded and the errors of the cancelled sleeps are not. It passed one run in three.
  A longer settle after the last step would record the same three entries on both.
- `tasks_in_sized_controller_without_window`: the oracle records both actions of a controller without a window after
  `sizeThatFits(in:)`, a change of `bounds`, `setNeedsLayout` and a layout; a hosting view of the target renders
  nothing without a window. `task_in_controller_without_window` records that a layout alone starts none. Which of the
  calls makes the difference, and whether `onAppear` then runs, would settle it.

## Not covered on the target

- `task` on the content of a `Menu` or on the content of a dialog.
- Under `clock mode manual` no frame passes until the clock is advanced, so a third change of `id` that an action
  writes since the last advance starts no action.
