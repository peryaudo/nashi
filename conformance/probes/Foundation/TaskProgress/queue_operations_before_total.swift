// SPDX-License-Identifier: Apache-2.0
import Foundation
import Dispatch
import ProbeKit

private struct Counts_queue_operations_before_total: Sendable {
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

private func note_queue_operations_before_total(_ r: Recorder, _ key: String, _ p: Progress) {
    r.record(key, Counts_queue_operations_before_total(p).json)
}

func probe_Foundation_TaskProgress_queue_operations_before_total(_ r: Recorder) {
    let queue = OperationQueue()
    queue.maxConcurrentOperationCount = 1
    let progress = queue.progress
    queue.addOperation {}
    queue.waitUntilAllOperationsAreFinished()
    ProbeRunLoop.run(for: 0.02)
    queue.isSuspended = true
    queue.addOperation {}
    queue.addOperation {}
    progress.totalUnitCount = 7
    note_queue_operations_before_total(r, "atSetting", progress)
    queue.isSuspended = false
    queue.waitUntilAllOperationsAreFinished()
    ProbeRunLoop.run(for: 0.02)
    note_queue_operations_before_total(r, "afterRun", progress)
}
