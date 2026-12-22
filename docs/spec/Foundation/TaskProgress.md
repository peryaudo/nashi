<!-- SPDX-License-Identifier: Apache-2.0 -->
# Foundation/TaskProgress

This memo covers the progress that two Foundation classes report: `URLSessionTask.progress` and
`OperationQueue.progress`, and the conformances of both, with the data, upload and download task
subclasses, to `ProgressReporting`. The `Progress` class itself is `Foundation/Progress`, the tasks
are `Foundation/URLSession`, the custom protocol is `Foundation/URLProtocol` and the queue is
`Foundation/Threading`. Their memos are not repeated here.

The text is my own summary of the cited sources. "Unspecified: confirm with a probe" marks what
they leave open, with the answers a probe has to tell apart (R59). The oracle decides where it
disagrees with a documented statement. No oracle observation of this area exists yet.

## Sources

Fetched 2026-12-21, one page at a time, more than one second apart.

| Tag | Source |
|---|---|
| [T] | https://developer.apple.com/documentation/foundation/urlsessiontask/progress |
| [Q] | https://developer.apple.com/documentation/foundation/operationqueue/progress |
| [PR] | https://developer.apple.com/documentation/foundation/progressreporting |
| [DL] | https://developer.apple.com/documentation/foundation/downloading-files-from-websites |
| [US] | `docs/spec/Foundation/URLSession.md`, items T1 to T7 and its oracle answers |
| [P] | `docs/spec/Foundation/Progress.md`, items D1 to D29 and its oracle answers |

## Entries and declarations

The entries stay with the areas that own the types: those of the task classes in
`Foundation/URLSession`, those of `OperationQueue` in `Foundation/Threading`. Their compile probes
belong to this area:

| Entry | Compile probe in `Foundation/TaskProgress` |
|---|---|
| `URLSessionTask.progress` | `compile_URLSessionTask_progress` |
| `OperationQueue.progress` | `compile_OperationQueue_progress` |
| `<class>:ProgressReporting` for `URLSessionTask`, `URLSessionDataTask`, `URLSessionUploadTask`, `URLSessionDownloadTask`, `OperationQueue` | `compile_conf_<class>_ProgressReporting` |

[PR] also lists the stream and WebSocket tasks and `NSBundleResourceRequest`, which Nashi does not
declare.

## Documented behavior

- D1. `progress` of a task is a read-only `Progress` that stands for the task as a whole [T]
  (iOS 11). The page says nothing about its units.
- D2. For a download, [DL] advises giving the task's progress to a progress view right after the
  task is created, so that the view follows the download without the app computing fractions. So
  the object exists before `resume()` and is updated by the task.
- D3. `progress` of an operation queue is the progress of the operations it executes [Q] (iOS 13).
  The queue reports none until `totalUnitCount` is set; from then on each operation that finishes
  by the end of `main()` adds one completed unit [Q].
- D4. An operation that overrides `start()` without calling `super` adds nothing [Q].
- D5. The queue does not adjust `totalUnitCount` as operations are added. The app owns it, and
  raising it while operations run can move the fraction backwards; [Q] suggests changing it from a
  barrier block (`addBarrierBlock(_:)`).
- D6. A `ProgressReporting` object hands out a progress that has no parent, so that the caller can
  add it to a tree with `addChild(_:withPendingUnitCount:)` [PR] [P, D3 and D12].
- D7. The byte counts beside the progress are those of [US] T7. An unknown length is
  `NSURLSessionTransferSizeUnknown` (-1). Under a custom protocol Nashi's tasks report zero bytes
  sent, after the oracle observations of [US] (U21).

## Probe setup

Probes drive the tasks through a custom `URLProtocol` set in `protocolClasses` of an ephemeral
configuration, so no network is used. The protocol has to send the response, each chunk and the end
only when the probe says so, and the probe reads the progress at a point it controls (in a delegate
method, in the completion handler, or after waiting for a known event). Counts read while the
loading system is still moving are not reproducible. Sizes stay small (a few thousand bytes) and
distinct from 1 and 100, so that bytes, percent and unit counts cannot be confused.

## Unspecified: confirm with a probe

For every point, "counts" means `totalUnitCount`, `completedUnitCount`, `fractionCompleted`,
`isIndeterminate` and `isFinished`.

### Tasks

- U1. A task never resumed, for data, upload from `Data` and download: the counts (total 0, 1, 100
  or a byte count; determinate or not), `isCancellable`, `isPausable`, `isCancelled`, `isPaused`,
  `kind` (nil or `.file`), and whether two reads give the identical object.
- U2. A data task with `Content-Length` 1000 and chunks of 250 and 750: counts after the response,
  after the first chunk and after completion. Candidates for the unit: bytes (total 1000), percent
  (total 100), or a fixed scale of another size, with `completedUnitCount` following the chunks or
  staying 0 until the end.
- U3. A data task whose response has no `Content-Length`: the same three points. Candidates:
  indeterminate (total or completed negative, or both 0), a total that stays at its initial value,
  or a total that follows the bytes received; and the counts after successful completion.
