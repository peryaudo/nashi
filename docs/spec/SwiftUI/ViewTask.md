<!-- SPDX-License-Identifier: Apache-2.0 -->
# SwiftUI/ViewTask

Spec memo for the `task` modifiers of `View`: asynchronous work that lives as long as a view does, with and without `id`,
`priority` and `name`. `onAppear`, `onDisappear`, `onChange` and a `Task` made by hand are in [Updates](Updates.md);
transitions are in [Transitions](Transitions.md). What is left out is in [the gaps file](../../known-gaps/SwiftUI/ViewTask.md).

Unless a line says "oracle", nothing below is an oracle answer; the recorded values are the goldens of the area.

## Oracle: the calls the pinned SDK refuses

- O1. (oracle, compile diagnostics) With the pinned SDK a call of `task` with `name:` matches only the form that also
  takes `executorPreference:`, with and without `id`. So D6, and the `name:` of the Declarations section, do not hold for
  the pinned iOS: the forms without an executor take no name, and a name is left out. Whether they take `file:` and
  `line:` was not asked; the api-docs entries and the target leave the three out.

## Sources

Read 2026-12-26, at most one page per second. `S` stands for `https://developer.apple.com/documentation/swiftui`,
`W` for `https://developer.apple.com/documentation/swift`.

| Tag | Page |
|---|---|
| [index] | S/view-fundamentals, section "Assigning tasks" |
| [task] | S/view/task(name:priority:file:line:_:) |
| [taskid] | S/view/task(id:name:priority:file:line:_:) |
| [exec] [execid] | S/view/task(name:executorpreference:priority:file:line:action:), S/view/task(id:name:executorpreference:priority:file:line:_:) |
| [Task] | W/task |
| [immediate] | W/task/immediate(name:priority:executorpreference:operation:)-9bghc |
| [cancelled] | W/task/iscancelled-swift.type.property |
| [sleep] | W/task/sleep(for:tolerance:clock:) |
| [SE0472] | https://github.com/swiftlang/swift-evolution/blob/main/proposals/0472-task-start-synchronously-on-caller-context.md |
| [W10019] | https://developer.apple.com/videos/play/wwdc2021/10019/ |
| [W10022] | https://developer.apple.com/videos/play/wwdc2021/10022/ |

The pages for `task(priority:_:)` and `task(id:priority:_:)`, the names without `name`, `file` and `line`, answered 404.

## Documented behavior

- D1. The index lists four modifiers: the two of [task] and [taskid], and two that also take a task executor [index].
- D2. The two without an executor are listed from iOS 15.0; the two with one from iOS 26.4, later than the pinned iOS
  [task] [taskid] [exec] [execid].
- D3. `task` adds asynchronous work to perform before the view appears. SwiftUI cancels it at some time after the view
  disappears, if it has not finished. Removing the view and changing its identity both count [task].
- D4. The form with `id` also cancels the work and starts it anew when the value changes. A change is told by comparing
  the new value with the previous one by `Equatable` [taskid].
- D5. `priority` is the priority of the task made; its default is `userInitiated` [task] [taskid].
- D6. `name` is a readable name for the task, generated when nil; `file` and `line` serve the generated name and default
  to the call site. The pages say that all three do nothing before iOS 26.4 [task] [taskid].
- D7. The action is asynchronous, throws nothing, returns nothing, is passed as `sending`, and is `@isolated(any)`: it
  carries its own isolation [task] [taskid].
- D8. The pages now say the task is made by `Task.immediate`: the action runs synchronously up to its first suspension
  [task] [taskid]. `Task.immediate` itself is from iOS 26.0: it runs in the caller's context until it suspends and then
  resumes where the operation's isolation says [immediate]; with no priority given it takes the caller's base priority
  [SE0472]. The pages describe the current release, so D8 is not known to hold for the pinned iOS (U1).
- D9. Cancellation is a flag that stays set once set [cancelled]. The work has to look at it and stop by itself; a task
  that does not goes on [Task]. `Task.sleep` throws `CancellationError` when the task is cancelled before the time is up
  [sleep].
