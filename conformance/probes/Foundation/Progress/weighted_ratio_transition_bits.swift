// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Progress_weighted_ratio_transition_bits(_ r: Recorder) {
    for (index, total) in [Int64.max / 2, Int64.max / 2 + 2].enumerated() {
        let parent = Progress.discreteProgress(totalUnitCount: total)
        let child = Progress(totalUnitCount: 2, parent: parent, pendingUnitCount: 2305843009213693951)
        child.completedUnitCount = 1
        r.record("fractionBits" + String(index), String(parent.fractionCompleted.bitPattern, radix: 16))
    }
}
