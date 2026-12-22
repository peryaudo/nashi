// SPDX-License-Identifier: Apache-2.0
import Foundation
import Dispatch
import ProbeKit

private struct Counts_queue_progress_control_signals: Sendable {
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

private func note_queue_progress_control_signals(_ r: Recorder, _ key: String, _ p: Progress) {
    r.record(key, Counts_queue_progress_control_signals(p).json)
}

func probe_Foundation_TaskProgress_queue_progress_control_signals(_ r: Recorder) {
    let queue = OperationQueue()
    queue.maxConcurrentOperationCount = 1
    let progress = queue.progress
    progress.totalUnitCount = 6
    queue.isSuspended = true
    r.record("pausedWhenQueueSuspended", progress.isPaused)
    queue.isSuspended = false
    progress.pause()
    ProbeRunLoop.run(for: 0.02)
    r.record("queueSuspendedAfterPause", queue.isSuspended)
    progress.resume()
    queue.isSuspended = true
    let waiting = BlockOperation {}
    queue.addOperation(waiting)
    queue.cancelAllOperations()
    r.record("cancelledAfterCancelAll", progress.isCancelled)
    queue.isSuspended = false
    queue.waitUntilAllOperationsAreFinished()
    ProbeRunLoop.run(for: 0.02)
    let other = OperationQueue()
    other.progress.totalUnitCount = 2
    other.isSuspended = true
    let held = BlockOperation {}
    other.addOperation(held)
    other.progress.cancel()
    ProbeRunLoop.run(for: 0.02)
    r.record("operationCancelledByProgress", held.isCancelled)
    r.record("progressCancelled", other.progress.isCancelled)
    other.isSuspended = false
    other.waitUntilAllOperationsAreFinished()
}
