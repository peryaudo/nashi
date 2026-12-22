// SPDX-License-Identifier: Apache-2.0
import Foundation
import Dispatch
import ProbeKit

private struct Counts_withdrawn_job_still_tallied: Sendable {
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

private func note_withdrawn_job_still_tallied(_ r: Recorder, _ key: String, _ p: Progress) {
    r.record(key, Counts_withdrawn_job_still_tallied(p).json)
}

func probe_Foundation_TaskProgress_withdrawn_job_still_tallied(_ r: Recorder) {
    let queue = OperationQueue()
    queue.maxConcurrentOperationCount = 1
    let progress = queue.progress
    progress.totalUnitCount = 9
    queue.isSuspended = true
    let first = BlockOperation {}
    let second = BlockOperation {}
    let third = BlockOperation {}
    queue.addOperations([first, second, third], waitUntilFinished: false)
    second.cancel()
    third.cancel()
    queue.isSuspended = false
    queue.waitUntilAllOperationsAreFinished()
    ProbeRunLoop.run(for: 0.02)
    note_withdrawn_job_still_tallied(r, "after", progress)
}
