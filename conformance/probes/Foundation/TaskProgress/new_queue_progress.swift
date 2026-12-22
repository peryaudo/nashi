// SPDX-License-Identifier: Apache-2.0
import Foundation
import Dispatch
import ProbeKit

private struct Counts_new_queue_progress: Sendable {
    let total: Int64
    let completed: Int64
    let fraction: Double
    let indeterminate: Bool
    let finished: Bool
    init(_ p: Progress) {
        total = p.totalUnitCount
        completed = p.completedUnitCount
        fraction = p.fractionCompleted
        indeterminate = p.isIndeterminate
        finished = p.isFinished
    }
    var json: [String: Any] {
        ["total": total, "completed": completed, "fraction": fraction,
         "indeterminate": indeterminate, "finished": finished]
    }
}

private func note_new_queue_progress(_ r: Recorder, _ key: String, _ p: Progress) {
    r.record(key, Counts_new_queue_progress(p).json)
}

func probe_Foundation_TaskProgress_new_queue_progress(_ r: Recorder) {
    let queue = OperationQueue()
    let progress = queue.progress
    note_new_queue_progress(r, "counts", progress)
    r.record("cancellable", progress.isCancellable)
    r.record("pausable", progress.isPausable)
    r.record("cancelled", progress.isCancelled)
    r.record("paused", progress.isPaused)
    r.record("kind", progress.kind?.rawValue)
    r.record("sameObject", progress === queue.progress)
}
