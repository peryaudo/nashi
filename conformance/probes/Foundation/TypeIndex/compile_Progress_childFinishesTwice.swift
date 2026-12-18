// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_Progress_childFinishesTwice(_ r: Recorder) {
    let parent = Progress(totalUnitCount: 10)
    parent.completedUnitCount = 1
    parent.becomeCurrent(withPendingUnitCount: 4)
    let child = Progress(totalUnitCount: 4)
    parent.resignCurrent()

    child.completedUnitCount = 4
    r.record("firstCompletion_completed", parent.completedUnitCount)
    r.record("firstCompletion_fraction", parent.fractionCompleted)

    child.completedUnitCount = 2
    r.record("incomplete_completed", parent.completedUnitCount)
    r.record("incomplete_fraction", parent.fractionCompleted)

    child.completedUnitCount = 4
    r.record("secondCompletion_completed", parent.completedUnitCount)
    r.record("secondCompletion_fraction", parent.fractionCompleted)
}
