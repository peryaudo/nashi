// SPDX-License-Identifier: Apache-2.0
import Foundation
import Dispatch
import ProbeKit

private struct Counts_queue_counts_with_total: Sendable {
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

private func note_queue_counts_with_total(_ r: Recorder, _ key: String, _ p: Progress) {
    r.record(key, Counts_queue_counts_with_total(p).json)
}

func probe_Foundation_TaskProgress_queue_counts_with_total(_ r: Recorder) {
    let queue = OperationQueue()
    queue.maxConcurrentOperationCount = 1
    let progress = queue.progress
    progress.totalUnitCount = 4
    note_queue_counts_with_total(r, "atSetting", progress)
    for index in 1...2 {
        queue.addOperation(BlockOperation {})
        queue.waitUntilAllOperationsAreFinished()
        ProbeRunLoop.run(for: 0.02)
        note_queue_counts_with_total(r, "after" + String(index), progress)
    }
    queue.addOperation {}
    queue.addBarrierBlock {}
    queue.waitUntilAllOperationsAreFinished()
    ProbeRunLoop.run(for: 0.02)
    note_queue_counts_with_total(r, "afterBarrier", progress)
    queue.addOperation {}
    queue.waitUntilAllOperationsAreFinished()
    ProbeRunLoop.run(for: 0.02)
    note_queue_counts_with_total(r, "afterFour", progress)
}
