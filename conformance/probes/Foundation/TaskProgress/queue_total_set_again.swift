// SPDX-License-Identifier: Apache-2.0
import Foundation
import Dispatch
import ProbeKit

private struct Counts_queue_total_set_again: Sendable {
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

private func note_queue_total_set_again(_ r: Recorder, _ key: String, _ p: Progress) {
    r.record(key, Counts_queue_total_set_again(p).json)
}

func probe_Foundation_TaskProgress_queue_total_set_again(_ r: Recorder) {
    let queue = OperationQueue()
    queue.maxConcurrentOperationCount = 1
    let progress = queue.progress
    progress.totalUnitCount = 2
    queue.addOperation {}
    queue.addOperation {}
    queue.waitUntilAllOperationsAreFinished()
    ProbeRunLoop.run(for: 0.02)
    note_queue_total_set_again(r, "filled", progress)
    progress.totalUnitCount = 5
    note_queue_total_set_again(r, "raised", progress)
    queue.addOperation {}
    queue.waitUntilAllOperationsAreFinished()
    ProbeRunLoop.run(for: 0.02)
    note_queue_total_set_again(r, "raisedThenRun", progress)
    progress.totalUnitCount = 0
    note_queue_total_set_again(r, "zeroed", progress)
    queue.addOperation {}
    queue.waitUntilAllOperationsAreFinished()
    ProbeRunLoop.run(for: 0.02)
    note_queue_total_set_again(r, "zeroedThenRun", progress)
}
