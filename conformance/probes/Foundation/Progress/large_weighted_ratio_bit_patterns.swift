// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Progress_large_weighted_ratio_bit_patterns(_ r: Recorder) {
    let parent = Progress.discreteProgress(totalUnitCount: Int64.max)
    let first = Progress(totalUnitCount: Int64.max - 2, parent: parent, pendingUnitCount: Int64.max / 3)
    let second = Progress(totalUnitCount: 7, parent: parent, pendingUnitCount: Int64.max / 5)
    first.completedUnitCount = 1
    r.record("first", String(parent.fractionCompleted.bitPattern, radix: 16))
    second.completedUnitCount = 2
    r.record("both", String(parent.fractionCompleted.bitPattern, radix: 16))
    first.completedUnitCount = Int64.max / 2
    r.record("advanced", String(parent.fractionCompleted.bitPattern, radix: 16))
    second.completedUnitCount = 6
    r.record("last", String(parent.fractionCompleted.bitPattern, radix: 16))
}
