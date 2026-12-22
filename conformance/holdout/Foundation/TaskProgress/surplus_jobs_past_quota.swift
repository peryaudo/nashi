// SPDX-License-Identifier: Apache-2.0
import Foundation
import Dispatch
import ProbeKit

private struct Counts_surplus_jobs_past_quota: Sendable {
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

private func note_surplus_jobs_past_quota(_ r: Recorder, _ key: String, _ p: Progress) {
    r.record(key, Counts_surplus_jobs_past_quota(p).json)
}

func probe_Foundation_TaskProgress_surplus_jobs_past_quota(_ r: Recorder) {
    let queue = OperationQueue()
    queue.maxConcurrentOperationCount = 1
    let progress = queue.progress
    progress.totalUnitCount = 3
    for _ in 0..<5 { queue.addOperation {} }
    queue.waitUntilAllOperationsAreFinished()
    ProbeRunLoop.run(for: 0.02)
    note_surplus_jobs_past_quota(r, "after", progress)
}
