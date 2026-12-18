// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Progress_tree_large_ratio(_ r: Recorder) {
    var sequence = 0
    func record(_ key: String, _ value: Any?) {
        r.record(key + "_" + String(sequence), value)
        sequence += 1
    }

    let p = Progress.discreteProgress(totalUnitCount: 9223372036854775807)
    let c = Progress(totalUnitCount: 9223372036854775807, parent: p, pendingUnitCount: 9223372036854775806)
    for value: Int64 in [1, 2, 9223372036854775807] {
        c.completedUnitCount = value
        record("fraction", p.fractionCompleted)
        record("completed", p.completedUnitCount)
    }
}