- D10. The task starts at the beginning of the view's lifetime and is cancelled when that lifetime ends; it may, for
  instance, keep reading an asynchronous sequence [W10019]. A view's lifetime is that of its identity [W10022].

## Declarations

- `Sources/SwiftUI/ViewTask.swift` declares `task(priority:_:)` and `task(id:priority:_:)`, the forms of [task] and
  [taskid] without the three parameters of O1; the entries are under `SwiftUI/View`, which is not transcribed whole.
- The action is marked `@_inheritActorContext`, so that a closure written in a `body` may write the view's state without
  `await`, as the examples of [task] and [taskid] do. The pages' declarations do not show the attribute (U18).

## What Nashi must do

These come from the item's goal and from how a session works, not from Apple's pages. Where an oracle answer says more
about order or timing, the answer decides.

- R1. An action starts when its view appears. It is cancelled when the view goes away, or when `id` changes to an unequal
  value, which starts a new one. An equal `id` starts none.
- R2. An action never runs twice for one appearance. None goes on unseen after its view is gone, unless it ignores its
  cancellation.
- R3. In a session the actions and their sleeps follow the session's clock (ADR-0338: it moves from deadline to deadline,
  at most 5 seconds past an input). A screen that loads by `task` has come to rest when a command returns, and a picture
  of the session shows the loaded texts. A longer sleep stays pending, and an action that never ends, such as one that
  reads an endless sequence, must not keep a command from returning.

## Oracle answers

What the goldens record. A question not named here has its answer in its probes' goldens alone.

- U1, U2 (oracle). The action does not run inside the call that lays the view out: its first statement comes after
  `onAppear` and `onChange(of:initial:)`, written inside or outside
  (`appear_callbacks_around_inner_task`, `order_task_written_outside_appear`). So D8 does not hold for the pinned iOS.
  A write before the first suspension gives one further evaluation (`order_write_before_first_suspension`).
- U4, U5 (oracle). Tasks on one view start in the order written inside out, whatever their priorities
  (`tasks_of_unlike_priority_each`). A `Group` of two and a `ForEach` of three start one action each, an `EmptyView`
  and an empty `Group` none (`task_on_groups_and_empty_content`), and so a controller without a window
  (`task_in_controller_without_window`).
- U5 (oracle). On a controller never put in a window, a layout alone starts nothing, also after a state write and another
  layout (`task_in_controller_without_window`). After `sizeThatFits(in:)`, with or without a layout, `onAppear` runs
  and the actions start, not inside the call; a later write of the `id` restarts without a layout; releasing the
  controller runs `onDisappear` and cancels (`tasks_in_sized_controller_without_window`). Without a layout not every
  root does so (`sizing_alone_by_root_content`).
- U6 to U8 (oracle). An action written in `body` is on the main thread, also after suspensions; a passed `nonisolated`
  function and another actor's method are not, a `@MainActor` method is (`actor_of_closure_in_body`,
  `actor_of_passed_functions`). The priority is the one given, `userInitiated` without one
  (`priority_inside_the_action`), and `Task.name` is nil (`name_inside_the_action`).
- U9 to U12 (oracle). `onDisappear` comes before the cancellation handler, and a sleep throws `CancellationError`
  (`cancel_when_branch_removed`). An action that goes on writes the state of a parent, which shows, and of its removed
  view, which reads the new value; the view put back has the initial one
  (`ignored_cancellation_writes_parent_state`, `ignored_cancellation_writes_own_state`). A new root of the same type
  starts nothing; taking the controller off its window cancels (`cancel_on_root_replacement_and_release`).
- U13 to U15 (oracle). On a change of `id` the old sleep's error is recorded before the new action starts
  (`cancel_handler_on_id_change`, `id_change_order`). Writes in one turn count by their last value
  (`id_several_writes_in_one_turn`). Each value is compared with the one before it (`id_custom_equality`).
  Four values written from outside, a pass of the run loop or 100 ms apart, each start an action
  (`id_changes_a_pass_apart`, `id_changes_well_apart`).
- U16 (oracle). A view whose identity changes, and the branches of an `if`, start the new action before the old one's
  cancellation is seen (`identity_change_and_branches`).
