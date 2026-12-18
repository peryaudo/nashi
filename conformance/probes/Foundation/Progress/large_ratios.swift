// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Progress_large_ratios(_ r: Recorder) {
    var sequence = 0
    func record(_ key: String, _ value: Any?) {
        r.record(key + "_" + String(sequence), value)
        sequence += 1
    }

    for (total, completed) in [(2, 3), (3, 1), (Int64.max, Int64.max), (Int64.max, Int64.max - 1)] as [(Int64, Int64)] {
        for reverse in [false, true] {
            let p = Progress.discreteProgress(totalUnitCount: 1)
            if reverse { p.completedUnitCount = completed; p.totalUnitCount = total }
            else { p.totalUnitCount = total; p.completedUnitCount = completed }
            record("counts", [p.totalUnitCount, p.completedUnitCount])
            record("fraction", p.fractionCompleted)
            record("flags", [p.isIndeterminate, p.isFinished])
        }
    }
}
