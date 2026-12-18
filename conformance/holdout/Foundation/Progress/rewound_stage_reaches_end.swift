// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Progress_rewound_stage_reaches_end(_ r: Recorder) {
    let p = Progress.discreteProgress(totalUnitCount: 12)
    let c = Progress(totalUnitCount: 10, parent: p, pendingUnitCount: 7)
    for (index, count) in [12, 6, 12].enumerated() {
        c.completedUnitCount = Int64(count)
        r.record("completed" + String(index), p.completedUnitCount)
        r.record("fraction" + String(index), p.fractionCompleted)
    }
}
