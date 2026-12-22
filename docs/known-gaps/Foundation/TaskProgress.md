<!-- SPDX-License-Identifier: Apache-2.0 -->
# Foundation/TaskProgress: known gaps

No public probe is left failing. `progress_cancel_of_task` is quarantined: three oracle runs did
not agree, so what `progress.cancel()` does to a task has no golden. Nashi cancels the task.

The stream and WebSocket tasks and `NSBundleResourceRequest` are not declared, so neither are
their conformances to `ProgressReporting`.

The rules the public goldens leave open are listed under "Not probed" in
`docs/spec/Foundation/TaskProgress.md`.