- U17 (oracle). Of changes of `id` that an action writes before it suspends, one after another, two start an action:
  chains of 4 and 6 writes start the ids 0, 1 and 2, and `body` shows 3; a chain of 2 starts all three. With 100 ms
  between the writes every id starts, up to 4 and to 6 (`self_written_id_runs`).
- U19, U20 (oracle). Actions follow `onAppear` and `onDisappear` for rows added, removed and moved and for rows of a
  `List` or a lazy stack that scroll away and back; a `VStack` in a scroll view starts all and cancels none.
- U21 to U23 (oracle). A sheet or cover leaves the presenter's action running. A pushed screen and a changed tab cancel
  the covered view's action and start it anew on return, also with an unchanged `id`
  (`sheet_content_and_presenter`, `pushed_screen_and_covered_screen`, `tab_left_and_revisited`).
- U24 (oracle). A held removal cancels when it ends; a held insertion starts at its beginning; a view brought back
  before its removal ends keeps its action (`removal_held_in_transition`, `insertion_held_in_transition`,
  `brought_back_before_removal_ends`).

## The target

The action starts as a task of its isolation after the update actions of the pass that shows the view. A changed `id`
cancels the old task at once and starts the new one when the old one has ended, or a sixtieth of a second later if it
goes on. Changes that the action's own tasks write within a sixtieth of a second of one another count as one frame's,
and only the first two start an action; changes from outside are not limited (U13, U17). A write is taken for the
action's only if a view reads the state it changes, and only for the update that the write brings about. The frame is timed by the run
loop, so under `clock mode manual` it does not pass by itself. The tests of R3 are
`Tests/NashiBuildTests/test_task_picture.py`.

## How to observe

- Mount as [ViewCore](ViewCore.md), "How to observe", says: a hosting controller as root of a window, turns of
  `ProbeRunLoop`, explicit layout where a step calls for it.
- Keep one ordered journal in a probe object: `body`, `onAppear`, `onDisappear`, `onChange`, the first statement of each
  action, the statement after each suspension, `catch` blocks, and `viewDidAppear`. Add a mark after each call the probe
  makes (mounting, layout, a turn, a write), so that "inside the call" and "later" differ.
- Cancellation: record `Task.isCancelled` before and after a sleep, the error a sleep throws, and the handler of
  `withTaskCancellationHandler`. Record it from inside the task, since nothing else reaches it.
- Keep sleeps short, and wait for flags with a bound on the turns. A sleep meant to be cancelled is long, and every probe
  removes its views at its end so that no task outlives it.
- Scrolling: set the offset of the backing scroll view or use a scroll position, as [ScrollContainers](ScrollContainers.md)
  does; record which rows' actions start, are cancelled and start again, beside their `onAppear` and `onDisappear`.
- Presentation and tabs: drive them by state writes, and record until the presentation has settled.

## Questions for the oracle

Each is **Unspecified: confirm with a probe**.

### Start and order

- U1. Whether the statements before the first suspension run inside the call that mounts or lays out, or in a later turn.
  Their place against the first `body`, `onAppear`, the first preference delivery and `viewDidAppear`. For an action that
  writes state and never suspends: whether the first delivered frames show the old value or the new.
- U2. Order against `onAppear` on one view, with `task` written inside and outside it: by the order of writing, or one
  kind always first. The same against `onChange(of:initial: true)`.
- U3. Order of the actions of a parent, a child and two siblings: outside in, inside out, or view order; and reverse or
  not. The same for their cancellation when the whole tree goes.
- U4. Two and three tasks on one view: order of start and of cancellation; whether tasks of priority `low`, default and
  `high` start in the order written or by priority. Whether each keeps running while another finishes or is cancelled.
- U5. A `task` on a `Group` of two, on a `ForEach` of three, on an `EmptyView` and on a false `if`: how many actions.
  A hosting controller that was never put in a window: whether any starts.

### Actor, priority and name

- U6. Whether an action written in `body` begins on the main thread and the main actor, and is there again after a sleep.
  The same for an action passed as a function: a `nonisolated` async function, a method of another actor, a
  `@MainActor` method. Where each begins (D7 with D8 would have the first segment on the caller).
