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

- `appear_callbacks_around_inner_task`, `order_task_written_outside_appear`, `order_write_before_first_suspension`,
  `several_tasks_with_priorities`: the oracle records `viewDidAppear` of a window just shown after the first pass of the
  run loop and after the actions have started. The target's UIKit delivers it with a run-loop block in that pass, ahead
  of the main queue, where the actions wait. The place of the pass's mark against the actions also differs between these
  recordings.
- `id_change_order`, `nested_and_sibling_task_timing`: the oracle records the cancelled sleep's error, and the new
  start, after the mark that follows one pass of the run loop; the target has them before it. Their order among
  themselves agrees. `cancel_when_branch_removed` records an error before that mark.
- `list_rows_scrolled_away_and_back`: after a jump to offset 2000 the oracle's `List` of 100-point rows shows rows 27
  to 33; the target's shows rows from 24. The actions follow the rows' `onAppear` on both. The difference is in how a
  `List` estimates the rows it has not measured.
- `self_written_id_runs`: the oracle records no run for the third value an action writes to its own `id`; the target
  runs it. Chains of other lengths and spacings could show the rule (memo, "Not probed").

## Not covered on the target

- `task` on the content of a `Menu` or on the content of a dialog.
