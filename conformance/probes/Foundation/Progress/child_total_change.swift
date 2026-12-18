// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Progress_child_total_change(_ r: Recorder) {
    let p = Progress.discreteProgress(totalUnitCount: 10)
     let c = Progress(totalUnitCount: 10, parent: p, pendingUnitCount: 4)
     c.completedUnitCount = 2
     c.totalUnitCount = 20
    r.record("fraction", p.fractionCompleted)
    r.record("completed", p.completedUnitCount)
}
