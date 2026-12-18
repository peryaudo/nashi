// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Progress_weighted_many_children_finish_reverse(_ r: Recorder) {
    r.record("locale", Locale.current.identifier)
    r.record("languages", Bundle.main.preferredLocalizations)
    let parent = Progress.discreteProgress(totalUnitCount: 7)
    let totals: [Int64] = [1000003, 1000005, 1000007, 1000009, 1000011, 1000013, 1000015]

    func record(_ stage: String) {
        r.record(stage + "_bits", String(parent.fractionCompleted.bitPattern, radix: 16))
        r.record(stage + "_completed", parent.completedUnitCount)
        r.record(stage + "_finished", parent.isFinished)
        r.record(stage + "_description", parent.localizedDescription)
    }

    var children: [Progress] = []
    record("initial")
    for (index, total) in totals.enumerated() {
        children.append(Progress(totalUnitCount: total, parent: parent, pendingUnitCount: 1))
        record("attached_" + String(index))
    }
    for (index, child) in children.enumerated() {
        child.completedUnitCount = totals[index] / 2
        record("half_" + String(index))
    }
    for index in Array(children.indices.reversed()) {
        children[index].completedUnitCount = totals[index]
        record("finished_" + String(index))
    }
}
