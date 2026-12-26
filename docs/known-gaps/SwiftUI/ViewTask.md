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

- `sizing_alone_by_root_content` (PROMPT.md §7.6, no rule explains the recordings; a rare input: a controller that is
  sized and kept, outside any window and never laid out). After `sizeThatFits` alone the oracle runs `onAppear` and the
  action of a `Text` root only, and nothing for two colors in an `HStack`, for a `Text` with `onDisappear` or for a root
  with `@State`; `tasks_in_sized_controller_without_window` records them for a root with `Text`, `@State` and
  `onDisappear`. The target runs them for every root. Sizing the four roots in another order, each in a probe of its
  own, would show whether the content or the order of sizing decides.

## Not covered on the target

- `task` on the content of a `Menu` or on the content of a dialog.
- Under `clock mode manual` no frame passes until the clock is advanced, so a third change of `id` that an action
  writes since the last advance starts no action.
- Review finding open, not verified against the oracle: `Sources/SwiftUI/SwiftUI.swift`:1090: `task` and `task(id:)` in a `UIHostingController` whose `view` stays in a window while the controller itself is released: whether the actions go on and whether a later change of `id` starts one. The target cancels them at the controller's release and starts none afterwards.
- Review finding open, not verified against the oracle: `Sources/SwiftUI/ViewEngine.swift`:279: A `UIHostingController` asked for `sizeThatFits(in:)` and put into a window only in a later turn: whether `onAppear` and `task` actions run before it shows, whether they run again when it shows, and whether the sizing call leads to the view being loaded.
