// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Progress_weighted_ratio_denominator_product_bits(_ r: Recorder) {
    let parent = Progress.discreteProgress(totalUnitCount: 2)
    let first = Progress(totalUnitCount: 3037000501, parent: parent, pendingUnitCount: 1)
    let second = Progress(totalUnitCount: 3037000503, parent: parent, pendingUnitCount: 1)
    first.completedUnitCount = 1518500250
    r.record("firstBits", String(parent.fractionCompleted.bitPattern, radix: 16))
    second.completedUnitCount = 1518500251
    r.record("combinedBits", String(parent.fractionCompleted.bitPattern, radix: 16))
}
