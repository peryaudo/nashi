// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Progress_weighted_completed_parent_recovery_reverse(_ r: Recorder) {
    let parent = Progress.discreteProgress(totalUnitCount: 7)
    let totals: [Int64] = [1000003, 1000005, 1000007, 1000009, 1000011, 1000013, 1000015]
    let children = totals.map { Progress(totalUnitCount: $0, parent: parent, pendingUnitCount: 1) }
    for (index, child) in children.enumerated() {
        child.completedUnitCount = totals[index] / 2
    }
    for index in Array(children.indices.reversed()) {
        children[index].completedUnitCount = totals[index]
    }

    func record(_ stage: String) {
        r.record(stage + "_bits", String(parent.fractionCompleted.bitPattern, radix: 16))
        r.record(stage + "_total", parent.totalUnitCount)
        r.record(stage + "_completed", parent.completedUnitCount)
        r.record(stage + "_finished", parent.isFinished)
        r.record(stage + "_indeterminate", parent.isIndeterminate)
    }

    record("finished")
    parent.totalUnitCount = 8
    record("increasedTotal")
    parent.totalUnitCount = 7
    record("restoredTotal")
    let child = Progress.discreteProgress(totalUnitCount: 2)
    parent.addChild(child, withPendingUnitCount: 1)
    record("newChild")
    child.completedUnitCount = 1
    record("newChildHalf")
    child.completedUnitCount = 2
    record("newChildFull")
    withExtendedLifetime(children) {}
}