- U4. A response with an empty body, `Content-Length` 0 and without the header: whether the
  completed progress is finished with fraction 1.
- U5. A body longer than `Content-Length`, and a shorter one followed by a successful finish:
  whether completed is capped at the total, exceeds it, or the total is corrected.
- U6. An upload task from `Data` of 300 bytes with a response of 1000 bytes, and one whose response
  has no length: whether the total counts the bytes to send, the bytes to receive, their sum, or
  neither, and what it reads before the response, after it and at the end, given that the custom
  protocol reads the body without the task counting sent bytes (D7). The same for an upload from a
  file if it differs from `Data`.
- U7. A download task with and without `Content-Length`: counts after a partial chunk, in
  `didFinishDownloadingTo` or the completion handler, and after the task has completed.
- U8. Whether the counts already include a chunk inside `didReceive data` or `didWriteData`, and
  whether the progress is already finished inside `didCompleteWithError` or the completion handler.
- U9. Failure from the protocol (`didFailWithError`), before any response and after one chunk of a
  known length: the counts, `isCancelled`, and whether a failed progress is finished, is left
  where it was, or is filled up.
- U10. `cancel()` on the task, before `resume()` and after one chunk: the counts and `isCancelled`,
  read right after the call and after the completion.
- U11. `progress.cancel()`, before `resume()` and after one chunk: whether the task is cancelled
  (its `state` and the completion error, `NSURLErrorCancelled` or another) or goes on.
- U12. `progress.pause()` and `progress.resume()` on a running task: whether `task.state` becomes
  suspended and running again; and whether `task.suspend()` makes `progress.isPaused` true.
- U13. A task created between `parent.becomeCurrent(withPendingUnitCount:)` and `resignCurrent()`:
  whether the parent takes its progress as a child then, or the pending units are added at
  `resignCurrent()` as for no child (D6, [P] D14). Also with `task.progress` first read in between.

### Tasks as children

- U14. A parent of total 10 with a data task's progress added for all 10 units before `resume()`:
  the parent's `fractionCompleted` and `completedUnitCount` after a partial chunk of a known
  length, after completion, and the same for a response of unknown length.
- U15. The same parent when the task fails and when it is cancelled: whether the parent gets the
  whole share, the done part, or nothing.
- U16. A child added after the task has completed: whether the share counts at once ([P] D12).
- U17. `parent.cancel()` and `parent.pause()`: whether the task is cancelled or suspended through its
  child progress.

### Queues

- U18. The progress of a new queue: counts, `isCancellable`, `isPausable`, and whether two reads
  give the identical object.
- U19. With `totalUnitCount` never set, after two operations finished: whether the counts stay as
  in U18 or `completedUnitCount` is 2 all the same.
- U20. Operations finished before `totalUnitCount` is set, and operations added to a suspended queue
  before it is set and run after: which of them are counted.
- U21. A total of 4 with block operations and `addOperation(_:)` blocks: completed and fraction after
  each has finished, read from a barrier block or after `waitUntilAllOperationsAreFinished()`; and
  whether a barrier block itself counts.
- U22. A total smaller than the number of operations (2 for 3): completed 2 or 3, `isFinished`, and
  what happens to an operation added after the progress is finished.
- U23. An operation cancelled before it starts (cancelled in a suspended queue) and one cancelled
  while executing that still returns from `main()`: whether each adds a unit.
- U24. A concurrent operation that overrides `start()` without `super` and finishes through KVO of
  `isFinished`: documented to add nothing (D4); the probe also reads whether the total is unchanged.
- U25. `totalUnitCount` set again after the progress finished (2 done of 2, then 5): whether
  completed stays 2; and set back to 0, then an operation: whether it is counted.
- U26. `progress.cancel()` and `progress.pause()` on a queue's progress: whether operations are
  cancelled or `isSuspended` becomes true; and whether `isSuspended = true` or
  `cancelAllOperations()` changes `isPaused` or `isCancelled` of the progress.
- U27. A parent of total 10 with a queue's progress (total 4) added for all 10 units: the parent's
  fraction after two operations and after four; also the queue added while its total is still unset
  and set afterwards.

## Not probed

- Writing `totalUnitCount` or `completedUnitCount` of a task's progress from the app, and whether a
  later chunk overwrites it (no documented use).
- `localizedDescription` and `localizedAdditionalDescription` of either progress beyond what `kind`
  in U1 decides.
- The number and order of key-value observing notifications: the counts at controlled points are
  what the probes compare.
- Background sessions, redirects, authentication challenges and `.becomeDownload`.

## Probes

Public probes, under `conformance/probes/Foundation/TaskProgress/`, step a `URLProtocol` of the
scheme `nashi-taskprogress` from the probe thread and read the counts inside the delegate calls and
after bounded waits. Each records whether the awaited event arrived, so that an event that never
comes is an observation and not a stop. They cover U1 to U27 and have one compile probe per entry.

The holdout set samples, with other sizes, known-length data, upload and download transfers, a
failed transfer, tasks as children of a parent, and queue counts with a total, including more
operations than the total, cancelled operations and a queue under a parent. See
`conformance/holdout/`.
