// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Progress_pending_count_overflow(_ r: Recorder) {
    let p = Progress.discreteProgress(totalUnitCount: Int64.max)
    p.completedUnitCount = Int64.max
    r.record("beforeCount", p.completedUnitCount)
    r.record("beforeFraction", p.fractionCompleted)
    let c = Progress(totalUnitCount: 1, parent: p, pendingUnitCount: 1)
    c.completedUnitCount = 1
    r.record("afterCount", p.completedUnitCount)
    r.record("afterFraction", p.fractionCompleted)
}
