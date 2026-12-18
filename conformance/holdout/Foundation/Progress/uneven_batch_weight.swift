// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Progress_uneven_batch_weight(_ r: Recorder) {
    var sequence = 0
    func record(_ key: String, _ value: Any?) {
        r.record(key + "_" + String(sequence), value)
        sequence += 1
    }

    let p = Progress.discreteProgress(totalUnitCount: 19)
    let c = Progress(totalUnitCount: 7, parent: p, pendingUnitCount: 11)
    for value: Int64 in [1, 2, 7] {
        c.completedUnitCount = value
        record("fraction", p.fractionCompleted)
        record("completed", p.completedUnitCount)
    }
}
