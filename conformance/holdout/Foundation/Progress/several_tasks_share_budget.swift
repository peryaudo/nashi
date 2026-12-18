// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Progress_several_tasks_share_budget(_ r: Recorder) {
    let p = Progress.discreteProgress(totalUnitCount: 80)
    p.becomeCurrent(withPendingUnitCount: 80)
    let a = Progress(totalUnitCount: 8)
    let b = Progress(totalUnitCount: 8)
    p.resignCurrent()
    b.completedUnitCount = 10
    r.record("secondFraction", p.fractionCompleted)
    r.record("secondCompleted", p.completedUnitCount)
    a.completedUnitCount = 10
    r.record("bothFraction", p.fractionCompleted)
    r.record("bothCompleted", p.completedUnitCount)
}
