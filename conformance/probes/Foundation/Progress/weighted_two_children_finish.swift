// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Progress_weighted_two_children_finish(_ r: Recorder) {
    r.record("locale", Locale.current.identifier)
    r.record("languages", Bundle.main.preferredLocalizations)
    let parent = Progress.discreteProgress(totalUnitCount: 2)

    func record(_ stage: String) {
        r.record(stage + "_bits", String(parent.fractionCompleted.bitPattern, radix: 16))
        r.record(stage + "_completed", parent.completedUnitCount)
        r.record(stage + "_finished", parent.isFinished)
        r.record(stage + "_description", parent.localizedDescription)
    }

    record("initial")
    let first = Progress(totalUnitCount: 3037000501, parent: parent, pendingUnitCount: 1)
    record("firstAttached")
    let second = Progress(totalUnitCount: 3037000503, parent: parent, pendingUnitCount: 1)
    record("secondAttached")
    first.completedUnitCount = 1518500250
    record("firstHalf")
    second.completedUnitCount = 1518500251
    record("bothHalf")
    first.completedUnitCount = first.totalUnitCount
    record("firstFinished")
    second.completedUnitCount = second.totalUnitCount
    record("bothFinished")
}
