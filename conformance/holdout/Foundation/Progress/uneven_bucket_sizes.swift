// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Progress_uneven_bucket_sizes(_ r: Recorder) {
    var sequence = 0
    func record(_ key: String, _ value: Any?) {
        r.record(key + "_" + String(sequence), value)
        sequence += 1
    }

    for (total, completed) in [(5, 2), (7, 8), (0, 5), (-2, 3)] as [(Int64, Int64)] {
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
