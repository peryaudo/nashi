<!-- SPDX-License-Identifier: Apache-2.0 -->
# Foundation/TaskProgress: known gaps

No public probe is left failing. The probe of `progress.cancel()` on a task was quarantined,
since three oracle runs did not agree, and is discarded, so what the call does to a task has no
golden. Nashi cancels the task.

The stream and WebSocket tasks and `NSBundleResourceRequest` are not declared, so neither are
their conformances to `ProgressReporting`.

The rules the public goldens leave open are listed under "Not probed" in
`docs/spec/Foundation/TaskProgress.md`.
