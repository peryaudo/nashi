// SPDX-License-Identifier: Apache-2.0
import Foundation
import Dispatch
import ProbeKit

private struct Counts_queue_cancelled_operations: Sendable {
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

private func note_queue_cancelled_operations(_ r: Recorder, _ key: String, _ p: Progress) {
    r.record(key, Counts_queue_cancelled_operations(p).json)
}

private final class SelfCancelling_queue_cancelled_operations: Operation, @unchecked Sendable {
    override func main() { cancel() }
}

func probe_Foundation_TaskProgress_queue_cancelled_operations(_ r: Recorder) {
    let queue = OperationQueue()
    queue.maxConcurrentOperationCount = 1
    let progress = queue.progress
    progress.totalUnitCount = 5
    queue.isSuspended = true
    let idle = BlockOperation {}
    queue.addOperation(idle)
    idle.cancel()
    queue.isSuspended = false
    queue.waitUntilAllOperationsAreFinished()
    ProbeRunLoop.run(for: 0.02)
    note_queue_cancelled_operations(r, "afterCancelledUnstarted", progress)
    let running = SelfCancelling_queue_cancelled_operations()
    queue.addOperation(running)
    queue.waitUntilAllOperationsAreFinished()
    ProbeRunLoop.run(for: 0.02)
    r.record("runningCancelled", running.isCancelled)
    note_queue_cancelled_operations(r, "afterCancelledRunning", progress)
}
