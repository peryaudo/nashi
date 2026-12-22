// SPDX-License-Identifier: Apache-2.0
import Foundation
import Dispatch
import ProbeKit

private struct Counts_queue_under_parent: Sendable {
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

private func note_queue_under_parent(_ r: Recorder, _ key: String, _ p: Progress) {
    r.record(key, Counts_queue_under_parent(p).json)
}

func probe_Foundation_TaskProgress_queue_under_parent(_ r: Recorder) {
    for (label, late) in [("preset", false), ("late", true)] {
        let queue = OperationQueue()
        queue.maxConcurrentOperationCount = 1
        let progress = queue.progress
        if !late { progress.totalUnitCount = 4 }
        let parent = Progress.discreteProgress(totalUnitCount: 10)
        parent.addChild(progress, withPendingUnitCount: 10)
        note_queue_under_parent(r, label + "ParentAdded", parent)
        if late {
            progress.totalUnitCount = 4
            note_queue_under_parent(r, label + "ParentAfterTotal", parent)
        }
        for round in ["First", "Second"] {
            for _ in 0..<2 { queue.addOperation {} }
            queue.waitUntilAllOperationsAreFinished()
            ProbeRunLoop.run(for: 0.02)
            note_queue_under_parent(r, label + "ParentAfter" + round, parent)
        }
    }
}