- U7. `Task.currentPriority` and `Task.basePriority` in the action with no `priority`, with `low` and with `background`.
- U8. `Task.name` in the action with `name` given and with nil: the name, nil, or a generated text (D6 predicts no name).

### Cancellation and sleep

- U9. After an `if` takes the view out: whether `onCancel` of the handler and a sleep's error come before `onDisappear`,
  after it, or in a later turn; and whether `Task.isCancelled` is already true in `onDisappear`'s turn.
- U10. A sleep in a view that stays: it returns without error and `isCancelled` is false. A cancelled sleep: the error's
  type, and how long after the removal it is thrown (at once, or only when its time is up). A sleep started after the
  cancellation.
- U11. An action that ignores cancellation, ends its sleep and writes state: of a parent that stays (the write shows) and
  of the removed view itself (no `body`, no frames, no trap). After the view is put back, which value the new view shows.
- U12. The whole hosting controller's root replaced, and the window released: whether and when the tasks are cancelled.

### `id` and identity

- U13. A change of `id`: the order of the old action's cancellation, the new one's first statement, the owner's `body` and
  an `onChange` of the same value; and whether the old action's `catch` runs before the new one starts. Two such changes
  in a row, each after the display settled.
- U14. Several writes in one turn, 1 to 2 to 3, and 1 to 2 to 1: how many starts, with which value. A write of an equal
  value. A `body` run again for another reason, with a new closure and the same `id`: no restart, and which captured
  values the running action holds. A change of `id` after the action has finished: whether it starts again.
- U15. A type whose `==` ignores one field: whether a change of that field alone restarts. Which value the next
  comparison is made against. `Optional` `id` going nil and back. The values the new closure captures, old or new.
- U16. A changed `id(_:)` of the view, and the two branches of an `if`: old cancelled and new started, and their order.
  Removal and reinsertion by an `if`: a new action each time, three times over.

### State written by the action

- U17. An action that writes state its own view reads, before and after a suspension: the number of `body` evaluations,
  the frames, and no second start. With `task(id:)` whose action changes its own `id`: cancelled and started again, with
  how many starts until it comes to rest.

### Compile questions

- U18. Whether the oracle's compiler accepts `name:`; `file:` and `line:`; `priority:` with a trailing closure; a
  function reference as the unlabeled last argument, also after `action:`; a `@State` write without `await`; and a call
  of a method without `self.` in a class that applies the modifier.

### Containers and presentations

- U19. Rows of a `ForEach`: one action for each; a removed element's is cancelled alone; an inserted one starts alone;
  a reorder starts and cancels none.
- U20. A row scrolled away and back in a `List`, in a `LazyVStack` and in a `VStack`, each in a scroll view: whether the
  action is cancelled when the row leaves, whether a new one starts on return, how often, and whether this follows the
  calls of `onDisappear` and `onAppear`. Rows built ahead of the screen: whether their actions start.
- U21. A sheet and a full screen cover: when the content's action starts and when it is cancelled, against `onAppear`,
  `onDisappear` and `onDismiss`; whether the presenter's goes on with no second start.
- U22. A pushed screen: whether the covered screen's action is cancelled and started again on the pop, or goes on; with
  and without `id`. The popped screen's action is cancelled, and when.
- U23. A changed tab: the left tab's action cancelled or not; on return a new start or none, with and without `id`; an
  `id` changed while the tab is away: no start while away or one, and one start or two on return.
- U24. A removal held in a transition: cancellation when the removal begins or when it ends, with `onDisappear` or not.
  An insertion held: the start at the beginning. A view brought back before its removal ends: the same action goes on,
  or a new one (Transitions, U10).

## Probes

Public probes are under `conformance/probes/SwiftUI/ViewTask/`. Each question and the probes that ask it:

