// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Progress_weighted_many_children_parent_override_reverse(_ r: Recorder) {
    r.record("locale", Locale.current.identifier)
    r.record("languages", Bundle.main.preferredLocalizations)
    let totals: [Int64] = [1000003, 1000005, 1000007, 1000009, 1000011, 1000013, 1000015]

    for finishCount in [1, 3, 7] {
        let parent = Progress.discreteProgress(totalUnitCount: 7)
        let children = totals.map { Progress(totalUnitCount: $0, parent: parent, pendingUnitCount: 1) }
        for (index, child) in children.enumerated() {
            child.completedUnitCount = totals[index] / 2
        }
        let order = Array(children.indices.reversed())
        for index in order.prefix(finishCount) {
            children[index].completedUnitCount = totals[index]
        }

        func record(_ stage: String) {
            let key = "after_" + String(finishCount) + "_" + stage
            r.record(key + "_bits", String(parent.fractionCompleted.bitPattern, radix: 16))
            r.record(key + "_completed", parent.completedUnitCount)
            r.record(key + "_finished", parent.isFinished)
            r.record(key + "_indeterminate", parent.isIndeterminate)
            r.record(key + "_description", parent.localizedDescription)
            r.record(key + "_additionalDescription", parent.localizedAdditionalDescription)
        }

        record("before")
        let actual = parent.completedUnitCount
        for replacement: Int64 in [0, 1, 6, 7] {
            parent.completedUnitCount = replacement
            record("set_" + String(replacement))
            parent.completedUnitCount = actual
            record("restored_" + String(replacement))
        }
        withExtendedLifetime(children) {}
    }
}
