// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Progress_already_started_stage(_ r: Recorder) {
    let p = Progress.discreteProgress(totalUnitCount: 12)
    let c = Progress.discreteProgress(totalUnitCount: 12)
    c.completedUnitCount = 5
    p.addChild(c, withPendingUnitCount: 7)
    r.record("fraction", p.fractionCompleted)
    r.record("completed", p.completedUnitCount)
    c.completedUnitCount = 12
    r.record("finishedFraction", p.fractionCompleted)
    r.record("finishedCompleted", p.completedUnitCount)
}
