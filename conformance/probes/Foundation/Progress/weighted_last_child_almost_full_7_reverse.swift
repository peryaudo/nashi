// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Progress_weighted_last_child_almost_full_7_reverse(_ r: Recorder) {
    let parent = Progress.discreteProgress(totalUnitCount: 7)
    let totals: [Int64] = [1000003, 1000005, 1000007, 1000009, 1000011, 1000013, 1000015]
    let children = totals.map { Progress(totalUnitCount: $0, parent: parent, pendingUnitCount: 1) }
    let order = Array(children.indices.reversed())
    r.record("finishOrder", order)
    let last = children[order[order.count - 1]]

    func record(_ stage: String) {
        r.record(stage + "_bits", String(parent.fractionCompleted.bitPattern, radix: 16))
        r.record(stage + "_total", parent.totalUnitCount)
        r.record(stage + "_completed", parent.completedUnitCount)
        r.record(stage + "_finished", parent.isFinished)
        r.record(stage + "_indeterminate", parent.isIndeterminate)
        r.record(stage + "_lastCompleted", last.completedUnitCount)
    }

    func checkDirectCount(_ stage: String) {
        let completed = parent.completedUnitCount
        parent.completedUnitCount = 0
        record(stage + "_countZero")
        parent.completedUnitCount = parent.totalUnitCount
        record(stage + "_countTotal")
        parent.completedUnitCount = completed
        record(stage + "_countRestored")
    }

    for (index, child) in children.enumerated() {
        child.completedUnitCount = totals[index] / 2
    }
    record("half")
    for index in order.dropLast() {
        children[index].completedUnitCount = totals[index]
        record("finished_" + String(index))
    }
    record("beforeLastTransition")
    last.completedUnitCount = last.totalUnitCount - 1
    record("intermediate")
    checkDirectCount("intermediate")
    last.completedUnitCount = last.totalUnitCount
    record("full")
    checkDirectCount("full")
    withExtendedLifetime(children) {}
}
