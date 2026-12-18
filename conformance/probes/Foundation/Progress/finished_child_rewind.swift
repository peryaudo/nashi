// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Progress_finished_child_rewind(_ r: Recorder) {
    var sequence = 0
    func record(_ key: String, _ value: Any?) {
        r.record(key + "_" + String(sequence), value)
        sequence += 1
    }

    let p = Progress.discreteProgress(totalUnitCount: 10)
     let c = Progress(totalUnitCount: 10, parent: p, pendingUnitCount: 4)
     c.completedUnitCount = 2
     c.completedUnitCount = 10
    record("fraction", p.fractionCompleted)
    record("completed", p.completedUnitCount)
    c.completedUnitCount = 2
    record("fraction", p.fractionCompleted)
    record("completed", p.completedUnitCount)
}