| Question | Public probes |
|---|---|
| U1, U2 | `appear_callbacks_around_inner_task`, `order_task_written_outside_appear`, `order_write_before_first_suspension` |
| U3 | `nested_and_sibling_task_timing` |
| U4 | `stacked_tasks_start_and_cancel`, `tasks_of_unlike_priority_each` |
| U5 | `task_on_groups_and_empty_content`, `task_in_controller_without_window`, `tasks_in_sized_controller_without_window`, `sizing_alone_by_root_content` |
| U6 | `actor_of_closure_in_body`, `actor_of_passed_functions` |
| U7, U8 | `priority_inside_the_action`, `name_inside_the_action` |
| U9, U10 | `cancel_when_branch_removed`, `cancel_handler_on_id_change`, `sleep_in_view_that_stays`, `sleep_again_after_cancellation` |
| U11 | `ignored_cancellation_writes_parent_state`, `ignored_cancellation_writes_own_state`, `id_change_with_ignored_cancellation`, `id_changes_twice_with_ignored_cancellation` |
| U12 | `cancel_on_root_replacement_and_release`, `typed_root_replaced_then_controller_swapped_out` |
| U13 to U15 | `id_change_order`, `id_several_writes_in_one_turn`, `id_changes_a_pass_apart`, `id_changes_well_apart`, `id_unchanged_while_body_reruns`, `id_custom_equality`, `id_optional_through_nil` |
| U16 | `identity_change_and_branches`, `identity_of_a_stack_changed`, `removed_and_reinserted_three_times` |
| U17 | `state_written_around_a_suspension`, `self_written_id_runs`, `model_written_id_runs` |
| U18 | `compile_View_task`, `compile_View_task_id` |
| U19 | `foreach_rows_inserted_removed_moved`, `foreach_names_edited_in_a_row` |
| U20 | `list_rows_scrolled_away_and_back`, `list_short_rows_scrolled_in_parts`, `lazy_stack_rows_scrolled_away_and_back`, `stack_rows_scrolled_away_and_back` |
| U21 | `sheet_content_and_presenter`, `cover_content_and_presenter` |
| U22 | `pushed_screen_and_covered_screen` |
| U23 | `tab_left_and_revisited`, `tabs_with_string_selection` |
| U24 | `removal_held_in_transition`, `insertion_held_in_transition`, `brought_back_before_removal_ends`, `removal_held_in_move`, `insertion_held_in_scale`, `brought_back_before_move_ends` |

The area is in `conformance/TARGET_AREAS.txt`: its probes need the Nashi target.

How the timed records are made:

- No record marks a single pass of the run loop, nor `viewDidAppear`: where an action's statements fell against those
  differed between recordings. The marks are the probe's own calls (mounting, the write, the layout call), then the
  settled journal. `viewDidAppear` against main-queue work is asked in
  `conformance/probes/UIKit/UIViewController/appearance_against_main_queue.swift`.
- A `List` is scrolled in steps shorter than its height, so that every row passed has been measured and the rows realized
  do not depend on the estimate for the others.
- `self_written_id_runs` asks chains of 2, 4 and 6 writes of the action's own `id`, each written at once and after a
  100 ms sleep (U17).
- `model_written_id_runs` asks a chain of 4 writes into an `@Observable` model in place of `@State`, at once and
  after a 100 ms sleep. The oracle's three runs did not agree, so it is quarantined without a golden: whether the limit
  holds for such a model is not known, and the target keeps it to `@State`.
- `tasks_in_sized_controller_without_window` records, for controllers never put in a window, the callbacks and actions
  after `sizeThatFits` alone, after layout alone and after both, after a later write of the `id` without and with a
  layout, and after release (U5).
- `sizing_alone_by_root_content` records `onAppear` and the action after `sizeThatFits` alone for roots with no state,
  with no state but `onDisappear`, and with `@State` alone (U5). The plain `Text` root starts and the other three do not,
  while `tasks_in_sized_controller_without_window` starts a root with `Text`, `@State` and `onDisappear`: no rule of the
  root's content covers both, and the target starts every root (gaps file).

## Not probed

- U18: a method called without `self.` in a class that applies the modifier, and a function reference after a label
  `action:`.
- The session's clock (R3): no probe drives a session.
- U17: writes a few milliseconds apart, by the action or from outside. Chains with sleeps of 1, 8 and 20 ms would
  settle it.
- U5: a controller taken into a window after it was sized. The target renders nothing outside a window once the
  controller has been in one. Recording `onAppear` and an action there would settle it.
