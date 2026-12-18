// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Progress_add_finished(_ r: Recorder) {
    let p = Progress.discreteProgress(totalUnitCount: 10)
    let c = Progress.discreteProgress(totalUnitCount: 10)
    c.completedUnitCount = 10
    p.addChild(c, withPendingUnitCount: 4)
    r.record("fraction", p.fractionCompleted)
    r.record("completed", p.completedUnitCount)
    c.completedUnitCount = 10
    r.record("finishedFraction", p.fractionCompleted)
    r.record("finishedCompleted", p.completedUnitCount)
}
