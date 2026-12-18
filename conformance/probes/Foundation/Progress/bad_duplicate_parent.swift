// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Progress_bad_duplicate_parent(_ r: Recorder) {
    let p = Progress.discreteProgress(totalUnitCount: 10)
    let q = Progress.discreteProgress(totalUnitCount: 10)
    let c = Progress.discreteProgress(totalUnitCount: 5)
    let d = Progress.discreteProgress(totalUnitCount: 5)
    p.addChild(c, withPendingUnitCount: 2)
    q.addChild(d, withPendingUnitCount: 3)
    c.completedUnitCount = 5
    d.completedUnitCount = 5
    r.record("completed", [p.completedUnitCount, q.completedUnitCount])
}
