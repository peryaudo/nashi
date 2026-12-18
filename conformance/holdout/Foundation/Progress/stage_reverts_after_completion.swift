// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Progress_stage_reverts_after_completion(_ r: Recorder) {
    var sequence = 0
    func record(_ key: String, _ value: Any?) {
        r.record(key + "_" + String(sequence), value)
        sequence += 1
    }

    let p = Progress.discreteProgress(totalUnitCount: 12)
     let c = Progress(totalUnitCount: 10, parent: p, pendingUnitCount: 6)
     c.completedUnitCount = 2
     c.completedUnitCount = 12
    record("fraction", p.fractionCompleted)
    record("completed", p.completedUnitCount)
    c.completedUnitCount = 2
    record("fraction", p.fractionCompleted)
    record("completed", p.completedUnitCount)
}
