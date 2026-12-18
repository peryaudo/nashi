// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Progress_weighted_completion_reverse_swap_final_pair(_ r: Recorder) {
    let parent = Progress.discreteProgress(totalUnitCount: 7)
    let totals: [Int64] = [1000003, 1000005, 1000007, 1000009, 1000011, 1000013, 1000015]
    let children = totals.map { Progress(totalUnitCount: $0, parent: parent, pendingUnitCount: 1) }
    let order = [6, 5, 4, 3, 2, 0, 1]
    r.record("finishOrder", order)

    func record(_ stage: String) {
        r.record(stage + "_bits", String(parent.fractionCompleted.bitPattern, radix: 16))
        r.record(stage + "_completed", parent.completedUnitCount)
        r.record(stage + "_finished", parent.isFinished)
        r.record(stage + "_indeterminate", parent.isIndeterminate)
    }

    for (index, child) in children.enumerated() {
        child.completedUnitCount = totals[index] / 2
    }
    record("half")
    for index in order {
        children[index].completedUnitCount = totals[index]
        record("finished_" + String(index))
    }

    let completed = parent.completedUnitCount
    parent.completedUnitCount = 0
    record("countZero")
    parent.completedUnitCount = parent.totalUnitCount
    record("countTotal")
    parent.completedUnitCount = completed
    record("countRestored")

    let lastIndex = order[order.count - 1]
    let last = children[lastIndex]
    last.completedUnitCount = totals[lastIndex] / 2
    record("rewound")
    last.completedUnitCount = totals[lastIndex]
    record("refinished")
    withExtendedLifetime(children) {}
}
