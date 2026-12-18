// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Progress_budget_resize_midway(_ r: Recorder) {
    let p = Progress.discreteProgress(totalUnitCount: 12)
     let c = Progress(totalUnitCount: 10, parent: p, pendingUnitCount: 6)
     c.completedUnitCount = 2
     p.totalUnitCount = 24
    r.record("fraction", p.fractionCompleted)
    r.record("completed", p.completedUnitCount)
}
