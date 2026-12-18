// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_Progress_weightedPartial(_ r: Recorder) {
    let parent = Progress(totalUnitCount: 20)
    parent.becomeCurrent(withPendingUnitCount: 8)
    let child = Progress(totalUnitCount: 4)
    parent.resignCurrent()
    child.completedUnitCount = 1
    r.record("parentFraction", parent.fractionCompleted)
}
