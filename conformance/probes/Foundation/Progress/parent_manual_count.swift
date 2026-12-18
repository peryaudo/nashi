// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Progress_parent_manual_count(_ r: Recorder) {
    let p = Progress.discreteProgress(totalUnitCount: 10)
     let c = Progress(totalUnitCount: 10, parent: p, pendingUnitCount: 4)
     c.completedUnitCount = 2
     p.completedUnitCount = 3
    r.record("fraction", p.fractionCompleted)
    r.record("completed", p.completedUnitCount)
}
