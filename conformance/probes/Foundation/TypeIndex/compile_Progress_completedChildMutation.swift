// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_Progress_completedChildMutation(_ r: Recorder) {
    let parent = Progress(totalUnitCount: 10)
    parent.completedUnitCount = 1
    parent.becomeCurrent(withPendingUnitCount: 4)
    let child = Progress(totalUnitCount: 4)
    parent.resignCurrent()

    child.completedUnitCount = 4
    r.record("afterCompletion_completed", parent.completedUnitCount)
    r.record("afterCompletion_fraction", parent.fractionCompleted)

    child.completedUnitCount = 2
    r.record("afterReduction_completed", parent.completedUnitCount)
    r.record("afterReduction_fraction", parent.fractionCompleted)

    child.totalUnitCount = 8
    r.record("afterTotalIncrease_completed", parent.completedUnitCount)
    r.record("afterTotalIncrease_fraction", parent.fractionCompleted)
}
