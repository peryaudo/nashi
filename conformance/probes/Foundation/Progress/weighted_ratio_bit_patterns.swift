// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Progress_weighted_ratio_bit_patterns(_ r: Recorder) {
    let parent = Progress.discreteProgress(totalUnitCount: 11)
    let first = Progress(totalUnitCount: 3, parent: parent, pendingUnitCount: 4)
    let second = Progress(totalUnitCount: 7, parent: parent, pendingUnitCount: 5)
    first.completedUnitCount = 1
    r.record("first", String(parent.fractionCompleted.bitPattern, radix: 16))
    second.completedUnitCount = 2
    r.record("both", String(parent.fractionCompleted.bitPattern, radix: 16))
    first.completedUnitCount = 2
    r.record("advanced", String(parent.fractionCompleted.bitPattern, radix: 16))
}
