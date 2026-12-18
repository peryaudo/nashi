// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Progress_weighted_many_children_rewind_last_reverse(_ r: Recorder) {
    r.record("locale", Locale.current.identifier)
    r.record("languages", Bundle.main.preferredLocalizations)
    let parent = Progress.discreteProgress(totalUnitCount: 7)
    let totals: [Int64] = [1000003, 1000005, 1000007, 1000009, 1000011, 1000013, 1000015]
    let children = totals.map { Progress(totalUnitCount: $0, parent: parent, pendingUnitCount: 1) }
    for (index, child) in children.enumerated() {
        child.completedUnitCount = totals[index] / 2
    }
    let order = Array(children.indices.reversed())
    let lastIndex = order[order.count - 1]
    let last = children[lastIndex]

    func record(_ stage: String) {
        r.record(stage + "_bits", String(parent.fractionCompleted.bitPattern, radix: 16))
        r.record(stage + "_completed", parent.completedUnitCount)
        r.record(stage + "_finished", parent.isFinished)
        r.record(stage + "_indeterminate", parent.isIndeterminate)
        r.record(stage + "_description", parent.localizedDescription)
        r.record(stage + "_additionalDescription", parent.localizedAdditionalDescription)
        r.record(stage + "_childCompleted", last.completedUnitCount)
        r.record(stage + "_childBits", String(last.fractionCompleted.bitPattern, radix: 16))
        r.record(stage + "_childFinished", last.isFinished)
    }

    for index in order.dropLast() {
        children[index].completedUnitCount = totals[index]
    }
    record("beforeLastFinish")
    last.completedUnitCount = last.totalUnitCount
    record("afterLastFinish")
    last.completedUnitCount = last.totalUnitCount / 2
    record("rewound")
    last.completedUnitCount = last.totalUnitCount
    record("refinished")
    withExtendedLifetime(children) {}
}
