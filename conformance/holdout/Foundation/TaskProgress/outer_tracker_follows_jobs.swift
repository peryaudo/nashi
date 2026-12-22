// SPDX-License-Identifier: Apache-2.0
import Foundation
import Dispatch
import ProbeKit

private struct Counts_outer_tracker_follows_jobs: Sendable {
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

private func note_outer_tracker_follows_jobs(_ r: Recorder, _ key: String, _ p: Progress) {
    r.record(key, Counts_outer_tracker_follows_jobs(p).json)
}

func probe_Foundation_TaskProgress_outer_tracker_follows_jobs(_ r: Recorder) {
    let queue = OperationQueue()
    queue.maxConcurrentOperationCount = 1
    let progress = queue.progress
    progress.totalUnitCount = 6
    let parent = Progress.discreteProgress(totalUnitCount: 30)
    parent.addChild(progress, withPendingUnitCount: 12)
    note_outer_tracker_follows_jobs(r, "parentAdded", parent)
    for _ in 0..<1 { queue.addOperation {} }
    queue.waitUntilAllOperationsAreFinished()
    ProbeRunLoop.run(for: 0.02)
    note_outer_tracker_follows_jobs(r, "parentAfterFirst", parent)
    for _ in 0..<3 { queue.addOperation {} }
    queue.waitUntilAllOperationsAreFinished()
    ProbeRunLoop.run(for: 0.02)
    note_outer_tracker_follows_jobs(r, "parentAfterSecond", parent)
}
