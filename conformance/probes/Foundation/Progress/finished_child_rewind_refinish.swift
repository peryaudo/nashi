// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Progress_finished_child_rewind_refinish(_ r: Recorder) {
    let p = Progress.discreteProgress(totalUnitCount: 10)
    let c = Progress(totalUnitCount: 10, parent: p, pendingUnitCount: 4)
    for (index, count) in [10, 5, 10].enumerated() {
        c.completedUnitCount = Int64(count)
        r.record("completed" + String(index), p.completedUnitCount)
        r.record("fraction" + String(index), p.fractionCompleted)
    }
}
